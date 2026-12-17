package dev.studyhelper.link

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test
import java.io.File

class LoopbackOnlyTest {

    @Test
    fun `loopback host is strictly 127_0_0_1`() {
        assertEquals("127.0.0.1", LoopbackAdbManager.LOOPBACK_HOST)
    }

    @Test
    fun `companion source contains no non-loopback network hosts`() {
        val candidates = listOf(
            File("src/main"),
            File("companion/app/src/main"),
        )
        val root = candidates.firstOrNull { it.exists() } ?: return
        val urlRegex = Regex("""https?://(?!schemas\.android\.com|127\.0\.0\.1|localhost)""", RegexOption.IGNORE_CASE)
        root.walkTopDown()
            .filter { it.isFile && (it.extension == "kt" || it.extension == "xml") }
            .forEach { file ->
                val text = file.readText()
                assertFalse(
                    "Non-loopback URL found in ${file.path}",
                    urlRegex.containsMatchIn(text),
                )
            }
    }
}
