package dev.studyhelper.studyhelper.service

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class AccessibilityPrivacyTest {

    private fun resolveProjectFile(relativePath: String): File {
        val candidates = listOf(
            File(relativePath),
            File("../../$relativePath"),
            File("../$relativePath"),
            File("app/$relativePath"),
        )
        return candidates.firstOrNull { it.exists() }
            ?: error("Could not locate $relativePath from ${File(".").absolutePath}")
    }

    @Test
    fun `accessibility service config forbids window content retrieval and text events`() {
        val xml = resolveProjectFile("src/main/res/xml/accessibility_service_config.xml").readText()
        assertTrue(xml.contains("""android:canRetrieveWindowContent="false""""))
        assertTrue(xml.contains("""android:accessibilityEventTypes="typeWindowStateChanged|typeWindowsChanged""""))
        assertFalse(xml.contains("""canRetrieveWindowContent="true""""))
        assertFalse(xml.contains("typeViewTextChanged"))
        assertFalse(xml.contains("typeWindowContentChanged"))
        assertFalse(xml.contains("typeViewScrolled"))
    }

    @Test
    fun `accessibility service and settings guard contain zero screen-text APIs`() {
        val serviceSource = resolveProjectFile(
            "src/main/kotlin/dev/studyhelper/studyhelper/service/StudyHelperAccessibilityService.kt",
        ).readText()
        val guardSource = resolveProjectFile(
            "src/main/kotlin/dev/studyhelper/studyhelper/protection/SettingsGuard.kt",
        ).readText()

        val forbiddenTokens = listOf(
            "event.text",
            "contentDescription",
            "rootInActiveWindow",
            "findAccessibilityNodeInfosByViewId",
            "TYPE_VIEW_TEXT_CHANGED",
            "TYPE_WINDOW_CONTENT_CHANGED",
            "TYPE_VIEW_SCROLLED",
            "NsfwBlocker",
            "ReelScrollDetector",
            "ReelsDynamicIsland",
        )
        for (token in forbiddenTokens) {
            assertFalse("Service must not reference $token", serviceSource.contains(token))
            assertFalse("SettingsGuard must not reference $token", guardSource.contains(token))
        }
    }

    @Test
    fun `manifest contains no INTERNET or KILL_BACKGROUND_PROCESSES permission`() {
        val manifest = resolveProjectFile("src/main/AndroidManifest.xml").readText()
        assertFalse(manifest.contains("android.permission.INTERNET"))
        assertFalse(manifest.contains("android.permission.KILL_BACKGROUND_PROCESSES"))
    }
}
