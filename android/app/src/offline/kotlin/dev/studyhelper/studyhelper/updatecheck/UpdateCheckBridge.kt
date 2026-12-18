package dev.studyhelper.studyhelper.updatecheck

import android.content.Context

data class CachedReleaseInfo(
    val tagName: String,
    val publishedAt: String,
    val body: String,
    val htmlUrl: String,
    val checkedAtMs: Long,
)

/**
 * Offline/F-Droid stub: online update checking is compiled out completely.
 */
object UpdateCheckBridge {
    fun isSupported(): Boolean = false

    fun getCachedRelease(context: Context): CachedReleaseInfo? = null

    fun checkNow(context: Context): CachedReleaseInfo? = null

    fun syncPeriodicCheck(context: Context, enabled: Boolean) = Unit
}
