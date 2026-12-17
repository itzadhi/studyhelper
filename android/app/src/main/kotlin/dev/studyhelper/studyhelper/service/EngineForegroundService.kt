package dev.studyhelper.studyhelper.service

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.database.ContentObserver
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.MainActivity
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.EngineHealthWorker
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.shell.BackendKind
import dev.studyhelper.studyhelper.shell.PrivilegedBackendManager

/**
 * Lightweight foreground service keeping StudyHelper's blocking & protection
 * engine alive independently of the Flutter UI process.
 */
class EngineForegroundService : Service() {

    private var accessibilityObserver: ContentObserver? = null
    private var adbObserver: ContentObserver? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannels()
        registerAccessibilityObserver()
        registerAdbObserver()
        EngineHealthWorker.schedule(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val db = EngineDatabaseHelper(this)
        val repo = ProtectionRepository(this)
        val (protection, _) = repo.loadAndCheckpoint()
        val antiDoom = db.getAntiDoomState()
        val focus = db.getFocusState()
        val overnight = db.getOvernightState()

        PrivilegedBackendManager(this, db).enforcePolicy(protection.status)

        if (!antiDoom.enabled && !focus.isActive() && !overnight.enabled && !protection.guardsActive()) {
            stopSelf()
            return START_NOT_STICKY
        }

        val text = when {
            focus.isActive() -> "Focus Session active (${focus.durationMinutes}m)"
            overnight.isCurrentlyBlocking() -> "Overnight Block active (${overnight.nightStreak} Night Streak)"
            protection.status == ProtectionStatus.REQUESTED -> "Protection active (30-day cooling-off)"
            protection.status == ProtectionStatus.PROTECTED -> "Protection Mode active"
            antiDoom.enabled -> "Anti-Doom active (${antiDoom.usageMinutes}m → ${antiDoom.blockMinutes}m)"
            else -> "Overnight Block scheduled (${overnight.nightStreak} Night Streak)"
        }

        val notification = buildNotification(text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        accessibilityObserver?.let { contentResolver.unregisterContentObserver(it) }
        adbObserver?.let { contentResolver.unregisterContentObserver(it) }
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun registerAccessibilityObserver() {
        val observer = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                super.onChange(selfChange)
                checkAndSelfHealAccessibility()
            }
        }
        contentResolver.registerContentObserver(
            Settings.Secure.getUriFor(Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES),
            false,
            observer,
        )
        accessibilityObserver = observer
    }

    private fun registerAdbObserver() {
        val observer = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                super.onChange(selfChange)
                val db = EngineDatabaseHelper(this@EngineForegroundService)
                val (rec, _) = ProtectionRepository(this@EngineForegroundService).loadAndCheckpoint()
                PrivilegedBackendManager(this@EngineForegroundService, db).enforcePolicy(rec.status)
            }
        }
        listOf("adb_enabled", "adb_wifi_enabled", "development_settings_enabled").forEach { key ->
            contentResolver.registerContentObserver(
                Settings.Global.getUriFor(key),
                false,
                observer,
            )
        }
        adbObserver = observer
    }

    private fun checkAndSelfHealAccessibility() {
        val repo = ProtectionRepository(this)
        val (rec, _) = repo.loadAndCheckpoint()
        if (!rec.guardsActive() || isAccessibilityEnabled()) return

        // Power setup: if WRITE_SECURE_SETTINGS was granted via adb, re-enable immediately.
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_SECURE_SETTINGS)
            == PackageManager.PERMISSION_GRANTED
        ) {
            try {
                val expected = ComponentName(
                    this,
                    StudyHelperAccessibilityService::class.java,
                ).flattenToString()
                val existing = Settings.Secure.getString(
                    contentResolver,
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
                ) ?: ""
                val updated = if (existing.isBlank()) expected else "$existing:$expected"
                Settings.Secure.putString(
                    contentResolver,
                    Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
                    updated,
                )
                Settings.Secure.putInt(contentResolver, Settings.Secure.ACCESSIBILITY_ENABLED, 1)
                repo.appendLog("tamper", "Accessibility service was turned off and auto-restored.")
                return
            } catch (e: Exception) {
                Log.w(TAG, "Self-heal WRITE_SECURE_SETTINGS failed: ${e.message}")
            }
        }

        // Privileged backend instant self-heal if active
        val db = EngineDatabaseHelper(this)
        val mgr = PrivilegedBackendManager(this, db)
        val backend = mgr.activeBackend()
        if (backend.isAvailable() && mgr.getConfig().selfHealA11y) {
            backend.grantWriteSecureSettings()
            val flat = ComponentName(this, StudyHelperAccessibilityService::class.java).flattenToString()
            if (backend.setAccessibilityEnabled(flat, true)) {
                mgr.logPrivilegedCall("selfHealA11y", "Instant restore after toggle off", backend.kind)
                repo.appendLog("tamper", "Accessibility service was turned off and auto-restored (${backend.kind}).")
                return
            }
        }

        repo.appendLog("tamper", "Accessibility service was turned off while protected.")
        postTamperNotification()
    }

    private fun isAccessibilityEnabled(): Boolean {
        val expected = ComponentName(this, StudyHelperAccessibilityService::class.java).flattenToString()
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabled)
        while (splitter.hasNext()) {
            if (splitter.next().equals(expected, ignoreCase = true)) return true
        }
        return false
    }

    private fun postTamperNotification() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        val pi = PendingIntent.getActivity(
            this,
            101,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notif = NotificationCompat.Builder(this, TAMPER_CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle("StudyHelper protection was turned off")
            .setContentText("Tap to re-enable Accessibility protection.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(true)
            .setFullScreenIntent(pi, true)
            .setContentIntent(pi)
            .build()
        nm.notify(TAMPER_NOTIFICATION_ID, notif)
    }

    private fun ensureChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "StudyHelper Focus Engine",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "Shows when app monitoring or protection is active."
                    setShowBadge(false)
                },
            )
            nm.createNotificationChannel(
                NotificationChannel(
                    TAMPER_CHANNEL_ID,
                    "Protection Alerts",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = "Alerts if StudyHelper Accessibility protection is disabled."
                },
            )
        }
    }

    private fun buildNotification(text: String): Notification {
        val tapIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setContentTitle("StudyHelper")
            .setContentText(text)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .build()
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
        private const val CHANNEL_ID = "studyhelper_engine"
        private const val TAMPER_CHANNEL_ID = "studyhelper_tamper"
        private const val NOTIFICATION_ID = 4201
        private const val TAMPER_NOTIFICATION_ID = 4202

        fun sync(context: Context) {
            val db = EngineDatabaseHelper(context)
            val (protection, _) = ProtectionRepository(context).loadAndCheckpoint()
            val antiDoom = db.getAntiDoomState()
            val focus = db.getFocusState()
            val overnight = db.getOvernightState()
            val intent = Intent(context, EngineForegroundService::class.java)
            if (antiDoom.enabled || focus.isActive() || overnight.enabled || protection.guardsActive()) {
                ContextCompat.startForegroundService(context, intent)
            } else {
                context.stopService(intent)
            }
        }
    }
}
