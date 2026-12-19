package dev.studyhelper.studyhelper.service

import android.accessibilityservice.AccessibilityService
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.inputmethod.InputMethodManager
import dev.studyhelper.studyhelper.R
import dev.studyhelper.studyhelper.apps.WhitelistManager
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.l10n.LocaleHelper
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.SettingsGuard
import dev.studyhelper.studyhelper.ui.BlockActivity
import dev.studyhelper.studyhelper.ui.BlockOverlayManager
import dev.studyhelper.studyhelper.usage.UsageLimitEngine
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService

/**
 * Foreground-package detector & blocking enforcement engine.
 *
 * Privacy invariant: `canRetrieveWindowContent="false"` in XML config.
 * Only inspects `event.packageName` and `event.className` on
 * `TYPE_WINDOW_STATE_CHANGED`, plus package-only `UsageStatsManager.queryEvents()`
 * on `TYPE_WINDOWS_CHANGED` for PiP/split-screen. Never reads screen text.
 */
class StudyHelperAccessibilityService : AccessibilityService() {

    private lateinit var store: EngineStore
    private lateinit var whitelistManager: WhitelistManager
    private lateinit var overlayManager: BlockOverlayManager
    private lateinit var protectionRepo: ProtectionRepository
    private lateinit var settingsGuard: SettingsGuard
    private lateinit var usageLimitEngine: UsageLimitEngine
    private val handler = Handler(Looper.getMainLooper())
    private val imePackages = HashSet<String>()
    private var screenReceiverRegistered = false

    private var currentForegroundPkg: String? = null
    private var lastLaunchedPkg: String? = null
    private var consecutiveStartElapsedMs: Long = 0L
    private var lastGuardTriggerElapsedMs: Long = 0L

