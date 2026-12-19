package dev.studyhelper.studyhelper.protection

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

data class GuardMatchersConfig(
    val settingsPackages: Set<String>,
    val installerPackages: Set<String>,
    val sensitiveClassMatchers: List<String>,
    val installerClassMatchers: List<String>,
    val vpnClassMatchers: List<String>,
    val devOptionsClassMatchers: List<String>,
) {
    companion object {
        fun fromJson(jsonText: String): GuardMatchersConfig {
            val obj = JSONObject(jsonText)
            return GuardMatchersConfig(
                settingsPackages = obj.optJSONArray("settingsPackages").toStringList().toSet(),
                installerPackages = obj.optJSONArray("installerPackages").toStringList().toSet(),
                sensitiveClassMatchers = obj.optJSONArray("sensitiveClassMatchers").toStringList(),
                installerClassMatchers = obj.optJSONArray("installerClassMatchers").toStringList(),
                vpnClassMatchers = obj.optJSONArray("vpnClassMatchers").toStringList(),
                devOptionsClassMatchers = obj.optJSONArray("devOptionsClassMatchers").toStringList(),
            )
        }

        private fun JSONArray?.toStringList(): List<String> {
            if (this == null) return emptyList()
            return List(length()) { idx -> getString(idx) }
        }
    }
}

/**
 * Pure `(packageName, className)` event matcher for the Settings Guard.
 *
 * Privacy invariant: evaluates strictly from foreground packageName and className.
 * Never reads, inspects, logs, or stores screen text, node trees, or keystrokes.
 */
class SettingsGuard(private val config: GuardMatchersConfig) {

    fun shouldBlock(packageName: String?, className: String?): Boolean {
        if (packageName.isNullOrBlank() || className.isNullOrBlank()) return false
        if (config.settingsPackages.contains(packageName)) {
            return config.sensitiveClassMatchers.any { className.contains(it, ignoreCase = true) }
        }
        if (config.installerPackages.contains(packageName)) {
            return config.installerClassMatchers.any { className.contains(it, ignoreCase = true) }
        }
        return false
    }

    fun shouldBlockVpnSettings(packageName: String?, className: String?): Boolean {
        if (packageName.isNullOrBlank() || className.isNullOrBlank()) return false
        if (!config.settingsPackages.contains(packageName)) return false
        return config.vpnClassMatchers.any { className.contains(it, ignoreCase = true) }
    }

    fun shouldBlockDevOptions(packageName: String?, className: String?): Boolean {
        if (packageName.isNullOrBlank() || className.isNullOrBlank()) return false
        if (!config.settingsPackages.contains(packageName) &&
            !config.installerPackages.contains(packageName)
        ) {
            return false
        }
        return config.devOptionsClassMatchers.any { className.contains(it, ignoreCase = true) }
    }

    companion object {
        fun loadFromAssets(context: Context): SettingsGuard {
            val json = try {
                context.assets.open("flutter_assets/assets/guard_matchers.json")
                    .bufferedReader()
                    .use { it.readText() }
            } catch (_: Exception) {
                DEFAULT_JSON
            }
            return SettingsGuard(GuardMatchersConfig.fromJson(json))
        }

        private const val DEFAULT_JSON = """
        {
          "version": 2,
          "settingsPackages": [
            "com.android.settings",
            "com.miui.securitycenter",
            "com.samsung.android.lool",
            "com.coloros.safecenter",
            "com.oplus.safecenter",
            "com.vivo.permissionmanager",
            "com.iqoo.secure",
            "com.oneplus.security"
          ],
          "installerPackages": [
            "com.android.packageinstaller",
            "com.google.android.packageinstaller",
            "com.samsung.android.packageinstaller",
            "com.miui.packageinstaller"
          ],
          "sensitiveClassMatchers": [
            "InstalledAppDetails",
            "AppInfoDashboardActivity",
            "ApplicationsDetailsActivity",
            "AccessibilitySettings",
            "ToggleAccessibilityServicePreferenceFragment",
            "DeviceAdminAdd",
            "DeviceAdminSettings",
            "UninstallAlertActivity",
            "UninstallerActivity",
            "AppManagementActivity"
          ],
          "installerClassMatchers": [
            "UninstallAlertActivity",
            "UninstallerActivity"
          ],
          "vpnClassMatchers": [
            "VpnSettings",
            "AppVpnSettings",
            "VpnDialog",
            "AppDialogFragment"
          ],
          "devOptionsClassMatchers": [
            "DevelopmentSettings",
            "WirelessDebugging"
          ]
        }
        """
    }
}
