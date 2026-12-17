package dev.studyhelper.studyhelper.service

/**
 * Pure-Kotlin reel/short swipe detector based on AccessibilityEvent metadata
 * (eventType, className, contentChangeTypes, scrollDeltaY, fromIndex) — never
 * reads or stores screen text.
 */
class ReelScrollDetector(
    private val scrollDebounceMs: Long = 1_500L,
    private val subtreeDebounceMs: Long = 3_000L,
) {
    private var lastCountedElapsedMs: Long = 0L
    private var lastFromIndex: Int = -1

    fun reset() {
        lastCountedElapsedMs = 0L
        lastFromIndex = -1
    }

    fun shouldCountEvent(
        isScrollEvent: Boolean,
        isContentChangeEvent: Boolean,
        className: String?,
        contentChangeTypes: Int,
        fromIndex: Int,
        nowElapsedMs: Long,
    ): Boolean {
        val cls = className ?: ""
        // Never count playback timer / progress bar ticks.
        if (cls.contains("SeekBar", ignoreCase = true) ||
            cls.contains("ProgressBar", ignoreCase = true) ||
            cls.contains("TextView", ignoreCase = true) ||
            cls.contains("Chronometer", ignoreCase = true)
        ) {
            return false
        }

        if (isScrollEvent) {
            val indexChanged = fromIndex >= 0 && fromIndex != lastFromIndex
            val elapsedOk = nowElapsedMs - lastCountedElapsedMs >= scrollDebounceMs
            if (indexChanged || elapsedOk) {
                lastCountedElapsedMs = nowElapsedMs
                if (fromIndex >= 0) lastFromIndex = fromIndex
                return true
            }
            return false
        }

        if (isContentChangeEvent) {
            // CONTENT_CHANGE_TYPE_SUBTREE = 1, CONTENT_CHANGE_TYPE_PANE_APPEARED = 16
            val isSubtreeOrPane = (contentChangeTypes and 1) != 0 || (contentChangeTypes and 16) != 0
            if (!isSubtreeOrPane) return false

            val elapsedOk = nowElapsedMs - lastCountedElapsedMs >= subtreeDebounceMs
            if (elapsedOk) {
                lastCountedElapsedMs = nowElapsedMs
                return true
            }
        }
        return false
    }
}
