package dev.studyhelper.studyhelper.protection

import android.content.Context
import org.json.JSONObject

data class GuardMatchersConfig(
    val appNames: List<String>,
    val settingsPackages: Set<String>,
    val installerPackages: Set<String>,
    val classMatchers: List<String>,
    val actionKeywords: List<String>,
    val devOptionsKeywords: List<String> = emptyList(),
) {
    companion object {
        fun fromJson(jsonText: String): GuardMatchersConfig {
            val obj = JSONObject(jsonText)
            val appNames = obj.getJSONArray("appNames").toStringList()
            val settingsPkgs = obj.getJSONArray("settingsPackages").toStringList().toSet()
            val installerPkgs = obj.getJSONArray("installerPackages").toStringList().toSet()
            val classMatchers = obj.getJSONArray("classMatchers").toStringList()

            val keywordsObj = obj.getJSONObject("actionKeywords")
            val keywords = ArrayList<String>()
            val keys = keywordsObj.keys()
            while (keys.hasNext()) {
                val lang = keys.next()
                keywords.addAll(keywordsObj.getJSONArray(lang).toStringList())
            }
            val devOptionsKeywords = if (obj.has("devOptionsKeywords")) {
                obj.getJSONArray("devOptionsKeywords").toStringList()
            } else {
                emptyList()
            }
            return GuardMatchersConfig(
                appNames = appNames,
                settingsPackages = settingsPkgs,
                installerPackages = installerPkgs,
                classMatchers = classMatchers,
                actionKeywords = keywords,
                devOptionsKeywords = devOptionsKeywords,
            )
        }

        private fun org.json.JSONArray.toStringList(): List<String> {
            return List(length()) { idx -> getString(idx) }
        }
    }
}

/**
 * Pure event matcher for the Settings Guard.
 *
 * Privacy invariant: evaluates only a local Boolean (`shouldBlock`) from the
 * event's packageName, className, and top-level event text—never logs or stores
 * any screen text.
 */
class SettingsGuard(private val config: GuardMatchersConfig) {

    fun shouldBlock(
        packageName: String?,
        className: String?,
        eventTexts: List<String>,
    ): Boolean {
        if (packageName.isNullOrBlank()) return false
        val isSettings = config.settingsPackages.contains(packageName)
        val isInstaller = config.installerPackages.contains(packageName)
        if (!isSettings && !isInstaller) return false

        val cls = className ?: ""
        val classMatched = config.classMatchers.any { cls.contains(it, ignoreCase = true) }

        // Only block pages that are specifically about OUR app/service.
        val combined = eventTexts.joinToString(" ")
        val mentionsOurApp = config.appNames.any {
            combined.contains(it, ignoreCase = true)
        }

        if (!mentionsOurApp) return false
        if (isInstaller) return true
        return classMatched || config.actionKeywords.any {
            combined.contains(it, ignoreCase = true)
        }
    }

    /**
     * Guards Android's VPN disconnect/forget dialog & VPN settings while our
     * Blackhole VPN is running and Protection is active, even when the system
     * dialog omits the app name from top-level accessibility event text.
     */
    fun shouldBlockVpnSettings(
        packageName: String?,
        className: String?,
        eventTexts: List<String>,
    ): Boolean {
        if (packageName.isNullOrBlank()) return false
        if (!config.settingsPackages.contains(packageName)) return false
        val cls = className ?: ""
        val combined = eventTexts.joinToString(" ")
        val isVpnClass = cls.contains("VpnDialog", ignoreCase = true) ||
            cls.contains("AppVpnSettings", ignoreCase = true) ||
            cls.contains("VpnSettings", ignoreCase = true)
        val hasVpnAction = combined.contains("Disconnect VPN", ignoreCase = true) ||
            combined.contains("Forget VPN", ignoreCase = true) ||
            combined.contains("Always-on VPN", ignoreCase = true) ||
            combined.contains("Block connections without VPN", ignoreCase = true)
        return isVpnClass || hasVpnAction
    }

    /**
     * Guards Developer options, USB/Wireless debugging, and `StudyHelper Link` App Info
     * when Enhanced Protection is active (and `BuildConfig.DEV_MODE` is false).
     */
    fun shouldBlockDevOptions(
        packageName: String?,
        className: String?,
        eventTexts: List<String>,
    ): Boolean {
        if (packageName.isNullOrBlank()) return false
        if (!config.settingsPackages.contains(packageName) &&
            !config.installerPackages.contains(packageName)
        ) {
            return false
        }
        val cls = className ?: ""
        if (cls.contains("DevelopmentSettings", ignoreCase = true) ||
            cls.contains("WirelessDebugging", ignoreCase = true)
        ) {
            return true
        }
        val combined = eventTexts.joinToString(" ")
        return config.devOptionsKeywords.any { combined.contains(it, ignoreCase = true) }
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
          "appNames": ["StudyHelper", "StudyHelper App Guard", "StudyHelper Uninstall Guard"],
          "settingsPackages": ["com.android.settings", "com.miui.securitycenter", "com.samsung.android.lool"],
          "installerPackages": ["com.android.packageinstaller", "com.google.android.packageinstaller"],
          "classMatchers": ["InstalledAppDetails", "AppInfoDashboardActivity", "AccessibilitySettings", "DeviceAdminAdd", "SubSettings"],
          "actionKeywords": {"en": ["Accessibility", "App info", "Force stop", "Uninstall", "Deactivate"]}
        }
        """
    }
}
