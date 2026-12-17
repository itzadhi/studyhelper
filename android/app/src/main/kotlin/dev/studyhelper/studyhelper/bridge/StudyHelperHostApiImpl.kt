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
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.text.TextUtils
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.BuildConfig
import dev.studyhelper.studyhelper.MainActivity
import dev.studyhelper.studyhelper.admin.StudyHelperDeviceAdminReceiver
import dev.studyhelper.studyhelper.apps.InstalledAppsRepository
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.ProtectionRecord
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
import dev.studyhelper.studyhelper.shell.BackendKind
import dev.studyhelper.studyhelper.shell.ExternalShizukuBackend
import dev.studyhelper.studyhelper.shell.PrivilegedBackendManager
import dev.studyhelper.studyhelper.usage.UsageTracker
import rikka.shizuku.Shizuku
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
        dbHelper.setAppMonitored(packageName, monitored)
    }

    override fun setMonitoredPackages(packages: List<String>) {
        dbHelper.setMonitoredPackages(packages)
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
        dbHelper.startFocusSession(durationMinutes.toInt(), locked)
        EngineForegroundService.sync(activity)
    }

    override fun stopFocusSession() {
        val current = dbHelper.getFocusState()
        if (current.locked && current.isActive()) {
            Log.w(TAG, "Refused to stop locked Focus Session early")
            return
        }
        dbHelper.stopFocusSession()
        EngineForegroundService.sync(activity)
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
        dbHelper.setOvernightConfig(
            enabled = enabled,
            startHour = startHour.toInt(),
            startMinute = startMinute.toInt(),
            endHour = endHour.toInt(),
            endMinute = endMinute.toInt(),
        )
        EngineForegroundService.sync(activity)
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
        val ok = protectionRepo.requestDisable(pin.trim(), phrase)
        if (ok) EngineForegroundService.sync(activity)
        return ok
    }

    override fun requestPinReset(phrase: String): Boolean {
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

    private val backendManager by lazy { PrivilegedBackendManager(activity, dbHelper) }

    override fun getBackendState(): EnhancedBackendState {
        val cfg = backendManager.getConfig()
        val backend = backendManager.activeBackend()
        val kind = when (backendManager.activeKind()) {
            BackendKind.BUILT_IN -> PrivilegedBackendKind.BUILT_IN
            BackendKind.EXTERNAL_SHIZUKU -> PrivilegedBackendKind.EXTERNAL_SHIZUKU
            BackendKind.NONE -> PrivilegedBackendKind.NONE
        }
        return EnhancedBackendState(
            kind = kind,
            isRunning = backend.isAvailable(),
            uid = if (backend.isAvailable()) backend.getUid().toLong() else -1L,
            isDevMode = BuildConfig.DEV_MODE,
            companionInstalled = backendManager.isCompanionInstalled(),
            selfHealA11y = cfg.selfHealA11y,
            adbLockdown = cfg.adbLockdown,
            devOptionsGuard = cfg.devOptionsGuard,
            appOpsKeeper = cfg.appOpsKeeper,
            adbStartCommand = backendManager.getAdbStartCommand(),
            sessionToken = backendManager.getOrCreateSessionToken(),
            restoreSettingsSummary = getRestoreSettings(),
        )
    }

    override fun startGuidedSetup(): Boolean {
        if (backendManager.isCompanionInstalled()) {
            val intent = Intent("dev.studyhelper.link.ACTION_SETUP").apply {
                setPackage("dev.studyhelper.link")
                putExtra("apk_path", activity.applicationInfo.sourceDir)
                putExtra("token", backendManager.getOrCreateSessionToken())
            }
            return runCatching {
                activity.startActivity(intent)
                true
            }.getOrDefault(false)
        }
        if (runCatching { Shizuku.pingBinder() }.getOrDefault(false)) {
            if (!ExternalShizukuBackend.hasPermission()) {
                runCatching { Shizuku.requestPermission(0) }
            } else {
                ExternalShizukuBackend.ensureBound(activity)
            }
            return true
        }
        return false
    }

    override fun setEnhancedFeature(feature: String, enabled: Boolean) {
        backendManager.setFeature(feature, enabled)
        EngineForegroundService.sync(activity)
    }

    override fun getPrivilegedLog(): List<String> = backendManager.getPrivilegedLogs()

    override fun getRestoreSettings(): String {
        val cfg = backendManager.getConfig()
        if (!cfg.restoreSaved) {
            return "No lockdown overrides active; your device settings are untouched."
        }
        return "Saved pre-lockdown values: adb_enabled=${cfg.prevAdbEnabled}, " +
            "adb_wifi_enabled=${cfg.prevAdbWifiEnabled}, dev_settings=${cfg.prevDevSettingsEnabled}"
    }

    override fun reactivateProtection(): Boolean {
        val ok = backendManager.tryStartViaRoot()
        ExternalShizukuBackend.ensureBound(activity)
        EngineForegroundService.sync(activity)
        return ok || backendManager.activeBackend().isAvailable()
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = activity.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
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
    }
}