    private val dailyLimitCheckRunnable = Runnable {
        val now = SystemClock.elapsedRealtime()
        usageLimitEngine.flushActiveHeartbeat(now)
        val pkg = currentForegroundPkg ?: return@Runnable
        if (!whitelistManager.isAlwaysAllowed(pkg)) {
            val launchCount = store.getDailyLaunchCount(pkg)
            val decision = usageLimitEngine.evaluatePackage(
                pkg = pkg,
                appName = resolveAppName(pkg),
                nowElapsedMs = now,
                launchCount = launchCount,
            )
            if (decision.isBlocked) {
                Log.i(TAG, "Mid-session limit reached on $pkg: ${decision.badgeLabel}")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = decision.badgeLabel,
                    subtitle = decision.subtitle,
                    isFocusSession = true,
                    persistUntilDismiss = true,
                )
                return@Runnable
            }
            decision.nextEnforcementDelayMs?.let { delayMs ->
                scheduleDailyLimitCheck(delayMs)
            }
        }
        checkActiveResumedForPipOrSplitScreen()
    }

    private val usageHeartbeatRunnable: Runnable = object : Runnable {
        override fun run() {
            val now = SystemClock.elapsedRealtime()
            usageLimitEngine.flushActiveHeartbeat(now)
            if (currentForegroundPkg != null && usageLimitEngine.isInteractive()) {
                handler.postDelayed(this, USAGE_HEARTBEAT_MS)
            }
        }
    }

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val now = SystemClock.elapsedRealtime()
            when (intent?.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    usageLimitEngine.onScreenOff(now)
                    handler.removeCallbacks(dailyLimitCheckRunnable)
                    handler.removeCallbacks(usageHeartbeatRunnable)
                    handler.removeCallbacks(antiDoomTicker)
                }
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    val pkg = currentForegroundPkg
                    if (pkg != null && !IGNORED_SYSTEM_PACKAGES.contains(pkg)) {
                        usageLimitEngine.onForegroundChanged(setOf(pkg), now)
                        handler.post(dailyLimitCheckRunnable)
                        handler.removeCallbacks(usageHeartbeatRunnable)
                        handler.postDelayed(usageHeartbeatRunnable, USAGE_HEARTBEAT_MS)
                    }
                }
                UsageLimitEngine.ACTION_ENFORCE_USAGE_LIMIT -> {
                    handler.post(dailyLimitCheckRunnable)
                }
            }
        }
    }

    private fun scheduleDailyLimitCheck(delayMs: Long) {
        val clamped = delayMs.coerceAtLeast(250L)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        handler.postDelayed(dailyLimitCheckRunnable, clamped)
        usageLimitEngine.scheduleExactEnforcement(clamped)
    }

    private val limitRunnable = Runnable {
        val pkg = currentForegroundPkg ?: return@Runnable
        val state = store.getAntiDoomState()
        val monitored = store.getMonitoredPackages()
        if (!state.enabled || !monitored.contains(pkg)) return@Runnable

        val now = SystemClock.elapsedRealtime()
        val blockUntil = now + state.blockMinutes * 60_000L
        store.setCooldownUntil(blockUntil, pkg)
        BlackholeVpnService.sync(this)
        consecutiveStartElapsedMs = 0L
        Log.i(TAG, "Anti-Doom limit reached on $pkg; blocking for ${state.blockMinutes}m")
        val lctx = LocaleHelper.localizedContext(this)
        triggerBlock(
            pkg = pkg,
            badgeLabel = lctx.getString(R.string.block_badge_cooldown),
            subtitle = "You reached your ${state.usageMinutes}m consecutive limit on ${resolveAppName(pkg)}.",
            isFocusSession = false,
        )
    }

    private val resetGraceRunnable = Runnable {
        consecutiveStartElapsedMs = 0L
        handler.removeCallbacks(antiDoomTicker)
    }

    private val antiDoomTicker: Runnable = object : Runnable {
        override fun run() {
            val pkg = currentForegroundPkg
            val state = store.getAntiDoomState()
            val monitored = store.getMonitoredPackages()
            if (!state.enabled || consecutiveStartElapsedMs <= 0L) {
                return
            }
            if (pkg != null && monitored.contains(pkg)) {
                val now = SystemClock.elapsedRealtime()
                if (now - consecutiveStartElapsedMs >= state.usageMinutes * 60_000L) {
                    limitRunnable.run()
                    return
                }
            }
            handler.postDelayed(this, 2_000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        store = EngineStore.getInstance(this)
        whitelistManager = WhitelistManager(this)
        protectionRepo = ProtectionRepository(this)
        settingsGuard = SettingsGuard.loadFromAssets(this)
        usageLimitEngine = UsageLimitEngine(this, store)
        activeUsageLimitEngine = usageLimitEngine
        overlayManager = BlockOverlayManager(this, store) {
            performGlobalAction(GLOBAL_ACTION_HOME)
        }
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
        imm?.inputMethodList?.forEach { imePackages.add(it.packageName) }
        if (!screenReceiverRegistered) {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_USER_PRESENT)
                addAction(UsageLimitEngine.ACTION_ENFORCE_USAGE_LIMIT)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(screenReceiver, filter, RECEIVER_NOT_EXPORTED)
            } else {
                @Suppress("UnspecifiedRegisterReceiverFlag")
                registerReceiver(screenReceiver, filter)
            }
            screenReceiverRegistered = true
        }
        EngineForegroundService.sync(this)
        Log.i(TAG, "StudyHelperAccessibilityService connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val eventType = event.eventType
        if (eventType == AccessibilityEvent.TYPE_WINDOWS_CHANGED) {
            handler.postDelayed({ checkActiveResumedForPipOrSplitScreen() }, 220L)
            return
        }
        if (eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }
        val pkg = event.packageName?.toString() ?: return
        if (pkg == packageName || IGNORED_SYSTEM_PACKAGES.contains(pkg) || imePackages.contains(pkg)) {
            return
        }

        currentForegroundPkg = pkg
        val now = SystemClock.elapsedRealtime()
        val lctx = LocaleHelper.localizedContext(this)

        // 1. Settings Guard (pure packageName + className matching when guards are active).
        val (protection, _) = protectionRepo.loadAndCheckpoint()
        if (protection.guardsActive()) {
            val cls = event.className?.toString()
            val shouldGuard = settingsGuard.shouldBlock(pkg, cls) ||
                (BlackholeVpnService.isServiceRunning &&
                    settingsGuard.shouldBlockVpnSettings(pkg, cls))
            if (shouldGuard) {
                if (now - lastGuardTriggerElapsedMs > GUARD_RATE_LIMIT_MS) {
                    lastGuardTriggerElapsedMs = now
                    protectionRepo.appendLog("tamper", "Blocked settings/VPN/uninstall access ($pkg).")
                    performGlobalAction(GLOBAL_ACTION_HOME)
                    if (overlayManager.canDraw()) {
                        overlayManager.show(
                            badgeLabel = lctx.getString(R.string.guard_protection_badge),
                            subtitle = lctx.getString(R.string.guard_protection_subtitle),
                            persistUntilDismiss = true,
                        )
                    }
                }
                return
            }
        }

        // 2. Active Focus Session ("Block All Apps Now"): block everything except essential whitelist.
        val focusState = store.getFocusState()
        if (focusState.isActive(now)) {
            if (!whitelistManager.isAlwaysAllowed(pkg)) {
                Log.i(TAG, "Blocked $pkg during active Focus Session")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = lctx.getString(R.string.block_badge_focus),
                    subtitle = "${resolveAppName(pkg)} is paused while your focus session is active.",
                    isFocusSession = true,
                )
                return
            }
        }

        // 3. Active Overnight Block: block everything except essential whitelist during bedtime window.
        val overnightState = store.getOvernightState()
        if (overnightState.isCurrentlyBlocking()) {
            if (!whitelistManager.isAlwaysAllowed(pkg)) {
                Log.i(TAG, "Blocked $pkg during Overnight Block")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = lctx.getString(R.string.block_badge_overnight),
                    subtitle = "${resolveAppName(pkg)} is resting until morning.",
                    isFocusSession = true,
                )
                return
            }
        }

        // 4. Per-App & Group Rules (launch limit, active period, daily timer, group schedule/limit).
        usageLimitEngine.onForegroundChanged(setOf(pkg), now)
        handler.removeCallbacks(usageHeartbeatRunnable)
        handler.postDelayed(usageHeartbeatRunnable, USAGE_HEARTBEAT_MS)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        usageLimitEngine.cancelExactEnforcement()

        if (!whitelistManager.isAlwaysAllowed(pkg)) {
            val isNewLaunch = pkg != lastLaunchedPkg
            lastLaunchedPkg = pkg
            val launchCount = if (isNewLaunch) {
                store.incrementDailyLaunch(pkg)
            } else {
                store.getDailyLaunchCount(pkg)
            }
            val decision = usageLimitEngine.evaluatePackage(
                pkg = pkg,
                appName = resolveAppName(pkg),
                nowElapsedMs = now,
                launchCount = launchCount,
            )
            if (decision.isBlocked) {
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = decision.badgeLabel,
                    subtitle = decision.subtitle,
                    isFocusSession = true,
                    persistUntilDismiss = true,
                )
                return
            }
            decision.nextEnforcementDelayMs?.let { delayMs ->
                scheduleDailyLimitCheck(delayMs)
            }
        }

        // 5. Anti-Doom Consecutive-Use Timer -> cooldown block.
        val state = store.getAntiDoomState()
        if (!state.enabled) {
            handler.removeCallbacks(limitRunnable)
            handler.removeCallbacks(resetGraceRunnable)
            handler.removeCallbacks(antiDoomTicker)
            consecutiveStartElapsedMs = 0L
            return
        }

        val monitored = store.getMonitoredPackages()
        if (monitored.contains(pkg)) {
            handler.removeCallbacks(resetGraceRunnable)

            if (state.cooldownRemainingSeconds(now) > 0L) {
                Log.i(TAG, "Blocked $pkg during active cooldown")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = lctx.getString(R.string.block_badge_cooldown),
                    subtitle = "${resolveAppName(pkg)} is taking a calm breather.",
                    isFocusSession = false,
                )
                return
            }

            if (consecutiveStartElapsedMs == 0L) {
                consecutiveStartElapsedMs = now
            }
            val limitMs = state.usageMinutes * 60_000L
            val elapsed = now - consecutiveStartElapsedMs
            val remainingMs = (limitMs - elapsed).coerceAtLeast(0L)
            handler.removeCallbacks(limitRunnable)
            handler.postDelayed(limitRunnable, remainingMs)
            handler.removeCallbacks(antiDoomTicker)
            handler.postDelayed(antiDoomTicker, 2_000L)
        } else {
            if (consecutiveStartElapsedMs > 0L) {
                handler.removeCallbacks(resetGraceRunnable)
                handler.postDelayed(resetGraceRunnable, GRACE_RESET_MS)
            }
        }
    }

    override fun onInterrupt() {
        handler.removeCallbacks(limitRunnable)
        handler.removeCallbacks(antiDoomTicker)
        handler.removeCallbacks(resetGraceRunnable)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        handler.removeCallbacks(usageHeartbeatRunnable)
        if (::usageLimitEngine.isInitialized) {
            usageLimitEngine.onScreenOff(SystemClock.elapsedRealtime())
        }
        if (::overlayManager.isInitialized) {
            overlayManager.dismiss()
        }
        Log.w(TAG, "StudyHelperAccessibilityService interrupted")
    }

    override fun onDestroy() {
        handler.removeCallbacks(limitRunnable)
        handler.removeCallbacks(antiDoomTicker)
        handler.removeCallbacks(resetGraceRunnable)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        handler.removeCallbacks(usageHeartbeatRunnable)
        if (::usageLimitEngine.isInitialized) {
            usageLimitEngine.onScreenOff(SystemClock.elapsedRealtime())
        }
        if (screenReceiverRegistered) {
            runCatching { unregisterReceiver(screenReceiver) }
            screenReceiverRegistered = false
        }
        activeUsageLimitEngine = null
        if (::overlayManager.isInitialized) {
            overlayManager.dismiss()
        }
        super.onDestroy()
    }

    private fun checkActiveResumedForPipOrSplitScreen() {
        val now = SystemClock.elapsedRealtime()
        val focusActive = store.getFocusState().isActive(now)
        val overnightActive = store.getOvernightState().isCurrentlyBlocking()
        val antiDoom = store.getAntiDoomState()
        val cooldownActive = antiDoom.enabled && antiDoom.cooldownRemainingSeconds(now) > 0L

        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager ?: return
        val endMs = System.currentTimeMillis()
        val beginMs = endMs - 2L * 3_600_000L
        val events = try {
            usm.queryEvents(beginMs, endMs)
        } catch (_: Exception) {
            return
        }
        val ev = UsageEvents.Event()
        val resumed = HashSet<String>()
        while (events.hasNextEvent()) {
            events.getNextEvent(ev)
            val p = ev.packageName ?: continue
            if (p == packageName || IGNORED_SYSTEM_PACKAGES.contains(p)) continue
            when (ev.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> resumed.add(p)
                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.ACTIVITY_STOPPED -> resumed.remove(p)
            }
        }
        if (resumed.isNotEmpty() && ::usageLimitEngine.isInitialized) {
            usageLimitEngine.onForegroundChanged(resumed, now)
        }
        val lctx = LocaleHelper.localizedContext(this)
        val monitored = store.getMonitoredPackages()
        for (pkg in resumed) {
            if ((focusActive || overnightActive) && !whitelistManager.isAlwaysAllowed(pkg)) {
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = if (focusActive) {
                        lctx.getString(R.string.block_badge_focus)
                    } else {
                        lctx.getString(R.string.block_badge_overnight)
                    },
                    subtitle = "${resolveAppName(pkg)} cannot stay open in Picture-in-Picture or Split Screen.",
                    isFocusSession = true,
                )
                return
            }
            if (cooldownActive && monitored.contains(pkg)) {
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = lctx.getString(R.string.block_badge_cooldown),
                    subtitle = "${resolveAppName(pkg)} is taking a calm breather.",
                    isFocusSession = false,
                )
                return
            }
            if (!whitelistManager.isAlwaysAllowed(pkg) && ::usageLimitEngine.isInitialized) {
                val decision = usageLimitEngine.evaluatePackage(
                    pkg = pkg,
                    appName = resolveAppName(pkg),
                    nowElapsedMs = now,
                    launchCount = store.getDailyLaunchCount(pkg),
                )
                if (decision.isBlocked) {
                    triggerBlock(
                        pkg = pkg,
                        badgeLabel = decision.badgeLabel,
                        subtitle = decision.subtitle,
                        isFocusSession = true,
                        persistUntilDismiss = true,
                    )
                    return
                }
            }
        }
    }

    private fun triggerBlock(
        pkg: String,
        badgeLabel: String,
        subtitle: String,
        isFocusSession: Boolean,
        persistUntilDismiss: Boolean = false,
    ) {
        if (overlayManager.canDraw()) {
            overlayManager.pauseBackgroundMedia()
            overlayManager.show(badgeLabel, subtitle, persistUntilDismiss)
            return
        }
        val appName = resolveAppName(pkg)
        val intent = Intent(this, BlockActivity::class.java).apply {
            putExtra(BlockActivity.EXTRA_APP_NAME, appName)
            putExtra(BlockActivity.EXTRA_IS_FOCUS, isFocusSession)
            putExtra(BlockActivity.EXTRA_BADGE_LABEL, badgeLabel)
            putExtra(BlockActivity.EXTRA_SUBTITLE, subtitle)
            addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
        }
        startActivity(intent)
    }

    private fun resolveAppName(pkg: String): String {
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getApplicationInfo(pkg, 0)
            }
            packageManager.getApplicationLabel(info).toString().trim()
                .takeUnless { it.isEmpty() } ?: pkg
        } catch (_: Exception) {
            pkg
        }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
        private const val USAGE_HEARTBEAT_MS = 15_000L
        private const val GRACE_RESET_MS = 15_000L
        private const val GUARD_RATE_LIMIT_MS = 1_200L

        @Volatile
        var activeUsageLimitEngine: UsageLimitEngine? = null
            private set

        private val IGNORED_SYSTEM_PACKAGES = setOf(
            "com.android.systemui",
            "com.google.android.inputmethod.latin",
            "com.google.android.permissioncontroller",
            "com.android.permissioncontroller",
            "com.samsung.android.honeyboard",
        )
    }
}
