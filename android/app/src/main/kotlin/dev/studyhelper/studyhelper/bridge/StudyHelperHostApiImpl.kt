package dev.studyhelper.studyhelper.bridge

import android.Manifest
import android.app.Activity
import android.app.AppOpsManager
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import android.text.TextUtils
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.MainActivity
import dev.studyhelper.studyhelper.admin.StudyHelperDeviceAdminReceiver
import dev.studyhelper.studyhelper.apps.InstalledAppsRepository
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.InvincibleWindowConfig
import dev.studyhelper.studyhelper.protection.InvincibleWindowStateMachine
import dev.studyhelper.studyhelper.protection.InvincibleWindowStatus
import dev.studyhelper.studyhelper.protection.PerAppRule
import dev.studyhelper.studyhelper.protection.ProtectionRecord
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.ProtectionStateMachine
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.protection.ReminderStyle
import dev.studyhelper.studyhelper.protection.StrictnessDelta
import dev.studyhelper.studyhelper.protection.StrictnessPolicy
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
import dev.studyhelper.studyhelper.updatecheck.UpdateCheckBridge
import dev.studyhelper.studyhelper.usage.UsageTracker
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import dev.studyhelper.studyhelper.vpn.VpnChangePolicy
import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import dev.studyhelper.studyhelper.vpn.VpnRuleConfig
import java.util.concurrent.Executors

