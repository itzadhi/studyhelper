package dev.studyhelper.studyhelper.service

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReelScrollDetectorTest {

    @Test
    fun `counts TYPE_VIEW_SCROLLED with debounce and ignores SeekBar ticks`() {
        val detector = ReelScrollDetector(scrollDebounceMs = 1_500L, subtreeDebounceMs = 3_000L)

        // First scroll counts
        assertTrue(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "androidx.recyclerview.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 0,
                nowElapsedMs = 2_000L,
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
                nowElapsedMs = 2_500L,
            ),
        )
        // Index changed -> counts even if < 1.5s
        assertTrue(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "androidx.recyclerview.widget.RecyclerView",
                contentChangeTypes = 0,
                fromIndex = 1,
                nowElapsedMs = 2_800L,
            ),
        )
        // SeekBar / ProgressBar content change never counts
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = false,
                isContentChangeEvent = true,
                className = "android.widget.SeekBar",
                contentChangeTypes = 1,
                fromIndex = -1,
                nowElapsedMs = 10_000L,
            ),
        )
    }

    @Test
    fun `counts subtree content change on FrameLayout after debounce`() {
        val detector = ReelScrollDetector(scrollDebounceMs = 1_500L, subtreeDebounceMs = 3_000L)

        // Text-only content change (contentChangeTypes = 2) ignored
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = false,
                isContentChangeEvent = true,
                className = "android.widget.FrameLayout",
                contentChangeTypes = 2,
                fromIndex = -1,
                nowElapsedMs = 5_000L,
            ),
        )
        // Subtree change (contentChangeTypes = 1) counts
        assertTrue(
            detector.shouldCountEvent(
                isScrollEvent = false,
                isContentChangeEvent = true,
                className = "android.widget.FrameLayout",
                contentChangeTypes = 1,
                fromIndex = -1,
                nowElapsedMs = 5_000L,
            ),
        )
    }

    @Test
    fun `short video context ignores normal YouTube and matches Shorts or Reels`() {
        val detector = ReelScrollDetector()
        assertFalse(
            detector.isShortVideoContext(
                "com.google.android.youtube",
                "com.google.android.apps.youtube.app.watchwhile.WatchWhileActivity",
                listOf("Home", "Subscriptions"),
            ),
        )
        assertTrue(
            detector.isShortVideoContext(
                "com.google.android.youtube",
                "android.widget.FrameLayout",
                listOf("Shorts", "Remix"),
            ),
        )
        assertTrue(
            detector.isShortVideoContext(
                "com.zhiliaoapp.musically",
                "android.widget.FrameLayout",
                emptyList(),
            ),
        )
    }
}
