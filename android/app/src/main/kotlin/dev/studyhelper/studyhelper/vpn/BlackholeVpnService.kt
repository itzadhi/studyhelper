package dev.studyhelper.studyhelper.vpn

import android.Manifest
import android.app.ActivityManager
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.PowerManager
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.MainActivity
import dev.studyhelper.studyhelper.apps.WhitelistManager
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import java.io.FileInputStream
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Local-only "Blackhole VPN" (`android.net.VpnService`).
 *
 * - Routes ONLY blocked packages via [VpnService.Builder.addAllowedApplication].
 * - Captures both IPv4 (`0.0.0.0/0`) and IPv6 (`::/0`) + dummy DNS so there is no IPv6 leak.
 * - Never opens any network socket and needs no network permission in the offline build;
 *   it blocks internet locally by routing blocked apps into a blackhole TUN interface.
 * - Reads packets on a single blocking thread, sends fast-fail TCP RST / ICMP Unreachable
 *   responses to save battery, discards payloads immediately, and records ONLY per-app
 *   per-day attempt counters.
 */
class BlackholeVpnService : VpnService() {

    private var tunInterface: ParcelFileDescriptor? = null
    private var readerThread: Thread? = null
    private val running = AtomicBoolean(false)
    private var networkCallback: ConnectivityManager.NetworkCallback? = null

    @Volatile
    private var currentBlockedPackages: Set<String> = emptySet()

    @Volatile
    private var selfStopping: Boolean = false

    override fun onCreate() {
        super.onCreate()
        ensureChannels()
        registerVpnNetworkCallback()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopVpnCleanly()
            return START_NOT_STICKY
        }
        selfStopping = false

        val db = EngineDatabaseHelper(this)
        if (!db.isVpnRulesIntegrityValid()) {
            ProtectionRepository(this).appendLog(
                "tamper",
                "VPN rule integrity check failed; re-evaluating stored rules.",
            )
        }

        val blocked = computeCurrentBlockedSet(this, db)
        if (blocked.isEmpty()) {
            Log.i(TAG, "No apps currently blocked from internet; stopping Blackhole VPN.")
            stopVpnCleanly()
            return START_NOT_STICKY
        }

        if (prepare(this) != null) {
            Log.w(TAG, "VPN consent not granted yet; cannot start Blackhole VPN.")
            maybeNotifyTamperIfProtected(
                db,
                "Internet Blocker needs VPN permission to re-enable.",
            )
            stopVpnCleanly()
            return START_NOT_STICKY
        }

