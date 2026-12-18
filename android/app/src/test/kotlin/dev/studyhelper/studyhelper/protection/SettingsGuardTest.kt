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
    fun `blocks AOSP App Info and Accessibility pages for StudyHelper`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.applications.InstalledAppDetails",
                listOf("StudyHelper", "Force stop", "Uninstall"),
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.SubSettings",
                listOf("StudyHelper App Guard", "Use StudyHelper"),
            ),
        )
    }

    @Test
    fun `blocks Xiaomi MIUI and Tamil uninstall dialogs targeting StudyHelper`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlock(
                "com.miui.securitycenter",
                "com.miui.appmanager.ApplicationsDetailsActivity",
                listOf("StudyHelper", "Uninstall"),
            ),
        )
        assertTrue(
            guard.shouldBlock(
                "com.google.android.packageinstaller",
                "com.android.packageinstaller.UninstallAlertActivity",
                listOf("ஸ்டடிஹெல்பர்", "நிறுவல் நீக்கு"),
            ),
        )
    }

    @Test
    fun `never blocks general Settings or other apps`() {
        val guard = loadGuard()
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.wifi.WifiSettings",
                listOf("Wi-Fi", "Network & internet"),
            ),
        )
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.applications.InstalledAppDetails",
                listOf("YouTube", "Force stop"),
            ),
        )
    }

    @Test
    fun `blocks StudyHelper VPN dialog but leaves other VPN apps usable`() {
        val guard = loadGuard()
        assertTrue(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.vpn2.AppDialogFragment",
                listOf("StudyHelper", "Disconnect", "Always-on VPN", "Forget VPN"),
            ),
        )
        assertFalse(
            guard.shouldBlock(
                "com.android.settings",
                "com.android.settings.vpn2.AppDialogFragment",
                listOf("Proton VPN", "Disconnect", "Always-on VPN", "Forget VPN"),
            ),
        )
    }
}
