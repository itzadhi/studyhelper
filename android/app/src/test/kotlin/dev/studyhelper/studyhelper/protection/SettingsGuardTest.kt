package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class SettingsGuardTest {

    private fun loadGuard(): SettingsGuard {
        val candidates = listOf(
            File("../../assets/guard_matchers.json"),
            File("assets/guard_matchers.json"),
            File("../assets/guard_matchers.json"),
        )
        val file = candidates.firstOrNull { it.exists() }
            ?: error("Could not locate assets/guard_matchers.json")
        return SettingsGuard(GuardMatchersConfig.fromJson(file.readText()))
    }

    @Test
    fun `blocks AOSP App Info, Accessibility, and Device Admin pages by className`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.applications.InstalledAppDetails",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.applications.appinfo.AppInfoDashboardActivity",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.accessibility.AccessibilitySettings",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.accessibility.ToggleAccessibilityServicePreferenceFragment",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.applications.specialaccess.deviceadmin.DeviceAdminAdd",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.DeviceAdminSettings",
            ),
        )
    }

    @Test
    fun `blocks OEM security and uninstall dialogs but allows normal APK installs`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlock(
                "com.miui.securitycenter",
                "com.miui.appmanager.ApplicationsDetailsActivity",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.oplus.safecenter",
                "com.oplus.appmanager.AppManagementActivity",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.google.android.packageinstaller",
                "com.android.packageinstaller.UninstallAlertActivity",
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.packageinstaller",
                "com.android.packageinstaller.UninstallerActivity",
            ),
        )
        // Normal third-party APK installer is never blocked.
        assertFalse(
            guard.shouldBlock(
                "com.google.android.packageinstaller",
                "com.android.packageinstaller.PackageInstallerActivity",
            ),
        )
    }

    @Test
    fun `never blocks WifiSettings, DisplaySettings, generic SubSettings, or non-settings packages`() {
        val guard = loadGuard()
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.wifi.WifiSettings",
            ),
        )
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.DisplaySettings",
            ),
        )
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.SubSettings",
            ),
        )
        assertFalse(
            guard.shouldBlock(
                "com.whatsapp",
                "com.android.settings.applications.InstalledAppDetails",
            ),
        )
        assertFalse(guard.shouldBlock(null, "InstalledAppDetails"))
        assertFalse(guard.shouldBlock("com.android.settings", null))
    }

    @Test
    fun `blocks VPN settings and developer options purely by className`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlockVpnSettings(
                "com.android.settings",
                "com.android.settings.vpn2.VpnSettings",
            ),
        )
        assertTrue(
            guard.shouldBlockVpnSettings(
                "com.android.settings",
                "com.android.settings.vpn2.AppVpnSettings",
            ),
        )
        assertTrue(
            guard.shouldBlockVpnSettings(
                "com.android.settings",
                "com.android.settings.vpn2.AppDialogFragment",
            ),
        )
        assertFalse(
            guard.shouldBlockVpnSettings(
                "com.android.settings",
                "com.android.settings.wifi.WifiSettings",
            ),
        )
        assertTrue(
            guard.shouldBlockDevOptions(
                "com.android.settings",
                "com.android.settings.development.DevelopmentSettings",
            ),
        )
        assertTrue(
            guard.shouldBlockDevOptions(
                "com.android.settings",
                "com.android.settings.development.WirelessDebugging",
            ),
        )
        assertFalse(
            guard.shouldBlockDevOptions(
                "com.android.settings",
                "com.android.settings.SubSettings",
            ),
        )
    }
}
