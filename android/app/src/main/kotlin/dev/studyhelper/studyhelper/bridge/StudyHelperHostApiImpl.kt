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
import dev.studyhelper.studyhelper.protection.ProtectionRecord
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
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
        requireInvincibleWindowOpen()
        dbHelper.setAppMonitored(packageName, monitored)
        BlackholeVpnService.sync(activity)
    }

    override fun setMonitoredPackages(packages: List<String>) {
        requireInvincibleWindowOpen()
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
        requireInvincibleWindowOpen()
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
    }

    override fun getNsfwBlockEnabled(): Boolean = dbHelper.isNsfwBlockEnabled()

    override fun setNsfwBlockEnabled(enabled: Boolean) {
        requireInvincibleWindowOpen()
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
        requireInvincibleWindowOpen()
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
        return applyVpnConfigChange(old, old.copy(blockedPackages = nextSet))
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

    override fun enableInvincibleMode(
        startMinute: Long,
        timezoneId: String,
        phrase: String,
    ): Boolean {
        if (phrase.trim().uppercase() != InvincibleWindowStateMachine.LOCK_IN_PHRASE) {
            return false
        }
        val zone = timezoneId.trim().ifEmpty { java.time.ZoneId.systemDefault().id }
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
            st.config.copy(timezoneId = newTimezoneId.trim().ifEmpty { java.time.ZoneId.systemDefault().id }),
        )
        return true
    }

    override fun setInvincibleWindowNotify(notify: Boolean): Boolean {
        val st = evaluateInvincibleWindow()
        if (st.config.enabled && !st.isOpen) return false
        dbHelper.saveInvincibleWindowConfig(st.config.copy(notifyOnOpen = notify))
        return true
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
        val now = SystemClock.elapsedRealtime()
        val (rec, _) = protectionRepo.loadAndCheckpoint()
        if (!VpnChangePolicy.canApply(oldConfig, newConfig, now, rec.status)) {
            Log.w(TAG, "Blocked VPN loosening change outside Invincible Window")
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
