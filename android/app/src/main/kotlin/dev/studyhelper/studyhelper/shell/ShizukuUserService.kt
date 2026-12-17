package dev.studyhelper.studyhelper.shell

import android.os.Process
import java.io.BufferedReader
import java.io.InputStreamReader
import kotlin.system.exitProcess

/**
 * Shizuku UserService implementation reusing the same whitelisted
 * [IStudyHelperShellService] contract when the user runs external Shizuku.
 */
class ShizukuUserService : IStudyHelperShellService.Stub() {
    override fun getUid(): Int = Process.myUid()

    override fun ping(token: String?): Boolean = true

    override fun grantWriteSecureSettings(packageName: String?): Boolean {
        if (!ShellWhitelistValidator.isTargetPackage(packageName)) return false
        return runFixed("pm", "grant", ShellWhitelistValidator.TARGET_PACKAGE, "android.permission.WRITE_SECURE_SETTINGS").first == 0
    }

    override fun setAccessibilityEnabled(componentFlatName: String?, enabled: Boolean): Boolean {
        if (!ShellWhitelistValidator.isValidAccessibilityComponent(componentFlatName)) return false
        val current = runFixed("settings", "get", "secure", "enabled_accessibility_services")
            .second
            .let { if (it == "null") "" else it }
        val parts = current.split(':').map { it.trim() }.filter { it.isNotEmpty() }.toMutableSet()
        if (enabled) parts.add(componentFlatName!!) else parts.remove(componentFlatName!!)
        val c1 = runFixed("settings", "put", "secure", "enabled_accessibility_services", parts.joinToString(":")).first
        val c2 = if (enabled) runFixed("settings", "put", "secure", "accessibility_enabled", "1").first else 0
        return c1 == 0 && c2 == 0
    }

    override fun getGlobalInt(key: String?, defaultValue: Int): Int {
        if (!ShellWhitelistValidator.isAllowedGlobalKey(key)) return defaultValue
        val (c, out) = runFixed("settings", "get", "global", key!!)
        return if (c == 0) out.toIntOrNull() ?: defaultValue else defaultValue
    }

    override fun setAdbLockdownState(adbEnabled: Int, adbWifiEnabled: Int, devSettingsEnabled: Int): Boolean {
        val c1 = runFixed("settings", "put", "global", "adb_enabled", if (adbEnabled == 0) "0" else "1").first
        val c2 = runFixed("settings", "put", "global", "adb_wifi_enabled", if (adbWifiEnabled == 0) "0" else "1").first
        val c3 = runFixed("settings", "put", "global", "development_settings_enabled", if (devSettingsEnabled == 0) "0" else "1").first
        return c1 == 0 && c2 == 0 && c3 == 0
    }

    override fun setAppOpMode(packageName: String?, opName: String?, mode: Int): Boolean {
        if (!ShellWhitelistValidator.isAllowedAppOp(packageName, opName)) return false
        val modeStr = when (mode) {
            0 -> "allow"
            1 -> "ignore"
            else -> "default"
        }
        return runFixed("cmd", "appops", "set", ShellWhitelistValidator.TARGET_PACKAGE, opName!!, modeStr).first == 0
    }

    override fun forceStopPackage(packageName: String?): Boolean {
        if (!ShellWhitelistValidator.isAllowedForceStopPackage(packageName)) return false
        return runFixed("am", "force-stop", packageName!!).first == 0
    }

    override fun shutdownServer() {
        exitProcess(0)
    }

    private fun runFixed(vararg cmd: String): Pair<Int, String> {
        val proc = ProcessBuilder(*cmd).redirectErrorStream(true).start()
        val out = BufferedReader(InputStreamReader(proc.inputStream)).use { it.readText() }
        return proc.waitFor() to out.trim()
    }
}
