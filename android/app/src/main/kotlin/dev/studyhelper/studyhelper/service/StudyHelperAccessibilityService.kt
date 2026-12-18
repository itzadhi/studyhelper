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
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.l10n.LocaleHelper
import dev.studyhelper.studyhelper.protection.NsfwBlocker
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.SettingsGuard
import dev.studyhelper.studyhelper.ui.BlockActivity
import dev.studyhelper.studyhelper.ui.BlockOverlayManager
import dev.studyhelper.studyhelper.ui.ReelsDynamicIslandManager
import dev.studyhelper.studyhelper.usage.UsageLimitEngine
import dev.studyhelper.studyhelper.usage.UsageTracker
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import dev.studyhelper.studyhelper.vpn.VpnRuleResolver
import java.util.Calendar

/**
 * Foreground-package detector & blocking enforcement engine.
 *
 * Privacy invariant: `canRetrieveWindowContent="false"` in XML config.
 * Only inspects `event.packageName` on `TYPE_WINDOW_STATE_CHANGED`.
 */
class StudyHelperAccessibilityService : AccessibilityService() {

    private lateinit var dbHelper: EngineDatabaseHelper
    private lateinit var whitelistManager: WhitelistManager
    private lateinit var overlayManager: BlockOverlayManager
    private lateinit var reelsIsland: ReelsDynamicIslandManager
    private lateinit var protectionRepo: ProtectionRepository
    private lateinit var settingsGuard: SettingsGuard
    private lateinit var nsfwBlocker: NsfwBlocker
    private lateinit var usageLimitEngine: UsageLimitEngine
    private val handler = Handler(Looper.getMainLooper())
    private val imePackages = HashSet<String>()
    private var screenReceiverRegistered = false

    private var currentForegroundPkg: String? = null
    private var lastLaunchedPkg: String? = null
    private var consecutiveStartElapsedMs: Long = 0L
    private var lastGuardTriggerElapsedMs: Long = 0L
    private var lastShortCheckElapsedMs: Long = 0L
    private var inShortVideoMode: Boolean = false
    private val reelDetector = ReelScrollDetector()

