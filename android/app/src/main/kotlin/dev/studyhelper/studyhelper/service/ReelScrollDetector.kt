package dev.studyhelper.studyhelper.service

/**
 * Pure-Kotlin reel/short swipe detector based on AccessibilityEvent
 * metadata (TYPE_VIEW_SCROLLED on RecyclerView/ViewPager with settle grace
 * + debounce) — never logs or stores screen text.
 */
class ReelScrollDetector(
    private val scrollDebounceMs: Long = 1_500L,
    private val enterSettleMs: Long = 900L,
) {
    private var lastCountedElapsedMs: Long = 0L
    private var enteredAppElapsedMs: Long = 0L
    private var lastFromIndex: Int = -1

    fun reset() {
        lastCountedElapsedMs = 0L
        enteredAppElapsedMs = 0L
        lastFromIndex = -1
    }

    fun markAppEntered(nowElapsedMs: Long) {
        enteredAppElapsedMs = nowElapsedMs
    }

    fun shouldCountEvent(
        isScrollEvent: Boolean,
        isContentChangeEvent: Boolean,
        className: String?,
        contentChangeTypes: Int,
        fromIndex: Int,
        nowElapsedMs: Long,
    ): Boolean {
        // Only count real scroll events (now reliably emitted thanks to flagIncludeNotImportantViews).
        if (!isScrollEvent || isContentChangeEvent) return false

        val cls = className ?: ""
        if (cls.contains("SeekBar", ignoreCase = true) ||
            cls.contains("ProgressBar", ignoreCase = true) ||
            cls.contains("TextView", ignoreCase = true) ||
            cls.contains("Chronometer", ignoreCase = true) ||
            cls.contains("HorizontalScrollView", ignoreCase = true)
        ) {
            return false
        }

        // Ignore initial layout scroll immediately when opening the app.
        if (enteredAppElapsedMs > 0L && nowElapsedMs - enteredAppElapsedMs < enterSettleMs) {
            return false
        }

        val indexChanged = fromIndex >= 0 && fromIndex != lastFromIndex
        val elapsedOk = nowElapsedMs - lastCountedElapsedMs >= scrollDebounceMs
        if (indexChanged || elapsedOk) {
            lastCountedElapsedMs = nowElapsedMs
            if (fromIndex >= 0) lastFromIndex = fromIndex
            return true
        }
        return false
    }

    companion object {
        private val ALWAYS_SHORT_VIDEO_PACKAGES = setOf(
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
            "com.ss.android.ugc.aweme",
            "com.kwai.video",
            "com.smile.gifmaker",
        )

        private val YOUTUBE_PACKAGES = setOf(
            "com.google.android.youtube",
            "app.revanced.android.youtube",
            "app.rvx.android.youtube",
        )

        fun isAlwaysShortVideoApp(pkg: String): Boolean = ALWAYS_SHORT_VIDEO_PACKAGES.contains(pkg)

        fun shortVideoViewIdsFor(pkg: String): List<String> {
            return when {
                YOUTUBE_PACKAGES.contains(pkg) -> listOf(
                    "$pkg:id/reel_recycler",
                    "$pkg:id/reel_watch_player",
                    "$pkg:id/reel_player_page_container",
                    "$pkg:id/shorts_player_container",
                    "$pkg:id/reel_player_underlay",
                )
                pkg == "com.instagram.android" -> listOf(
                    "com.instagram.android:id/clips_viewer_view_pager",
                    "com.instagram.android:id/clips_video_container",
                    "com.instagram.android:id/clips_swipe_refresh_container",
                )
                pkg == "com.facebook.katana" -> listOf(
                    "com.facebook.katana:id/reels_viewer_container",
                )
                else -> emptyList()
            }
        }

        fun supportsShortVideoDetection(pkg: String): Boolean =
            isAlwaysShortVideoApp(pkg) || shortVideoViewIdsFor(pkg).isNotEmpty()
    }
}
