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
import dev.studyhelper.studyhelper.R
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.l10n.LocaleHelper
import dev.studyhelper.studyhelper.protection.EngineHealthWorker
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService

/**
 * Lightweight foreground service keeping StudyHelper's blocking & protection
 * engine alive independently of the Flutter UI process.
 */
class EngineForegroundService : Service() {

    private var accessibilityObserver: ContentObserver? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannels()
        registerAccessibilityObserver()
        EngineHealthWorker.schedule(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val store = EngineStore.getInstance(this)
        val repo = ProtectionRepository(this)
        val (protection, _) = repo.loadAndCheckpoint()
        val antiDoom = store.getAntiDoomState()
        val focus = store.getFocusState()
        val overnight = store.getOvernightState()
        val vpnActive = BlackholeVpnService.computeCurrentBlockedSet(this, store).isNotEmpty()
        val hasPerAppRules = store.getAllPerAppRules().any {
            it.dailyTimerMinutes > 0 || it.launchLimit > 0 || it.hasActivePeriod() || it.internetBlocked
        }
        if (vpnActive) {
            BlackholeVpnService.sync(this)
        }

        if (!antiDoom.enabled && !focus.isActive() && !overnight.enabled && !protection.guardsActive() && !vpnActive && !hasPerAppRules) {
            stopSelf()
            return START_NOT_STICKY
        }

        val lctx = LocaleHelper.localizedContext(this)
        val text = when {
            focus.isActive() -> lctx.getString(R.string.notif_focus_active, focus.durationMinutes)
            overnight.isCurrentlyBlocking() -> lctx.getString(R.string.notif_overnight_active, overnight.nightStreak)
            protection.status == ProtectionStatus.REQUESTED -> lctx.getString(R.string.notif_protection_active)
            protection.status == ProtectionStatus.PROTECTED -> lctx.getString(R.string.notif_protection_active)
            antiDoom.enabled -> lctx.getString(R.string.notif_anti_doom_active, antiDoom.usageMinutes, antiDoom.blockMinutes)
            vpnActive -> lctx.getString(R.string.notif_vpn_active, BlackholeVpnService.activeBlockedPackages.size)
            else -> lctx.getString(R.string.notif_overnight_active, overnight.nightStreak)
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

    private fun checkAndSelfHealAccessibility() {
        val repo = ProtectionRepository(this)
        val (rec, _) = repo.loadAndCheckpoint()
        if (!rec.guardsActive() || isAccessibilityEnabled()) return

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
        val lctx = LocaleHelper.localizedContext(this)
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
            .setContentTitle(lctx.getString(R.string.notif_tamper_title))
            .setContentText(lctx.getString(R.string.notif_tamper_body))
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
            val lctx = LocaleHelper.localizedContext(this)
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    lctx.getString(R.string.notif_channel_engine_name),
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = lctx.getString(R.string.notif_channel_engine_desc)
                    setShowBadge(false)
                },
            )
            nm.createNotificationChannel(
                NotificationChannel(
                    TAMPER_CHANNEL_ID,
                    lctx.getString(R.string.notif_channel_tamper_name),
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = lctx.getString(R.string.notif_channel_tamper_desc)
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
            val store = EngineStore.getInstance(context)
            val (protection, _) = ProtectionRepository(context).loadAndCheckpoint()
            val antiDoom = store.getAntiDoomState()
            val focus = store.getFocusState()
            val overnight = store.getOvernightState()
            val vpnActive = BlackholeVpnService.computeCurrentBlockedSet(context, store).isNotEmpty()
            val hasPerAppRules = store.getAllPerAppRules().any {
                it.dailyTimerMinutes > 0 || it.launchLimit > 0 || it.hasActivePeriod() || it.internetBlocked
            }
            val intent = Intent(context, EngineForegroundService::class.java)
            if (antiDoom.enabled || focus.isActive() || overnight.enabled || protection.guardsActive() || vpnActive || hasPerAppRules) {
                ContextCompat.startForegroundService(context, intent)
            } else {
                context.stopService(intent)
            }
        }
    }
}
