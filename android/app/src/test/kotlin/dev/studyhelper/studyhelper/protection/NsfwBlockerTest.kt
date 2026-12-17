package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class NsfwBlockerTest {

    private fun loadBlocker(): NsfwBlocker {
        val candidates = listOf(
            File("../../assets/nsfw_domains.json"),
            File("assets/nsfw_domains.json"),
            File("../assets/nsfw_domains.json"),
        )
        val file = candidates.firstOrNull { it.exists() }
            ?: error("Could not locate assets/nsfw_domains.json")
        return NsfwBlocker.fromJson(file.readText())
    }

    @Test
    fun `blocks known NSFW domains and keywords in browsers`() {
        val blocker = loadBlocker()
        assertTrue(blocker.shouldBlock("com.android.chrome", listOf("https://www.pornhub.com")))
        assertTrue(blocker.shouldBlock("com.sec.android.app.sbrowser", listOf("xvideos.com - free")))
        assertTrue(blocker.shouldBlock("org.mozilla.firefox", listOf("Search: nsfw art")))
    }

    @Test
    fun `never blocks normal study websites or non-browser apps`() {
        val blocker = loadBlocker()
        assertFalse(blocker.shouldBlock("com.android.chrome", listOf("https://en.wikipedia.org/wiki/Calculus")))
        assertFalse(blocker.shouldBlock("com.android.chrome", listOf("https://github.com/itzadhi/studyhelper")))
        assertFalse(blocker.shouldBlock("com.google.android.youtube", listOf("pornhub.com")))
    }
}
