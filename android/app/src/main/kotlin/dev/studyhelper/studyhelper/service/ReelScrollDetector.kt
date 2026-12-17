package dev.studyhelper.studyhelper.service

/**
 * Pure-Kotlin reel/short swipe & context detector based on AccessibilityEvent
 * metadata (packageName, className, contentChangeTypes, fromIndex, local boolean
 * keyword match) — never logs or stores screen text.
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

    fun isShortVideoContext(
        packageName: String?,
        className: String?,
        eventTexts: List<String>,
    ): Boolean {
        if (packageName.isNullOrBlank()) return false
        if (DEDICATED_SHORT_VIDEO_PACKAGES.contains(packageName)) return true

        val cls = className ?: ""
        if (SHORT_CONTEXT_KEYWORDS.any { cls.contains(it, ignoreCase = true) }) {
            return true
        }
        val combined = eventTexts.joinToString(" ")
        return SHORT_CONTEXT_KEYWORDS.any { combined.contains(it, ignoreCase = true) }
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
            // Ignore text/description-only ticks (2 = TEXT, 4 = CONTENT_DESCRIPTION).
            if ((contentChangeTypes and 2) != 0 || (contentChangeTypes and 4) != 0) {
                return false
            }
            val isSubtreeOrPaneOrUndefined = contentChangeTypes == 0 ||
                (contentChangeTypes and 1) != 0 ||
                (contentChangeTypes and 16) != 0
            if (!isSubtreeOrPaneOrUndefined) return false

            if (nowElapsedMs - lastCountedElapsedMs >= subtreeDebounceMs) {
                lastCountedElapsedMs = nowElapsedMs
                return true
            }
        }
        return false
    }

    companion object {
        private val DEDICATED_SHORT_VIDEO_PACKAGES = setOf(
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
            "com.mx.takatak",
            "in.mohalla.sharechat",
            "com.josh.android",
        )

        private val SHORT_CONTEXT_KEYWORDS = listOf(
            "Shorts",
            "Reel",
            "Clips",
            "Spotlight",
        )
    }
}
