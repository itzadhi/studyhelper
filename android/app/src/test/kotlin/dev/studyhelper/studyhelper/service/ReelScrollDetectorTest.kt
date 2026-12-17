package dev.studyhelper.studyhelper.service

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReelScrollDetectorTest {

    @Test
    fun `counts TYPE_VIEW_SCROLLED with settle and debounce and ignores content changes`() {
        val detector = ReelScrollDetector(scrollDebounceMs = 1_500L, enterSettleMs = 900L)
        detector.markAppEntered(1_000L)

        // Within settle window (1000 + 400 < 1900) -> ignored
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "android.support.v7.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 0,
                nowElapsedMs = 1_400L,
            ),
        )

        // Content change on FrameLayout -> ignored
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = false,
                isContentChangeEvent = true,
                className = "android.widget.FrameLayout",
                contentChangeTypes = 1,
                fromIndex = -1,
                nowElapsedMs = 5_000L,
            ),
        )

        // Real scroll after settle window -> counts
        assertTrue(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "androidx.recyclerview.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 0,
                nowElapsedMs = 2_500L,
            ),
        )

        // Too soon (same index) -> debounced
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "androidx.recyclerview.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 0,
                nowElapsedMs = 3_000L,
            ),
        )

        // Index changed -> counts
        assertTrue(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "androidx.recyclerview.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 1,
                nowElapsedMs = 3_300L,
            ),
        )
    }
}