    private val dailyLimitCheckRunnable = Runnable {
        val now = SystemClock.elapsedRealtime()
        usageLimitEngine.flushActiveHeartbeat(now)
        val pkg = currentForegroundPkg ?: return@Runnable
        if (!whitelistManager.isAlwaysAllowed(pkg)) {
            val launchCount = dbHelper.getDailyLaunchCount(pkg)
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
        val state = dbHelper.getAntiDoomState()
        val monitored = dbHelper.getMonitoredPackages()
        if (!state.enabled || !monitored.contains(pkg)) return@Runnable

        val now = SystemClock.elapsedRealtime()
        val blockUntil = now + state.blockMinutes * 60_000L
        dbHelper.setCooldownUntil(blockUntil, pkg)
        BlackholeVpnService.sync(this)
        consecutiveStartElapsedMs = 0L
        Log.i(TAG, "Anti-Doom limit reached on $pkg; blocking for ${state.blockMinutes}m")
        triggerBlock(
            pkg = pkg,
            badgeLabel = "COOLDOWN ACTIVE",
            subtitle = "You reached your ${state.usageMinutes}m consecutive limit on ${resolveAppName(pkg)}.",
            isFocusSession = false,
        )
    }

    private val resetGraceRunnable = Runnable {
        consecutiveStartElapsedMs = 0L
        inShortVideoMode = false
        reelDetector.reset()
        dbHelper.setReelCount(0)
        reelsIsland.dismiss()
        handler.removeCallbacks(antiDoomTicker)
    }

    private val antiDoomTicker: Runnable = object : Runnable {
        override fun run() {
            val pkg = currentForegroundPkg
            val state = dbHelper.getAntiDoomState()
            val monitored = dbHelper.getMonitoredPackages()
            if (!state.enabled || state.reelLimitEnabled || consecutiveStartElapsedMs <= 0L) {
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
        dbHelper = EngineDatabaseHelper(this)
        whitelistManager = WhitelistManager(this)
        protectionRepo = ProtectionRepository(this)
        settingsGuard = SettingsGuard.loadFromAssets(this)
        nsfwBlocker = NsfwBlocker.loadFromAssets(this)
        usageLimitEngine = UsageLimitEngine(this, dbHelper)
        activeUsageLimitEngine = usageLimitEngine
        reelsIsland = ReelsDynamicIslandManager(this)
        overlayManager = BlockOverlayManager(this, dbHelper) {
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
        if (eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED) {
            handleReelScroll(event, isContentChange = false)
            return
        }
        if (eventType == AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED) {
            checkNsfwInBrowser(event)
            return
        }
        if (eventType == AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) {
            checkNsfwInBrowser(event)
            val fgPkg = currentForegroundPkg
            if (fgPkg != null && ReelScrollDetector.supportsShortVideoDetection(fgPkg)) {
                updateShortVideoMode(fgPkg, SystemClock.elapsedRealtime(), force = false)
            }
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

        // 0a. Offline NSFW Website Blocker (browsers only, boolean match only).
        if (checkNsfwInBrowser(event)) return

        // 0. Settings Guard (active in PROTECTED and REQUESTED states).
        val (protection, _) = protectionRepo.loadAndCheckpoint()
        if (protection.guardsActive()) {
            val eventTexts = event.text.map { it.toString() }
            val cls = event.className?.toString()
            val shouldGuard = settingsGuard.shouldBlock(pkg, cls, eventTexts) ||
                (BlackholeVpnService.isServiceRunning &&
                    settingsGuard.shouldBlockVpnSettings(pkg, cls, eventTexts))
            if (shouldGuard) {
                if (now - lastGuardTriggerElapsedMs > GUARD_RATE_LIMIT_MS) {
                    lastGuardTriggerElapsedMs = now
                    protectionRepo.appendLog("tamper", "Blocked settings/VPN/uninstall access ($pkg).")
                    performGlobalAction(GLOBAL_ACTION_HOME)
                    if (overlayManager.canDraw()) {
                        val lctx = LocaleHelper.localizedContext(this)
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

        // 1. Focus Session ("Block All Apps Now"): block everything except essential whitelist.
        val focusState = dbHelper.getFocusState()
        if (focusState.isActive(now)) {
            if (!whitelistManager.isAlwaysAllowed(pkg)) {
                Log.i(TAG, "Blocked $pkg during active Focus Session")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = "FOCUS SESSION ACTIVE",
                    subtitle = "${resolveAppName(pkg)} is paused while your focus session is active.",
                    isFocusSession = true,
                )
                return
            }
        }

        // 2. Overnight Block: block everything except essential whitelist during bedtime window.
        val overnightState = dbHelper.getOvernightState()
        if (overnightState.isCurrentlyBlocking()) {
            if (!whitelistManager.isAlwaysAllowed(pkg)) {
                Log.i(TAG, "Blocked $pkg during Overnight Block")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = "OVERNIGHT BLOCK",
                    subtitle = "${resolveAppName(pkg)} is resting until morning.",
                    isFocusSession = true,
                )
                return
            }
        }

        // 2b. Per-App & Restriction Group Rules (launch limit, active period, daily timer, group schedule/limit).
        usageLimitEngine.onForegroundChanged(setOf(pkg), now)
        handler.removeCallbacks(usageHeartbeatRunnable)
        handler.postDelayed(usageHeartbeatRunnable, USAGE_HEARTBEAT_MS)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        usageLimitEngine.cancelExactEnforcement()

        if (!whitelistManager.isAlwaysAllowed(pkg)) {
            val isNewLaunch = pkg != lastLaunchedPkg
            lastLaunchedPkg = pkg
            val launchCount = if (isNewLaunch) {
                dbHelper.incrementDailyLaunch(pkg)
            } else {
                dbHelper.getDailyLaunchCount(pkg)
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

        // 3. Anti-Doom Scrolling: consecutive-use timer + optional Reels counter -> cooldown block.
        val state = dbHelper.getAntiDoomState()
        if (!state.enabled) {
            handler.removeCallbacks(limitRunnable)
            handler.removeCallbacks(resetGraceRunnable)
            consecutiveStartElapsedMs = 0L
            reelsIsland.dismiss()
            return
        }

        val monitored = dbHelper.getMonitoredPackages()
        if (monitored.contains(pkg)) {
            handler.removeCallbacks(resetGraceRunnable)

            if (state.cooldownRemainingSeconds(now) > 0L) {
                reelsIsland.dismiss()
                Log.i(TAG, "Blocked $pkg during active cooldown")
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = "COOLDOWN ACTIVE",
                    subtitle = "${resolveAppName(pkg)} is in cooldown.",
                    isFocusSession = false,
                )
                return
            }

            if (state.reelLimitEnabled) {
                handler.removeCallbacks(limitRunnable)
                handler.removeCallbacks(antiDoomTicker)
                consecutiveStartElapsedMs = 0L
                updateShortVideoMode(pkg, now, force = true)
            } else {
                inShortVideoMode = false
                reelsIsland.dismiss()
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
            }
        } else {
            inShortVideoMode = false
            reelsIsland.dismiss()
            if (consecutiveStartElapsedMs > 0L || state.reelLimitEnabled) {
                handler.removeCallbacks(resetGraceRunnable)
                handler.postDelayed(resetGraceRunnable, GRACE_RESET_MS)
            }
        }
    }

    private fun checkNsfwInBrowser(event: AccessibilityEvent): Boolean {
        val pkg = event.packageName?.toString() ?: return false
        if (!nsfwBlocker.isBrowser(pkg) || !dbHelper.isNsfwBlockEnabled()) return false

        val texts = ArrayList<String>()
        event.contentDescription?.toString()?.let { texts.add(it) }
        event.text.forEach { texts.add(it.toString()) }

        // Read ONLY known browser URL-bar view IDs (never general page text).
        val root = rootInActiveWindow
        if (root != null) {
            for (viewId in nsfwBlocker.urlBarViewIdsFor(pkg)) {
                val nodes = runCatching { root.findAccessibilityNodeInfosByViewId(viewId) }.getOrNull()
                nodes?.forEach { node ->
                    node.text?.toString()?.let { texts.add(it) }
                }
            }
        }

        val custom = dbHelper.getCustomNsfwPatterns()
        if (!nsfwBlocker.shouldBlock(pkg, texts, custom)) return false

        val now = SystemClock.elapsedRealtime()
        if (now - lastGuardTriggerElapsedMs > GUARD_RATE_LIMIT_MS) {
            lastGuardTriggerElapsedMs = now
            Log.i(TAG, "Blocked NSFW URL/search in $pkg")
            performGlobalAction(GLOBAL_ACTION_HOME)
            triggerBlock(
                pkg = pkg,
                badgeLabel = "NSFW BLOCKED",
                subtitle = "Adult & NSFW websites are blocked by StudyHelper.",
                isFocusSession = true,
                persistUntilDismiss = true,
            )
        }
        return true
    }

    private fun handleReelScroll(event: AccessibilityEvent, isContentChange: Boolean) {
        val pkg = event.packageName?.toString() ?: currentForegroundPkg ?: return
        if (pkg == packageName || IGNORED_SYSTEM_PACKAGES.contains(pkg) || imePackages.contains(pkg)) {
            return
        }
        val state = dbHelper.getAntiDoomState()
        if (!state.enabled || !state.reelLimitEnabled) return
        val monitored = dbHelper.getMonitoredPackages()
        if (!monitored.contains(pkg)) return

        val now = SystemClock.elapsedRealtime()
        if (state.cooldownRemainingSeconds(now) > 0L) return

        if (!inShortVideoMode) {
            updateShortVideoMode(pkg, now, force = true)
            if (!inShortVideoMode) return
        }

        val counted = reelDetector.shouldCountEvent(
            isScrollEvent = !isContentChange,
            isContentChangeEvent = isContentChange,
            className = event.className?.toString(),
            contentChangeTypes = event.contentChangeTypes,
            fromIndex = event.fromIndex,
            nowElapsedMs = now,
        )
        if (!counted) return

        val nextCount = state.currentReelCount + 1
        dbHelper.setReelCount(nextCount)
        Log.i(
            TAG,
            "Reel counted ($nextCount/${state.maxReels}) on $pkg " +
                "[contentChange=$isContentChange, cls=${event.className}, types=${event.contentChangeTypes}]",
        )
        reelsIsland.showOrUpdate(nextCount, state.maxReels)

        if (nextCount >= state.maxReels) {
            reelsIsland.dismiss()
            reelDetector.reset()
            dbHelper.setReelCount(0)
            val blockUntil = now + state.blockMinutes * 60_000L
            dbHelper.setCooldownUntil(blockUntil, pkg)
            BlackholeVpnService.sync(this)
            consecutiveStartElapsedMs = 0L
            handler.removeCallbacks(limitRunnable)
            triggerBlock(
                pkg = pkg,
                badgeLabel = "REEL LIMIT REACHED",
                subtitle = "You watched ${state.maxReels} reels on ${resolveAppName(pkg)}. Take a ${state.blockMinutes}m breather.",
                isFocusSession = false,
            )
        }
    }

    override fun onInterrupt() {
        handler.removeCallbacks(limitRunnable)
        handler.removeCallbacks(antiDoomTicker)
        handler.removeCallbacks(resetGraceRunnable)
        handler.removeCallbacks(dailyLimitCheckRunnable)
        handler.removeCallbacks(usageHeartbeatRunnable)
        usageLimitEngine.onScreenOff(SystemClock.elapsedRealtime())
        overlayManager.dismiss()
        reelsIsland.dismiss()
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
        overlayManager.dismiss()
        reelsIsland.dismiss()
        super.onDestroy()
    }

    private fun checkActiveResumedForPipOrSplitScreen() {
        val now = SystemClock.elapsedRealtime()
        val focusActive = dbHelper.getFocusState().isActive(now)
        val overnightActive = dbHelper.getOvernightState().isCurrentlyBlocking()
        val antiDoom = dbHelper.getAntiDoomState()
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
        val monitored = dbHelper.getMonitoredPackages()
        for (pkg in resumed) {
            if ((focusActive || overnightActive) && !whitelistManager.isAlwaysAllowed(pkg)) {
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = if (focusActive) "FOCUS SESSION ACTIVE" else "OVERNIGHT BLOCK",
                    subtitle = "${resolveAppName(pkg)} cannot stay open in Picture-in-Picture or Split Screen.",
                    isFocusSession = true,
                )
                return
            }
            if (cooldownActive && monitored.contains(pkg)) {
                triggerBlock(
                    pkg = pkg,
                    badgeLabel = "COOLDOWN ACTIVE",
                    subtitle = "${resolveAppName(pkg)} is in cooldown.",
                    isFocusSession = false,
                )
                return
            }
            if (!whitelistManager.isAlwaysAllowed(pkg) && ::usageLimitEngine.isInitialized) {
                val decision = usageLimitEngine.evaluatePackage(
                    pkg = pkg,
                    appName = resolveAppName(pkg),
                    nowElapsedMs = now,
                    launchCount = dbHelper.getDailyLaunchCount(pkg),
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

    private fun updateShortVideoMode(pkg: String, now: Long, force: Boolean) {
        if (!force && now - lastShortCheckElapsedMs < SHORT_CHECK_THROTTLE_MS) return
        lastShortCheckElapsedMs = now

        val state = dbHelper.getAntiDoomState()
        val monitored = dbHelper.getMonitoredPackages()
        if (!state.enabled ||
            !state.reelLimitEnabled ||
            !monitored.contains(pkg) ||
            state.cooldownRemainingSeconds(now) > 0L
        ) {
            if (inShortVideoMode) {
                inShortVideoMode = false
                reelsIsland.dismiss()
            }
            return
        }

        val active = isShortVideoActiveInWindow(pkg)
        if (active && !inShortVideoMode) {
            inShortVideoMode = true
            reelDetector.markAppEntered(now)
            Log.i(TAG, "Entered Shorts/Reels mode in $pkg (${state.currentReelCount}/${state.maxReels})")
            reelsIsland.showOrUpdate(state.currentReelCount, state.maxReels)
        } else if (!active && inShortVideoMode) {
            inShortVideoMode = false
            reelsIsland.dismiss()
            Log.i(TAG, "Exited Shorts/Reels mode in $pkg")
        }
    }

    private fun isShortVideoActiveInWindow(pkg: String): Boolean {
        if (ReelScrollDetector.isAlwaysShortVideoApp(pkg)) return true
        val viewIds = ReelScrollDetector.shortVideoViewIdsFor(pkg)
        if (viewIds.isEmpty()) return false
        val root = rootInActiveWindow ?: return false
        for (viewId in viewIds) {
            val nodes = runCatching { root.findAccessibilityNodeInfosByViewId(viewId) }.getOrNull()
            if (!nodes.isNullOrEmpty() && nodes.any { it.isVisibleToUser }) {
                return true
            }
        }
        return false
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
        @Volatile
        var activeUsageLimitEngine: UsageLimitEngine? = null
            private set
        private const val GUARD_RATE_LIMIT_MS = 1_200L
        private const val SHORT_CHECK_THROTTLE_MS = 350L
        private const val REEL_SCROLL_DEBOUNCE_MS = 1_400L
        private const val REEL_CONTENT_DEBOUNCE_MS = 2_400L
        private val IGNORED_SYSTEM_PACKAGES = setOf(
            "com.android.systemui",
            "com.google.android.inputmethod.latin",
            "com.google.android.permissioncontroller",
            "com.android.permissioncontroller",
            "com.samsung.android.honeyboard",
        )
    }
}