class StudyHelperHostApiImpl(
    private val activity: Activity,
) : StudyHelperHostApi {

    private var askedNotificationOnce = false
    private val dbHelper = EngineDatabaseHelper(activity)
    private val appsRepository = InstalledAppsRepository(activity)
    private val usageTracker = UsageTracker(activity)
    private val protectionRepo = ProtectionRepository(activity)
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun getPermissionStatus(): PermissionStatus {
        return PermissionStatus(
            usageAccess = hasUsageStatsPermission(),
            accessibility = isAccessibilityServiceEnabled(),
            overlay = Settings.canDrawOverlays(activity),
            notifications = hasNotificationPermission(),
            batteryOptimization = isIgnoringBatteryOptimizations(),
            deviceAdmin = isDeviceAdminActive(),
        )
    }

    override fun requestPermission(type: PermissionType) {
        Log.i(TAG, "Requesting permission: $type")
        when (type) {
            PermissionType.USAGE_ACCESS -> openUsageAccessSettings()
            PermissionType.ACCESSIBILITY -> openAccessibilitySettings()
            PermissionType.OVERLAY -> openOverlaySettings()
            PermissionType.NOTIFICATIONS -> requestNotifications()
            PermissionType.BATTERY_OPTIMIZATION -> requestBatteryExemption()
            PermissionType.DEVICE_ADMIN -> requestDeviceAdmin()
        }
    }

    override fun openOemBatterySettings() {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", activity.packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivitySafely(intent)
    }

    override fun getInstalledApps(
        includeIcons: Boolean,
        callback: (Result<List<AppInfo>>) -> Unit,
    ) {
        ioExecutor.execute {
            val result = runCatching {
                val monitored = dbHelper.getMonitoredPackages()
                appsRepository.loadLaunchableApps(monitored, includeIcons)
            }
            mainHandler.post { callback(result) }
        }
    }

    override fun getMonitoredPackages(): List<String> {
        return dbHelper.getMonitoredPackages().toList()
    }

    override fun setAppMonitored(packageName: String, monitored: Boolean) {
        val st = evaluateInvincibleWindow()
        requireInvincibleWindowOpen()
        if (st.config.enabled && !monitored && dbHelper.getMonitoredPackages().contains(packageName)) {
            throw FlutterError("ONE_WAY_LOCKED", "Cannot unmonitor apps while Invincible Mode is active.", null)
        }
        dbHelper.setAppMonitored(packageName, monitored)
        BlackholeVpnService.sync(activity)
    }

    override fun setMonitoredPackages(packages: List<String>) {
        val st = evaluateInvincibleWindow()
        requireInvincibleWindowOpen()
        if (st.config.enabled) {
            val old = dbHelper.getMonitoredPackages()
            if (!packages.toSet().containsAll(old)) {
                throw FlutterError("ONE_WAY_LOCKED", "Cannot remove monitored apps while Invincible Mode is active.", null)
            }
        }
        dbHelper.setMonitoredPackages(packages)
        BlackholeVpnService.sync(activity)
    }

    override fun getUsageStats(callback: (Result<UsageStatsSnapshot>) -> Unit) {
        ioExecutor.execute {
            val result = runCatching {
                val hasAccess = hasUsageStatsPermission()
                val monitored = dbHelper.getMonitoredPackages()
                usageTracker.collectSnapshot(hasAccess, monitored)
            }
            mainHandler.post { callback(result) }
        }
    }

    override fun getAntiDoomConfig(): AntiDoomConfig {
        val state = dbHelper.getAntiDoomState()
        return AntiDoomConfig(
            enabled = state.enabled,
            usageMinutes = state.usageMinutes.toLong(),
            blockMinutes = state.blockMinutes.toLong(),
            cooldownRemainingSeconds = state.cooldownRemainingSeconds(),
            reelLimitEnabled = state.reelLimitEnabled,
            maxReels = state.maxReels.toLong(),
            currentReelCount = state.currentReelCount.toLong(),
        )
    }

    override fun setAntiDoomConfig(
        enabled: Boolean,
        usageMinutes: Long,
        blockMinutes: Long,
        reelLimitEnabled: Boolean,
        maxReels: Long,
    ) {
        val st = evaluateInvincibleWindow()
        requireInvincibleWindowOpen()
        if (st.config.enabled) {
            val old = dbHelper.getAntiDoomState()
            if (old.enabled && !enabled) {
                throw FlutterError("ONE_WAY_LOCKED", "Cannot disable Anti-Doom while Invincible Mode is active.", null)
            }
            if (old.enabled && usageMinutes > old.usageMinutes) {
                throw FlutterError("ONE_WAY_LOCKED", "Cannot raise usage limit while Invincible Mode is active.", null)
            }
            if (old.enabled && blockMinutes < old.blockMinutes) {
                throw FlutterError("ONE_WAY_LOCKED", "Cannot shorten block duration while Invincible Mode is active.", null)
            }
            if (old.enabled && old.reelLimitEnabled && maxReels > old.maxReels) {
                throw FlutterError("ONE_WAY_LOCKED", "Cannot raise reel limit while Invincible Mode is active.", null)
            }
        }
        dbHelper.setAntiDoomConfig(
            enabled = enabled,
            usageMinutes = usageMinutes.toInt(),
            blockMinutes = blockMinutes.toInt(),
            reelLimitEnabled = reelLimitEnabled,
            maxReels = maxReels.toInt(),
        )
        EngineForegroundService.sync(activity)
    }

    override fun getLocale(): String {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString("app_locale", "en") ?: "en"
    }

    override fun setLocale(localeCode: String) {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString("app_locale", localeCode).apply()
        dev.studyhelper.studyhelper.l10n.LocaleHelper.applyAppLocale(activity, localeCode)
        EngineForegroundService.sync(activity)
    }

    override fun getNsfwBlockEnabled(): Boolean = dbHelper.isNsfwBlockEnabled()

    override fun setNsfwBlockEnabled(enabled: Boolean) {
        val st = evaluateInvincibleWindow()
        requireInvincibleWindowOpen()
        if (st.config.enabled && dbHelper.isNsfwBlockEnabled() && !enabled) {
            throw FlutterError("ONE_WAY_LOCKED", "Cannot disable NSFW blocker while Invincible Mode is active.", null)
        }
        dbHelper.setNsfwBlockEnabled(enabled)
    }

    override fun getCustomNsfwPatterns(): List<String> = dbHelper.getCustomNsfwPatterns()

    override fun setCustomNsfwPatterns(patterns: List<String>) {
        requireInvincibleWindowOpen()
        dbHelper.setCustomNsfwPatterns(patterns)
    }

    override fun getThemeMode(): AppThemeMode {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getInt(MainActivity.KEY_THEME_MODE, AppThemeMode.DARK.raw)
        return AppThemeMode.ofRaw(raw) ?: AppThemeMode.DARK
    }

    override fun setThemeMode(mode: AppThemeMode) {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putInt(MainActivity.KEY_THEME_MODE, mode.raw).apply()
    }

    override fun getFocusSessionState(): FocusSessionState {
        val state = dbHelper.getFocusState()
        val remaining = state.remainingSeconds()
        return FocusSessionState(
            active = remaining > 0L,
            durationMinutes = state.durationMinutes.toLong(),
            remainingSeconds = remaining,
            locked = state.locked,
        )
    }

    override fun startFocusSession(durationMinutes: Long, locked: Boolean) {
        requireInvincibleWindowOpen(
            allowOutside = InvincibleWindowStateMachine.ALLOW_BLOCK_NOW_OUTSIDE_WINDOW,
        )
        dbHelper.startFocusSession(durationMinutes.toInt(), locked)
        EngineForegroundService.sync(activity)
        BlackholeVpnService.sync(activity)
    }

    override fun stopFocusSession() {
        val current = dbHelper.getFocusState()
        if (current.locked && current.isActive()) {
            Log.w(TAG, "Refused to stop locked Focus Session early")
            return
        }
        dbHelper.stopFocusSession()
        EngineForegroundService.sync(activity)
        BlackholeVpnService.sync(activity)
    }

    override fun getOvernightConfig(): OvernightConfig {
        val state = dbHelper.getOvernightState()
        return OvernightConfig(
            enabled = state.enabled,
            startHour = state.startHour.toLong(),
            startMinute = state.startMinute.toLong(),
            endHour = state.endHour.toLong(),
            endMinute = state.endMinute.toLong(),
            nightStreak = state.nightStreak.toLong(),
            isCurrentlyBlocking = state.isCurrentlyBlocking(),
        )
    }

    override fun setOvernightConfig(
        enabled: Boolean,
        startHour: Long,
        startMinute: Long,
        endHour: Long,
        endMinute: Long,
    ) {
        val st = evaluateInvincibleWindow()
        requireInvincibleWindowOpen()
        if (st.config.enabled && dbHelper.getOvernightState().enabled && !enabled) {
            throw FlutterError("ONE_WAY_LOCKED", "Cannot disable Overnight Block while Invincible Mode is active.", null)
        }
        dbHelper.setOvernightConfig(
            enabled = enabled,
            startHour = startHour.toInt(),
            startMinute = startMinute.toInt(),
            endHour = endHour.toInt(),
            endMinute = endMinute.toInt(),
        )
        EngineForegroundService.sync(activity)
        BlackholeVpnService.sync(activity)
    }

    override fun getProtectionState(): ProtectionState {
        val (rec, snap) = protectionRepo.loadAndCheckpoint()
        return toPigeonProtectionState(rec, snap.trustedElapsedMs)
    }

    override fun enableProtection(pin: String): Boolean {
        if (pin.trim().length < 4) return false
        protectionRepo.enableProtection(pin.trim())
        EngineForegroundService.sync(activity)
        return true
    }

    override fun requestDisable(pin: String, phrase: String): Boolean {
        requireInvincibleWindowOpen()
        val ok = protectionRepo.requestDisable(pin.trim(), phrase)
        if (ok) EngineForegroundService.sync(activity)
        return ok
    }

    override fun requestPinReset(phrase: String): Boolean {
        requireInvincibleWindowOpen()
        val ok = protectionRepo.requestPinReset(phrase)
        if (ok) EngineForegroundService.sync(activity)
        return ok
    }

    override fun cancelRequest(): ProtectionState {
        val rec = protectionRepo.cancelRequest()
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        EngineForegroundService.sync(activity)
        return toPigeonProtectionState(rec, snap.trustedElapsedMs)
    }

    override fun completeDisable(pin: String): Boolean {
        val ok = protectionRepo.completeDisable(pin.trim())
        if (ok) EngineForegroundService.sync(activity)
        return ok
    }

    override fun getTamperLog(): List<String> = protectionRepo.getLogs("tamper")

    override fun getClockEvents(): List<String> = protectionRepo.getLogs("clock")

    override fun getVpnState(): VpnState {
        val now = SystemClock.elapsedRealtime()
        val config = dbHelper.getVpnRuleConfig()
        val (rec, _) = protectionRepo.loadAndCheckpoint()
        val editOpen = VpnChangePolicy.isEditWindowOpen(now, rec.status, config)
        val editRemSec = if (rec.status == ProtectionStatus.UNPROTECTED ||
            rec.status == ProtectionStatus.UNLOCK_WINDOW
        ) {
            0L
        } else {
            ((config.editWindowUntilElapsedMs - now).coerceAtLeast(0L)) / 1000L
        }
        val effectiveBlocked = BlackholeVpnService.computeCurrentBlockedSet(activity, dbHelper)
        val warnings = BlackholeVpnService.detectSharedUidWarnings(
            activity,
            config.blockedPackages + effectiveBlocked,
        ).map { w ->
            VpnSharedUidWarning(sharedUid = w.sharedUid, packages = w.packages)
        }
        return VpnState(
            hasConsent = BlackholeVpnService.hasConsent(activity),
            isRunning = BlackholeVpnService.isServiceRunning,
            quickBlockEnabled = config.quickBlockEnabled,
            blockedPackages = config.blockedPackages.sorted(),
            activeBlockedPackages = effectiveBlocked.sorted(),
            groups = config.groups.map { g ->
                VpnGroup(
                    id = g.id,
                    name = g.name,
                    packages = g.packages.sorted(),
                    enabled = g.enabled,
                    scheduleEnabled = g.scheduleEnabled,
                    startMinute = g.startMinute.toLong(),
                    endMinute = g.endMinute.toLong(),
                    dailyLimitMinutes = g.dailyLimitMinutes.toLong(),
                    daysMask = g.daysMask.toLong(),
                    cutInternet = g.cutInternet,
                )
            },
            blockOnUsageLimit = config.blockOnUsageLimit,
            blockOnOvernight = config.blockOnOvernight,
            blockOnFocus = config.blockOnFocus,
            editWindowOpen = editOpen,
            editWindowRemainingSeconds = editRemSec,
            todayBlockedAttempts = dbHelper.getTodayVpnBlockedCount(),
            sharedUidWarnings = warnings,
        )
    }

    override fun setInternetBlock(packageName: String, enabled: Boolean): Boolean {
        val old = dbHelper.getVpnRuleConfig()
        val nextSet = LinkedHashSet(old.blockedPackages)
        if (enabled) nextSet.add(packageName) else nextSet.remove(packageName)
        val nextQuick = if (enabled) true else old.quickBlockEnabled
        return applyVpnConfigChange(
            old,
            old.copy(quickBlockEnabled = nextQuick, blockedPackages = nextSet),
        )
    }

    override fun setVpnGroup(group: VpnGroup): Boolean {
        val old = dbHelper.getVpnRuleConfig()
        val mapped = VpnGroupRule(
            id = group.id,
            name = group.name,
            packages = group.packages.toSet(),
            enabled = group.enabled,
            scheduleEnabled = group.scheduleEnabled,
            startMinute = group.startMinute.toInt(),
            endMinute = group.endMinute.toInt(),
            dailyLimitMinutes = group.dailyLimitMinutes.toInt(),
            daysMask = group.daysMask.toInt(),
            cutInternet = group.cutInternet,
        )
        val nextGroups = old.groups.filterNot { it.id == mapped.id } + mapped
        return applyVpnConfigChange(old, old.copy(groups = nextGroups))
    }

    override fun deleteVpnGroup(groupId: String): Boolean {
        val old = dbHelper.getVpnRuleConfig()
        val nextGroups = old.groups.filterNot { it.id == groupId }
        return applyVpnConfigChange(old, old.copy(groups = nextGroups))
    }

    override fun setVpnQuickToggle(enabled: Boolean): Boolean {
        val old = dbHelper.getVpnRuleConfig()
        return applyVpnConfigChange(old, old.copy(quickBlockEnabled = enabled))
    }

    override fun setVpnTriggerOptions(
        blockOnUsageLimit: Boolean,
        blockOnOvernight: Boolean,
        blockOnFocus: Boolean,
    ): Boolean {
        val old = dbHelper.getVpnRuleConfig()
        return applyVpnConfigChange(
            old,
            old.copy(
                blockOnUsageLimit = blockOnUsageLimit,
                blockOnOvernight = blockOnOvernight,
                blockOnFocus = blockOnFocus,
            ),
        )
    }

    override fun openVpnEditWindow(pin: String): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled) {
            Log.w(TAG, "Refused legacy openVpnEditWindow while Invincible Mode is active")
            return false
        }
        val (rec, _) = protectionRepo.loadAndCheckpoint()
        if (rec.guardsActive() && !protectionRepo.verifyPin(pin.trim())) {
            return false
        }
        val old = dbHelper.getVpnRuleConfig()
        val until = SystemClock.elapsedRealtime() + EDIT_WINDOW_MS
        dbHelper.saveVpnRuleConfig(old.copy(editWindowUntilElapsedMs = until))
        return true
    }

    override fun getBlockedAttemptStats(): List<VpnAttemptStat> {
        return dbHelper.getVpnAttemptStats(7).map { s ->
            VpnAttemptStat(
                dayKey = s.dayKey,
                packageName = s.packageName,
                attemptCount = s.attemptCount,
                blockedSeconds = s.blockedSeconds,
            )
        }
    }

    override fun getVpnHardeningStatus(): VpnHardeningStatus {
        val (rec, _) = protectionRepo.loadAndCheckpoint()
        return VpnHardeningStatus(
            hasConsent = BlackholeVpnService.hasConsent(activity),
            isRunning = BlackholeVpnService.isServiceRunning,
            isAlwaysOn = BlackholeVpnService.isAlwaysOnCached,
            isLockdown = BlackholeVpnService.isLockdownCached,
            batteryExempt = BlackholeVpnService.isBatteryExempt(activity),
            settingsGuardActive = rec.guardsActive() && isAccessibilityServiceEnabled(),
            rulesIntegrityValid = dbHelper.isVpnRulesIntegrityValid(),
        )
    }

    override fun getVpnDiagnostics(): VpnDiagnostics {
        val active = BlackholeVpnService.activeBlockedPackages
        return VpnDiagnostics(
            hasConsent = BlackholeVpnService.hasConsent(activity),
            isRunning = BlackholeVpnService.isServiceRunning,
            allowedPackageCount = active.size.toLong(),
            lastException = BlackholeVpnService.lastError,
            packetsRead = BlackholeVpnService.totalPacketsRead,
            packetsDropped = BlackholeVpnService.totalPacketsDropped,
            fastFailSent = BlackholeVpnService.totalFastFailSent,
            activeRuleSet = active.sorted(),
            lastSyncEpochMs = BlackholeVpnService.lastSyncEpochMs,
            anotherVpnActive = BlackholeVpnService.isAnotherVpnActive(activity),
        )
    }

    override fun requestVpnConsent() {
        val prepareIntent = VpnService.prepare(activity)
        if (prepareIntent != null) {
            runCatching {
                @Suppress("DEPRECATION")
                activity.startActivityForResult(prepareIntent, REQ_VPN_CONSENT)
            }
        } else {
            EngineForegroundService.sync(activity)
            BlackholeVpnService.sync(activity)
        }
    }

    override fun openVpnSettings() {
        startActivitySafely(BlackholeVpnService.openVpnSettingsIntent())
    }

    override fun getInvisibleWindow(): Boolean {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(MainActivity.KEY_INVISIBLE_WINDOW, false)
    }

    override fun setInvisibleWindow(enabled: Boolean) {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(MainActivity.KEY_INVISIBLE_WINDOW, enabled).apply()
        (activity as? MainActivity)?.applyInvisibleWindow(enabled)
    }

    override fun openExternalUrl(url: String) {
        val trimmed = url.trim()
        if (!trimmed.startsWith("https://")) return
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(trimmed)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivitySafely(intent)
    }

    override fun getInvincibleWindowState(): InvincibleWindowState {
        val st = evaluateInvincibleWindow()
        return InvincibleWindowState(
            enabled = st.config.enabled,
            isOpen = st.isOpen,
            windowStartMinute = st.config.windowStartMinute.toLong(),
            timezoneId = st.config.timezoneId,
            pendingStartMinute = st.config.pendingStartMinute.toLong(),
            remainingSeconds = st.remainingSeconds,
            opensAtLabel = st.opensAtLabel,
            notifyOnOpen = st.config.notifyOnOpen,
            timezoneMismatch = st.timezoneMismatch,
        )
    }

    private fun resolveIanaZoneId(raw: String): String {
        val candidate = raw.trim()
        val available = java.time.ZoneId.getAvailableZoneIds()
        return if (candidate.isNotEmpty() && available.contains(candidate)) {
            candidate
        } else {
            java.time.ZoneId.systemDefault().id
        }
    }

    override fun enableInvincibleMode(
        startMinute: Long,
        timezoneId: String,
        phrase: String,
    ): Boolean {
        if (phrase.trim().uppercase() != InvincibleWindowStateMachine.LOCK_IN_PHRASE) {
            return false
        }
        val zone = resolveIanaZoneId(timezoneId)
        val current = dbHelper.getInvincibleWindowConfig()
        dbHelper.saveInvincibleWindowConfig(
            current.copy(
                enabled = true,
                windowStartMinute = startMinute.toInt().coerceIn(0, 1439),
                timezoneId = zone,
                pendingStartMinute = -1,
                pendingEffectiveTrustedMs = 0L,
            ),
        )
        return true
    }

    override fun scheduleInvincibleWindowTime(newStartMinute: Long): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return false
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        val next = if (!st.config.enabled) {
            st.config.copy(
                windowStartMinute = newStartMinute.toInt().coerceIn(0, 1439),
                pendingStartMinute = -1,
                pendingEffectiveTrustedMs = 0L,
            )
        } else {
            st.config.copy(
                pendingStartMinute = newStartMinute.toInt().coerceIn(0, 1439),
                pendingEffectiveTrustedMs = snap.trustedElapsedMs +
                    InvincibleWindowStateMachine.CHANGE_DELAY_MS,
            )
        }
        dbHelper.saveInvincibleWindowConfig(next)
        return true
    }

    override fun confirmInvincibleTimezone(newTimezoneId: String): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return false
        dbHelper.saveInvincibleWindowConfig(
            st.config.copy(timezoneId = resolveIanaZoneId(newTimezoneId)),
        )
        return true
    }

    override fun setInvincibleWindowNotify(notify: Boolean): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return false
        dbHelper.saveInvincibleWindowConfig(st.config.copy(notifyOnOpen = notify))
        return true
    }

    override fun getPerAppRestriction(packageName: String): PerAppRestrictionState {
        val rule = dbHelper.getPerAppRule(packageName)
        val vpnBlocked = dbHelper.getVpnRuleConfig().blockedPackages.contains(packageName)
        val appName = runCatching {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.packageManager.getApplicationInfo(
                    packageName,
                    PackageManager.ApplicationInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                activity.packageManager.getApplicationInfo(packageName, 0)
            }
            activity.packageManager.getApplicationLabel(info).toString().trim()
                .takeUnless { it.isEmpty() } ?: packageName
        }.getOrDefault(packageName)
        val todayUsageSec = if (hasUsageStatsPermission()) {
            usageTracker.collectSnapshot(true, setOf(packageName))
                .appUsages.firstOrNull { it.packageName == packageName }?.totalSeconds ?: 0L
        } else {
            0L
        }
        return PerAppRestrictionState(
            packageName = packageName,
            appName = appName,
            dailyTimerMinutes = rule.dailyTimerMinutes.toLong(),
            todayUsedSeconds = todayUsageSec,
            launchLimit = rule.launchLimit.toLong(),
            todayLaunchCount = dbHelper.getDailyLaunchCount(packageName).toLong(),
            activeStartMinute = rule.activeStartMinute.toLong(),
            activeEndMinute = rule.activeEndMinute.toLong(),
            reminderStyle = when (rule.reminderStyle) {
                ReminderStyle.TOAST -> AppReminderStyle.TOAST
                ReminderStyle.NOTIFICATION -> AppReminderStyle.NOTIFICATION
                ReminderStyle.OFF -> AppReminderStyle.OFF
            },
            internetBlocked = rule.internetBlocked || vpnBlocked,
            groupId = rule.groupId,
        )
    }

    override fun savePerAppRestriction(rule: PerAppRestrictionState): Boolean {
        val st = evaluateInvincibleWindow()
        val old = dbHelper.getPerAppRule(rule.packageName)
        val mapped = PerAppRule(
            packageName = rule.packageName,
            dailyTimerMinutes = rule.dailyTimerMinutes.toInt(),
            launchLimit = rule.launchLimit.toInt(),
            activeStartMinute = rule.activeStartMinute.toInt(),
            activeEndMinute = rule.activeEndMinute.toInt(),
            reminderStyle = when (rule.reminderStyle) {
                AppReminderStyle.TOAST -> ReminderStyle.TOAST
                AppReminderStyle.NOTIFICATION -> ReminderStyle.NOTIFICATION
                AppReminderStyle.OFF -> ReminderStyle.OFF
            },
            internetBlocked = rule.internetBlocked,
            groupId = rule.groupId,
        )
        val delta = StrictnessPolicy.classifyPerAppRule(old, mapped)
        val isPreferenceOnly = delta == StrictnessDelta.SAME && old.reminderStyle != mapped.reminderStyle
        if (!isPreferenceOnly) {
            if (st.config.enabled && !st.isOpen) return false
            if (st.config.enabled && delta == StrictnessDelta.LOOSEN) {
                Log.w(TAG, "One-way policy rejected loosening per-app rule for ${rule.packageName}")
                return false
            }
            if (st.config.enabled && delta == StrictnessDelta.TIGHTEN) {
                val snapJson = JSONObject().apply {
                    put("pkg", old.packageName)
                    put("timer", old.dailyTimerMinutes)
                    put("launch", old.launchLimit)
                    put("aStart", old.activeStartMinute)
                    put("aEnd", old.activeEndMinute)
                    put("inet", old.internetBlocked)
                    put("group", old.groupId ?: "")
                }.toString()
                dbHelper.addSessionUndo(
                    sessionKey = currentSessionKey(st),
                    label = "Updated ${rule.appName} restriction",
                    undoType = "per_app",
                    payloadJson = snapJson,
                )
            }
        }
        dbHelper.savePerAppRule(mapped)
        // Sync per-app internet block into VPN config as well.
        val oldVpn = dbHelper.getVpnRuleConfig()
        val nextBlocked = LinkedHashSet(oldVpn.blockedPackages)
        if (mapped.internetBlocked) {
            nextBlocked.add(mapped.packageName)
        } else if (!st.config.enabled) {
            nextBlocked.remove(mapped.packageName)
        }
        val nextQuick = if (mapped.internetBlocked) true else oldVpn.quickBlockEnabled
        if (nextBlocked != oldVpn.blockedPackages || nextQuick != oldVpn.quickBlockEnabled) {
            dbHelper.saveVpnRuleConfig(
                oldVpn.copy(quickBlockEnabled = nextQuick, blockedPackages = nextBlocked),
            )
            BlackholeVpnService.sync(activity)
        }
        EngineForegroundService.sync(activity)
        return true
    }

    override fun launchApp(packageName: String) {
        val intent = activity.packageManager.getLaunchIntentForPackage(packageName) ?: return
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivitySafely(intent)
    }

    override fun openAppSystemSettings(packageName: String) {
        val (rec, _) = protectionRepo.loadAndCheckpoint()
        if (packageName == activity.packageName && rec.guardsActive()) {
            Log.w(TAG, "Refused to open StudyHelper system App Info while protected")
            return
        }
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivitySafely(intent)
    }

    override fun getSessionUndos(): List<SessionUndoItem> {
        val st = evaluateInvincibleWindow()
        if (!st.config.enabled || !st.isOpen) return emptyList()
        val key = currentSessionKey(st)
        dbHelper.clearStaleSessionUndos(key)
        return dbHelper.getSessionUndos(key).map { SessionUndoItem(id = it.id, label = it.label) }
    }

    override fun undoSessionChange(undoId: Long): Boolean {
        val st = evaluateInvincibleWindow()
        if (!st.config.enabled || !st.isOpen) return false
        val key = currentSessionKey(st)
        val item = dbHelper.getSessionUndos(key).firstOrNull { it.id == undoId } ?: return false
        if (item.undoType == "per_app") {
            val o = JSONObject(item.payloadJson)
            val pkg = o.getString("pkg")
            val inet = o.getBoolean("inet")
            dbHelper.savePerAppRule(
                PerAppRule(
                    packageName = pkg,
                    dailyTimerMinutes = o.getInt("timer"),
                    launchLimit = o.getInt("launch"),
                    activeStartMinute = o.getInt("aStart"),
                    activeEndMinute = o.getInt("aEnd"),
                    reminderStyle = dbHelper.getPerAppRule(pkg).reminderStyle,
                    internetBlocked = inet,
                    groupId = o.optString("group").takeIf { it.isNotBlank() },
                ),
            )
            val oldVpn = dbHelper.getVpnRuleConfig()
            val nextBlocked = LinkedHashSet(oldVpn.blockedPackages)
            if (inet) nextBlocked.add(pkg) else nextBlocked.remove(pkg)
            if (nextBlocked != oldVpn.blockedPackages) {
                dbHelper.saveVpnRuleConfig(oldVpn.copy(blockedPackages = nextBlocked))
            }
            EngineForegroundService.sync(activity)
            BlackholeVpnService.sync(activity)
        }
        dbHelper.deleteSessionUndo(undoId)
        return true
    }

    override fun getPendingRemovals(): List<PendingRemovalItem> {
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        return dbHelper.getPendingRemovals().map { r ->
            val remMs = (r.maturedTrustedMs - snap.trustedElapsedMs).coerceAtLeast(0L)
            PendingRemovalItem(
                id = r.id,
                targetType = r.targetType,
                targetId = r.targetId,
                label = r.label,
                remainingSeconds = remMs / 1000L,
                matured = remMs == 0L,
            )
        }
    }

    override fun requestRuleRemoval(
        targetType: String,
        targetId: String,
        label: String,
        pin: String,
    ): Boolean {
        if (!StrictnessPolicy.ALLOW_DELAYED_REMOVAL) return false
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return false
        if (protectionRepo.pinManager.hasPin() && !protectionRepo.verifyPin(pin.trim())) {
            return false
        }
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        dbHelper.addPendingRemoval(
            targetType = targetType,
            targetId = targetId,
            label = label,
            maturedTrustedMs = snap.trustedElapsedMs + ProtectionStateMachine.THIRTY_DAYS_MS,
        )
        return true
    }

    override fun cancelRemovalRequest(removalId: Long) {
        dbHelper.deletePendingRemoval(removalId)
    }

    override fun executeMaturedRemovals(): Long {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return 0L
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        val matured = dbHelper.getPendingRemovals().filter { it.maturedTrustedMs <= snap.trustedElapsedMs }
        var executed = 0L
        for (req in matured) {
            when (req.targetType) {
                "group" -> {
                    val cfg = dbHelper.getVpnRuleConfig()
                    dbHelper.saveVpnRuleConfig(cfg.copy(groups = cfg.groups.filterNot { it.id == req.targetId }))
                }
                "per_app" -> {
                    dbHelper.savePerAppRule(PerAppRule(packageName = req.targetId))
                }
            }
            dbHelper.deletePendingRemoval(req.id)
            executed++
        }
        if (executed > 0L) {
            BlackholeVpnService.sync(activity)
            EngineForegroundService.sync(activity)
        }
        return executed
    }

    override fun getAppVersionInfo(): AppVersionInfo {
        val pkgInfo = runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.packageManager.getPackageInfo(
                    activity.packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                activity.packageManager.getPackageInfo(activity.packageName, 0)
            }
        }.getOrNull()
        val versionName = pkgInfo?.versionName ?: "1.0.0"
        val versionCode = if (pkgInfo == null) {
            1L
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pkgInfo.longVersionCode % 1000L // strip ABI split multiplier if present
        } else {
            @Suppress("DEPRECATION")
            pkgInfo.versionCode.toLong()
        }.coerceAtLeast(1L)

        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        val hasSeen = prefs.contains("last_seen_version_code")
        val lastSeen = if (!hasSeen) {
            // Fresh install: seed with currentVersionCode so What's New does not show on first run.
            prefs.edit().putLong("last_seen_version_code", versionCode).apply()
            versionCode
        } else {
            prefs.getLong("last_seen_version_code", versionCode)
        }
        val autoCheck = prefs.getBoolean("auto_update_check", false)
        val cached = UpdateCheckBridge.getCachedRelease(activity)?.let { r ->
            RemoteReleaseInfo(
                tagName = r.tagName,
                publishedAt = r.publishedAt,
                body = r.body,
                htmlUrl = r.htmlUrl,
                checkedAtMs = r.checkedAtMs,
            )
        }
        return AppVersionInfo(
            versionName = versionName,
            versionCode = versionCode,
            lastSeenVersionCode = lastSeen,
            onlineCheckSupported = UpdateCheckBridge.isSupported(),
            autoCheckEnabled = autoCheck,
            cachedRemoteRelease = cached,
        )
    }

    override fun markChangelogSeen(versionCode: Long) {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putLong("last_seen_version_code", versionCode).apply()
    }

    override fun setAutoUpdateCheck(enabled: Boolean) {
        val prefs = activity.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean("auto_update_check", enabled).apply()
        UpdateCheckBridge.syncPeriodicCheck(activity, enabled)
    }

    override fun checkForUpdatesNow(callback: (Result<RemoteReleaseInfo?>) -> Unit) {
        if (!UpdateCheckBridge.isSupported()) {
            callback(Result.success(null))
            return
        }
        ioExecutor.execute {
            val res = runCatching {
                UpdateCheckBridge.checkNow(activity)?.let { r ->
                    RemoteReleaseInfo(
                        tagName = r.tagName,
                        publishedAt = r.publishedAt,
                        body = r.body,
                        htmlUrl = r.htmlUrl,
                        checkedAtMs = r.checkedAtMs,
                    )
                }
            }
            mainHandler.post { callback(res) }
        }
    }

    private fun currentSessionKey(st: InvincibleWindowStatus): String {
        val day = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)
        return "${day}_${st.config.windowStartMinute}"
    }

    private fun evaluateInvincibleWindow(): InvincibleWindowStatus {
        val (_, snap) = protectionRepo.loadAndCheckpoint()
        val cfg = dbHelper.getInvincibleWindowConfig()
        val st = InvincibleWindowStateMachine.evaluate(
            config = cfg,
            nowWallMs = System.currentTimeMillis(),
            trustedElapsedMs = snap.trustedElapsedMs,
            deviceZoneId = java.time.ZoneId.systemDefault().id,
        )
        if (st.config != cfg) {
            dbHelper.saveInvincibleWindowConfig(st.config)
        }
        return st
    }

    private fun requireInvincibleWindowOpen(allowOutside: Boolean = false) {
        if (allowOutside) return
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) {
            throw FlutterError("LOCKED_UNTIL", "Opens at ${st.opensAtLabel}", st.opensAtLabel)
        }
    }

    private fun applyVpnConfigChange(
        oldConfig: VpnRuleConfig,
        newConfig: VpnRuleConfig,
    ): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) {
            Log.w(TAG, "Blocked VPN rule change outside Invincible Window")
            return false
        }
        if (st.config.enabled &&
            StrictnessPolicy.classifyVpnConfig(oldConfig, newConfig) == StrictnessDelta.LOOSEN
        ) {
            Log.w(TAG, "One-way policy rejected loosening VPN rule")
            return false
        }
        dbHelper.saveVpnRuleConfig(newConfig)
        EngineForegroundService.sync(activity)
        BlackholeVpnService.sync(activity)
        return true
    }

    private fun toPigeonProtectionState(
        rec: ProtectionRecord,
        trustedElapsedMs: Long,
    ): ProtectionState {
        val level = when (rec.status) {
            ProtectionStatus.UNPROTECTED -> ProtectionLevel.UNPROTECTED
            ProtectionStatus.PROTECTED -> ProtectionLevel.PROTECTED
            ProtectionStatus.REQUESTED -> ProtectionLevel.REQUESTED
            ProtectionStatus.UNLOCK_WINDOW -> ProtectionLevel.UNLOCK_WINDOW
        }
        val hasWriteSecure = ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.WRITE_SECURE_SETTINGS,
        ) == PackageManager.PERMISSION_GRANTED
        return ProtectionState(
            status = level,
            remainingSeconds = rec.requestRemainingMs(trustedElapsedMs) / 1000L,
            unlockWindowRemainingSeconds = rec.unlockWindowRemainingMs(trustedElapsedMs) / 1000L,
            hasWriteSecureSettings = hasWriteSecure,
            hasPin = protectionRepo.pinManager.hasPin(),
        )
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = activity.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            @Suppress("DEPRECATION")
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                activity.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                activity.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedComponent = ComponentName(
            activity,
            StudyHelperAccessibilityService::class.java,
        ).flattenToString()

        val enabledServices = Settings.Secure.getString(
            activity.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false

        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabledServices)
        while (splitter.hasNext()) {
            val component = splitter.next()
            if (component.equals(expectedComponent, ignoreCase = true)) {
                return true
            }
        }
        return false
    }

    private fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                activity,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            return granted && NotificationManagerCompat.from(activity).areNotificationsEnabled()
        }
        return NotificationManagerCompat.from(activity).areNotificationsEnabled()
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = activity.getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(activity.packageName)
    }

    private fun isDeviceAdminActive(): Boolean {
        val dpm = activity.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        val admin = ComponentName(activity, StudyHelperDeviceAdminReceiver::class.java)
        return dpm.isAdminActive(admin)
    }

    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            data = Uri.fromParts("package", activity.packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        if (!startActivitySafely(intent)) {
            startActivitySafely(
                Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    private fun openAccessibilitySettings() {
        startActivitySafely(
            Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }

    private fun openOverlaySettings() {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${activity.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (!startActivitySafely(intent)) {
            startActivitySafely(
                Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    private fun requestNotifications() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !askedNotificationOnce) {
            askedNotificationOnce = true
            ActivityCompat.requestPermissions(
                activity,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                REQ_NOTIFICATIONS,
            )
            return
        }
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        if (!startActivitySafely(intent)) {
            openOemBatterySettings()
        }
    }

    private fun requestBatteryExemption() {
        val intent = Intent(
            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
            Uri.parse("package:${activity.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (!startActivitySafely(intent)) {
            startActivitySafely(
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    private fun requestDeviceAdmin() {
        val admin = ComponentName(activity, StudyHelperDeviceAdminReceiver::class.java)
        val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
            putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, admin)
            putExtra(
                DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                "Optional: prevents accidental one-tap uninstall while a focus lock is active.",
            )
        }
        startActivitySafely(intent)
    }

    private fun startActivitySafely(intent: Intent): Boolean {
        return try {
            activity.startActivity(intent)
            true
        } catch (e: Exception) {
            Log.w(TAG, "Failed to start intent ${intent.action}: ${e.message}")
            false
        }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
        private const val REQ_NOTIFICATIONS = 1001
        const val REQ_VPN_CONSENT = 1002
        private const val EDIT_WINDOW_MS = 10 * 60_000L
    }
}