        val notification = buildStatusNotification(blocked.size)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            isAlwaysOnCached = isAlwaysOn
            isLockdownCached = isLockdownEnabled
        }

        if (tunInterface != null && blocked == currentBlockedPackages && running.get()) {
            isServiceRunning = true
            activeBlockedPackages = blocked
            return START_STICKY
        }

        restartTunnel(blocked, db)
        scheduleNextGroupTransition(db)
        return START_STICKY
    }

    override fun onRevoke() {
        Log.w(TAG, "Blackhole VPN revoked by system/user or replaced by another VPN")
        val db = EngineDatabaseHelper(this)
        val blocked = computeCurrentBlockedSet(this, db)
        if (blocked.isNotEmpty()) {
            maybeNotifyTamperIfProtected(
                db,
                "Internet Blocker VPN was disconnected or replaced. Open StudyHelper to reconnect.",
            )
        }
        stopVpnCleanly()
        super.onRevoke()
    }

    override fun onDestroy() {
        unregisterVpnNetworkCallback()
        teardownTunnel()
        isServiceRunning = false
        activeBlockedPackages = emptySet()
        super.onDestroy()
    }

    private fun restartTunnel(blocked: Set<String>, db: EngineDatabaseHelper) {
        val previousBlocked = currentBlockedPackages
        val oldTun = tunInterface
        val oldThread = readerThread

        val builder = Builder()
            .setSession("StudyHelper Local Blocker")
            .setBlocking(true)
            .addAddress("10.215.173.1", 32)
            .addRoute("0.0.0.0", 0)
            .addDnsServer("10.215.173.2")
            .addAddress("fd00:dead:beef::1", 128)
            .addRoute("::", 0)
            .addDnsServer("fd00:dead:beef::2")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            builder.setMetered(false)
        }

        var addedCount = 0
        for (pkg in blocked) {
            try {
                builder.addAllowedApplication(pkg)
                addedCount++
            } catch (e: PackageManager.NameNotFoundException) {
                Log.w(TAG, "Skipping uninstalled package $pkg in VPN builder")
            }
        }

        if (addedCount == 0) {
            stopVpnCleanly()
            return
        }

        val tun = try {
            builder.establish()
        } catch (e: Exception) {
            lastError = "${e.javaClass.simpleName}: ${e.message}"
            Log.e(TAG, "Failed to establish Blackhole VPN: ${e.message}")
            null
        }

        if (tun == null) {
            maybeNotifyTamperIfProtected(
                db,
                "Failed to establish Internet Blocker VPN. Tap to restore.",
            )
            stopVpnCleanly()
            return
        }

        // Swap to the new tunnel BEFORE closing the old one to prevent any rebuild leak gap.
        running.set(false)
        tunInterface = tun
        currentBlockedPackages = blocked
        activeBlockedPackages = blocked
        isServiceRunning = true
        lastError = ""
        lastSyncEpochMs = System.currentTimeMillis()

        val newRunning = AtomicBoolean(true)
        val newThread = Thread(
            { runBlackholeLoop(tun, blocked, db, newRunning) },
            "vpn-blackhole-reader",
        ).apply {
            priority = Thread.MIN_PRIORITY
            start()
        }
        readerThread = newThread
        running.set(true)

        // Close previous tunnel after the new one is active.
        try {
            oldTun?.close()
        } catch (_: Exception) {
        }
        oldThread?.interrupt()

        // Drop cached background sockets for newly blocked apps.
        val newlyBlocked = blocked - previousBlocked
        if (newlyBlocked.isNotEmpty()) {
            val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            for (pkg in newlyBlocked) {
                runCatching { am?.killBackgroundProcesses(pkg) }
            }
        }

        Log.i(TAG, "Blackhole VPN active for ${blocked.size} app(s) (IPv4 + IPv6)")
    }

    private fun runBlackholeLoop(
        tun: ParcelFileDescriptor,
        blocked: Set<String>,
        db: EngineDatabaseHelper,
        loopRunning: AtomicBoolean = running,
    ) {
        val input = FileInputStream(tun.fileDescriptor)
        val output = FileOutputStream(tun.fileDescriptor)
        val buffer = ByteArray(32767)
        var pendingAttempts = 0L
        var lastFlushElapsedMs = SystemClock.elapsedRealtime()

        try {
            while (loopRunning.get() && tunInterface === tun) {
                val len = input.read(buffer)
                if (len < 0) break
                if (len == 0) continue

                totalPacketsRead++
                totalPacketsDropped++
                val reply = PacketResponder.buildFastFailReply(buffer, len)
                if (reply != null) {
                    runCatching { output.write(reply) }.onSuccess {
                        totalFastFailSent++
                    }
                }

                pendingAttempts++
                val now = SystemClock.elapsedRealtime()
                if (pendingAttempts >= 16L || now - lastFlushElapsedMs >= 2_000L) {
                    val deltaSec = ((now - lastFlushElapsedMs) / 1000L).coerceAtLeast(1L)
                    val dayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US)
                        .format(Calendar.getInstance().time)
                    db.recordVpnBlockedAttempts(dayKey, blocked, pendingAttempts, deltaSec)
                    pendingAttempts = 0L
                    lastFlushElapsedMs = now
                }
            }
        } catch (e: Exception) {
            if (running.get()) {
                lastError = "${e.javaClass.simpleName}: ${e.message}"
                Log.w(TAG, "Blackhole VPN reader exited: ${e.message}")
            }
        } finally {
            if (pendingAttempts > 0L) {
                val dayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US)
                    .format(Calendar.getInstance().time)
                runCatching {
                    db.recordVpnBlockedAttempts(dayKey, blocked, pendingAttempts, 1L)
                }
            }
        }
    }

    private fun teardownTunnel() {
        running.set(false)
        try {
            tunInterface?.close()
        } catch (_: Exception) {
        }
        tunInterface = null
        readerThread?.interrupt()
        readerThread = null
        currentBlockedPackages = emptySet()
    }

    private fun stopVpnCleanly() {
        selfStopping = true
        teardownTunnel()
        isServiceRunning = false
        activeBlockedPackages = emptySet()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun registerVpnNetworkCallback() {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return
        val req = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_VPN)
            .removeCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            .build()
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onLost(network: Network) {
                if (selfStopping) return
                val db = EngineDatabaseHelper(this@BlackholeVpnService)
                val blocked = computeCurrentBlockedSet(this@BlackholeVpnService, db)
                if (blocked.isNotEmpty()) {
                    maybeNotifyTamperIfProtected(
                        db,
                        "Internet Blocker VPN connection lost. Attempting to restore.",
                    )
                    if (prepare(this@BlackholeVpnService) == null) {
                        sync(this@BlackholeVpnService)
                    }
                }
            }
        }
        runCatching {
            cm.registerNetworkCallback(req, cb)
            networkCallback = cb
        }
    }

    private fun unregisterVpnNetworkCallback() {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return
        networkCallback?.let { runCatching { cm.unregisterNetworkCallback(it) } }
        networkCallback = null
    }

    private fun maybeNotifyTamperIfProtected(db: EngineDatabaseHelper, message: String) {
        val repo = ProtectionRepository(this)
        val (protection, _) = repo.loadAndCheckpoint()
        if (!protection.guardsActive()) return
        repo.appendLog("tamper", message)
        postAlertNotification(message)
    }

    private fun ensureChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.getNotificationChannel(CHANNEL_STATUS) == null) {
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_STATUS,
                    "StudyHelper Internet Blocker",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "Shows while local per-app internet blocking is active."
                    setShowBadge(false)
                },
            )
        }
        if (nm.getNotificationChannel(CHANNEL_ALERT) == null) {
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ALERT,
                    "StudyHelper VPN Alerts",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = "Alerts if the local VPN blocker is disconnected while protected."
                },
            )
        }
    }

    private fun buildStatusNotification(blockedCount: Int): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            10,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return NotificationCompat.Builder(this, CHANNEL_STATUS)
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("Internet Blocker active")
            .setContentText("Blocking internet for $blockedCount app(s) locally on-device.")
            .setContentIntent(openIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun postAlertNotification(message: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val openIntent = PendingIntent.getActivity(
            this,
            11,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val n = NotificationCompat.Builder(this, CHANNEL_ALERT)
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle("Internet Blocker disconnected")
            .setContentText(message)
            .setContentIntent(openIntent)
            .setFullScreenIntent(openIntent, true)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .build()
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(ALERT_NOTIFICATION_ID, n)
    }

    companion object {
        private const val TAG = "StudyHelperVpn"
        private const val CHANNEL_STATUS = "studyhelper_vpn_status"
        private const val CHANNEL_ALERT = "studyhelper_vpn_alert"
        private const val NOTIFICATION_ID = 4201
        private const val ALERT_NOTIFICATION_ID = 4202
        const val ACTION_START = "dev.studyhelper.studyhelper.vpn.START"
        const val ACTION_STOP = "dev.studyhelper.studyhelper.vpn.STOP"

        @Volatile
        var isServiceRunning: Boolean = false
            private set

        @Volatile
        var activeBlockedPackages: Set<String> = emptySet()
            private set

        @Volatile
        var isAlwaysOnCached: Boolean = false
            private set

        @Volatile
        var isLockdownCached: Boolean = false
            private set

        @Volatile
        var totalPacketsRead: Long = 0L
            private set

        @Volatile
        var totalPacketsDropped: Long = 0L
            private set

        @Volatile
        var totalFastFailSent: Long = 0L
            private set

        @Volatile
        var lastError: String = ""
            private set

        @Volatile
        var lastSyncEpochMs: Long = 0L
            private set

        fun isAnotherVpnActive(context: Context): Boolean {
            if (isServiceRunning) return false
            val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
                ?: return false
            val activeNet = cm.activeNetwork ?: return false
            val caps = cm.getNetworkCapabilities(activeNet) ?: return false
            return caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)
        }

        fun hasConsent(context: Context): Boolean = prepare(context) == null

        fun computeCurrentBlockedSet(
            context: Context,
            db: EngineDatabaseHelper = EngineDatabaseHelper(context),
        ): Set<String> {
            val now = SystemClock.elapsedRealtime()
            val config = db.getVpnRuleConfig()
            val monitored = db.getMonitoredPackages()
            val whitelist = WhitelistManager(context).getAllowedSnapshot()
            val antiDoom = db.getAntiDoomState()
            val usageLimitActive = antiDoom.enabled && antiDoom.cooldownRemainingSeconds(now) > 0L
            val overnightActive = db.getOvernightState().isCurrentlyBlocking()
            val focusActive = db.getFocusState().isActive(now)
            val cal = Calendar.getInstance()
            val minuteOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
            val resolved = VpnRuleResolver.resolveBlockedPackages(
                config = config,
                monitoredPackages = monitored,
                whitelistPackages = whitelist,
                usageLimitActive = usageLimitActive,
                overnightActive = overnightActive,
                focusActive = focusActive,
                minuteOfDay = minuteOfDay,
                ownPackageName = context.packageName,
            ).toMutableSet()

            if (config.blockOnUsageLimit) {
                val persisted = db.getAllTodayUsageMs()
                val eventsMs = runCatching {
                    dev.studyhelper.studyhelper.usage.UsageTracker(context).computeTodayPerPackageMs()
                }.getOrDefault(emptyMap())
                val usedByPkg = HashMap<String, Long>()
                for (p in (persisted.keys + eventsMs.keys)) {
                    usedByPkg[p] = dev.studyhelper.studyhelper.usage.UsageLimitEvaluator
                        .reconcileUsedMs(persisted[p] ?: 0L, eventsMs[p] ?: 0L)
                }
                for (rule in db.getAllPerAppRules()) {
                    if (rule.dailyTimerMinutes > 0 &&
                        (usedByPkg[rule.packageName] ?: 0L) >= rule.dailyTimerMinutes * 60_000L
                    ) {
                        resolved.add(rule.packageName)
                    }
                }
                for (group in config.groups) {
                    if (group.enabled && group.dailyLimitMinutes > 0) {
                        val sumMs = group.packages.sumOf { usedByPkg[it] ?: 0L }
                        if (sumMs >= group.dailyLimitMinutes * 60_000L) {
                            resolved.addAll(group.packages)
                        }
                    }
                }
                resolved.remove(context.packageName)
                resolved.removeAll(whitelist)
                resolved.removeAll(VpnRuleResolver.SYSTEM_ESSENTIAL_PACKAGES)
            }
            return resolved
        }

        fun sync(context: Context) {
            val appCtx = context.applicationContext
            val db = EngineDatabaseHelper(appCtx)
            val blocked = computeCurrentBlockedSet(appCtx, db)
            if (blocked.isEmpty()) {
                if (isServiceRunning) {
                    val stopIntent = Intent(appCtx, BlackholeVpnService::class.java).apply {
                        action = ACTION_STOP
                    }
                    runCatching { appCtx.startService(stopIntent) }
                }
                return
            }
            if (!hasConsent(appCtx)) {
                Log.w(TAG, "Cannot start Blackhole VPN: user consent needed")
                return
            }
            val startIntent = Intent(appCtx, BlackholeVpnService::class.java).apply {
                action = ACTION_START
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                ContextCompat.startForegroundService(appCtx, startIntent)
            } else {
                appCtx.startService(startIntent)
            }
        }

        fun detectSharedUidWarnings(
            context: Context,
            packages: Set<String>,
        ): List<VpnSharedUidWarning> {
            val pm = context.packageManager
            val installed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getInstalledPackages(0)
            }
            val byUid = HashMap<String, MutableList<String>>()
            for (info in installed) {
                val uid = info.sharedUserId ?: continue
                if (uid.isBlank()) continue
                byUid.getOrPut(uid) { ArrayList() }.add(info.packageName)
            }
            val warnings = ArrayList<VpnSharedUidWarning>()
            val seenUids = HashSet<String>()
            for (pkg in packages) {
                val uid = runCatching {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0)).sharedUserId
                    } else {
                        @Suppress("DEPRECATION")
                        pm.getPackageInfo(pkg, 0).sharedUserId
                    }
                }.getOrNull() ?: continue
                if (!seenUids.add(uid)) continue
                val siblings = byUid[uid] ?: continue
                if (siblings.size > 1) {
                    warnings.add(VpnSharedUidWarning(uid, siblings.sorted()))
                }
            }
            return warnings
        }

        fun isBatteryExempt(context: Context): Boolean {
            val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return false
            return pm.isIgnoringBatteryOptimizations(context.packageName)
        }

        fun openVpnSettingsIntent(): Intent = Intent(Settings.ACTION_VPN_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
    }

    private fun scheduleNextGroupTransition(db: EngineDatabaseHelper) {
        val cfg = db.getVpnRuleConfig()
        val schedules = cfg.groups.filter { it.enabled && it.scheduleEnabled && it.packages.isNotEmpty() }
        if (schedules.isEmpty()) return
        val cal = Calendar.getInstance()
        val nowMin = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val nowSec = cal.get(Calendar.SECOND)
        var minDelayMinutes = Int.MAX_VALUE
        for (g in schedules) {
            for (target in listOf(g.startMinute, g.endMinute)) {
                val delta = ((target - nowMin) % 1440 + 1440) % 1440
                val adj = if (delta == 0) 1440 else delta
                if (adj < minDelayMinutes) minDelayMinutes = adj
            }
        }
        if (minDelayMinutes == Int.MAX_VALUE) return
        val delayMs = (minDelayMinutes * 60_000L - nowSec * 1_000L).coerceAtLeast(1_000L)
        val am = getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val intent = Intent(this, BlackholeVpnService::class.java).apply { action = ACTION_START }
        val pi = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            PendingIntent.getForegroundService(
                this,
                4201,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        } else {
            PendingIntent.getService(
                this,
                4201,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        val triggerAt = SystemClock.elapsedRealtime() + delayMs
        try {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()) {
                am.setExactAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
        }
    }
}
