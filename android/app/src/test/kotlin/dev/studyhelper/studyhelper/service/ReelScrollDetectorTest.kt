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

        // HorizontalScrollView (chip bar) -> ignored
        assertFalse(
            detector.shouldCountEvent(
                isScrollEvent = true,
                isContentChangeEvent = false,
                className = "android.widget.HorizontalScrollView",
                contentChangeTypes = 0,
                fromIndex = 2,
                nowElapsedMs = 6_000L,
            ),
        )
    }

    @Test
    fun `detects Shorts and Reels view IDs only for supported video apps`() {
        val ytIds = ReelScrollDetector.shortVideoViewIdsFor("com.google.android.youtube")
        assertTrue(ytIds.contains("com.google.android.youtube:id/reel_recycler"))
        assertTrue(ytIds.contains("com.google.android.youtube:id/reel_watch_player"))
        assertTrue(ReelScrollDetector.supportsShortVideoDetection("com.google.android.youtube"))

        val igIds = ReelScrollDetector.shortVideoViewIdsFor("com.instagram.android")
        assertTrue(igIds.contains("com.instagram.android:id/clips_viewer_view_pager"))
        assertTrue(ReelScrollDetector.supportsShortVideoDetection("com.instagram.android"))

        assertTrue(ReelScrollDetector.isAlwaysShortVideoApp("com.zhiliaoapp.musically"))
        assertFalse(ReelScrollDetector.isAlwaysShortVideoApp("com.google.android.youtube"))
        assertFalse(ReelScrollDetector.supportsShortVideoDetection("com.android.chrome"))
    }
}
