package dev.studyhelper.studyhelper.shell

import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import dev.studyhelper.studyhelper.BuildConfig
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
import java.security.SecureRandom
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class PrivilegedBackendManager(
    private val context: Context,
    private val dbHelper: EngineDatabaseHelper,
) {
    fun activeBackend(): PrivilegedBackend {
        if (BuiltInBackend.isAvailable()) return BuiltInBackend
        ExternalShizukuBackend.ensureBound(context)
        if (ExternalShizukuBackend.isAvailable()) return ExternalShizukuBackend
        return NoBackend
    }

    fun activeKind(): BackendKind {
        return EnhancedLockdownPolicy.selectBackend(
            builtInAvailable = BuiltInBackend.isAvailable(),
            externalShizukuAvailable = ExternalShizukuBackend.isAvailable(),
        )
    }

    fun getOrCreateSessionToken(): String {
        val cfg = getConfig()
        if (cfg.sessionToken.isNotEmpty()) return cfg.sessionToken
        val bytes = ByteArray(24)
        SecureRandom().nextBytes(bytes)
        val token = bytes.joinToString("") { "%02x".format(it) }
        val values = ContentValues().apply { put("session_token", token) }
        dbHelper.writableDatabase.update("enhanced_config", values, "id = 1", null)
        return token
    }

    fun getConfig(): EnhancedConfigSnapshot {
        dbHelper.readableDatabase.rawQuery(
            """
            SELECT session_token, self_heal_a11y, adb_lockdown, dev_options_guard,
                   appops_keeper, prev_adb_enabled, prev_adb_wifi_enabled,
                   prev_dev_settings_enabled, restore_saved
            FROM enhanced_config WHERE id = 1
            """.trimIndent(),
            null,
        ).use { c ->
            if (c.moveToFirst()) {
                return EnhancedConfigSnapshot(
                    sessionToken = c.getString(0) ?: "",
                    selfHealA11y = c.getInt(1) == 1,
                    adbLockdown = c.getInt(2) == 1,
                    devOptionsGuard = c.getInt(3) == 1,
                    appOpsKeeper = c.getInt(4) == 1,
                    prevAdbEnabled = c.getInt(5),
                    prevAdbWifiEnabled = c.getInt(6),
                    prevDevSettingsEnabled = c.getInt(7),
                    restoreSaved = c.getInt(8) == 1,
                )
            }
        }
        return EnhancedConfigSnapshot()
    }

    fun setFeature(feature: String, enabled: Boolean) {
        val col = when (feature) {
            "self_heal_a11y" -> "self_heal_a11y"
            "adb_lockdown" -> "adb_lockdown"
            "dev_options_guard" -> "dev_options_guard"
            "appops_keeper" -> "appops_keeper"
            else -> return
        }
        val values = ContentValues().apply { put(col, if (enabled) 1 else 0) }
        dbHelper.writableDatabase.update("enhanced_config", values, "id = 1", null)
    }

    fun getAdbStartCommand(): String {
        val token = getOrCreateSessionToken()
        val apkPath = context.applicationInfo.sourceDir
        return "adb shell \"CLASSPATH=$apkPath app_process /system/bin " +
            "--nice-name=studyhelper_shell dev.studyhelper.studyhelper.shell.ShellServerMain " +
            "--package=${context.packageName} --token=$token &\""
    }

    fun tryStartViaRoot(): Boolean {
        val token = getOrCreateSessionToken()
        val apkPath = context.applicationInfo.sourceDir
        val cmd = "CLASSPATH=$apkPath nohup app_process /system/bin " +
            "--nice-name=studyhelper_shell dev.studyhelper.studyhelper.shell.ShellServerMain " +
            "--package=${context.packageName} --token=$token >/dev/null 2>&1 &"
        return runCatching {
            val proc = ProcessBuilder("su", "-c", cmd).start()
            val ok = proc.waitFor() == 0
            if (ok) {
                logPrivilegedCall("startRoot", "Started shell-server via su", BackendKind.BUILT_IN)
            }
            ok
        }.getOrDefault(false)
    }

    fun isCompanionInstalled(): Boolean {
        return try {
            context.packageManager.getPackageInfo("dev.studyhelper.link", 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    fun enforcePolicy(status: ProtectionStatus) {
        val backend = activeBackend()
        if (!backend.isAvailable()) return
        val cfg = getConfig()

        if (status == ProtectionStatus.PROTECTED || status == ProtectionStatus.REQUESTED) {
            if (cfg.selfHealA11y) {
                backend.grantWriteSecureSettings()
                val flat = ComponentName(context, StudyHelperAccessibilityService::class.java).flattenToString()
                if (backend.setAccessibilityEnabled(flat, true)) {
                    logPrivilegedCall("selfHealA11y", "Verified Accessibility + WRITE_SECURE_SETTINGS", backend.kind)
                }
            }
            if (cfg.appOpsKeeper) {
                backend.setAppOpMode("GET_USAGE_STATS", 0)
                backend.setAppOpMode("SYSTEM_ALERT_WINDOW", 0)
                logPrivilegedCall("appOpsKeeper", "Verified GET_USAGE_STATS & SYSTEM_ALERT_WINDOW", backend.kind)
            }
        }

        val directive = EnhancedLockdownPolicy.computeLockdownDirective(
            protectionStatus = status,
            adbLockdownEnabled = cfg.adbLockdown,
            restoreSaved = cfg.restoreSaved,
            isDevMode = BuildConfig.DEV_MODE,
        )

        when (directive) {
            LockdownDirective.APPLY_LOCKDOWN -> {
                if (!cfg.restoreSaved) {
                    val prevAdb = backend.getGlobalInt("adb_enabled", 0)
                    val prevWifi = backend.getGlobalInt("adb_wifi_enabled", 0)
                    val prevDev = backend.getGlobalInt("development_settings_enabled", 0)
                    val values = ContentValues().apply {
                        put("prev_adb_enabled", prevAdb)
                        put("prev_adb_wifi_enabled", prevWifi)
                        put("prev_dev_settings_enabled", prevDev)
                        put("restore_saved", 1)
                    }
                    dbHelper.writableDatabase.update("enhanced_config", values, "id = 1", null)
                }
                if (backend.setAdbLockdownState(0, 0, 0)) {
                    logPrivilegedCall("adbLockdown", "Enforced adb/wifi/dev_settings=0", backend.kind)
                }
            }

            LockdownDirective.RESTORE_PREVIOUS -> {
                if (backend.setAdbLockdownState(
                        cfg.prevAdbEnabled,
                        cfg.prevAdbWifiEnabled,
                        cfg.prevDevSettingsEnabled,
                    )
                ) {
                    val values = ContentValues().apply { put("restore_saved", 0) }
                    dbHelper.writableDatabase.update("enhanced_config", values, "id = 1", null)
                    logPrivilegedCall(
                        "restoreSettings",
                        "Restored adb=${cfg.prevAdbEnabled}, wifi=${cfg.prevAdbWifiEnabled}, dev=${cfg.prevDevSettingsEnabled}",
                        backend.kind,
                    )
                }
            }

            LockdownDirective.NO_OP -> Unit
        }

        if (status == ProtectionStatus.UNPROTECTED && backend.kind == BackendKind.BUILT_IN) {
            logPrivilegedCall("shutdownServer", "Protection UNPROTECTED; stopping built-in shell-server", BackendKind.BUILT_IN)
            backend.shutdownServer()
        }
    }

    fun logPrivilegedCall(action: String, detail: String, kind: BackendKind) {
        val values = ContentValues().apply {
            put("action", action)
            put("detail", detail)
            put("backend", kind.name)
            put("created_at_ms", System.currentTimeMillis())
        }
        dbHelper.writableDatabase.insert("privileged_logs", null, values)
    }

    fun getPrivilegedLogs(limit: Int = 50): List<String> {
        val result = mutableListOf<String>()
        val fmt = SimpleDateFormat("MMM d, h:mm a", Locale.US)
        dbHelper.readableDatabase.rawQuery(
            "SELECT action, detail, backend, created_at_ms FROM privileged_logs ORDER BY id DESC LIMIT ?",
            arrayOf(limit.toString()),
        ).use { c ->
            while (c.moveToNext()) {
                val ts = fmt.format(Date(c.getLong(3)))
                result.add("[$ts · ${c.getString(2)}] ${c.getString(0)}: ${c.getString(1)}")
            }
        }
        return result
    }
}
