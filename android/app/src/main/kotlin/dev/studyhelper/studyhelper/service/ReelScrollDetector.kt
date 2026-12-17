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
            cls.contains("Chronometer", ignoreCase = true)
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
}
