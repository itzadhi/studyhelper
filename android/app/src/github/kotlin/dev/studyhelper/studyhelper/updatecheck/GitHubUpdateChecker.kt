package dev.studyhelper.studyhelper.updatecheck

import android.content.Context
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL

data class CachedReleaseInfo(
    val tagName: String,
    val publishedAt: String,
    val body: String,
    val htmlUrl: String,
    val checkedAtMs: Long,
)

/**
 * Isolated HTTPS client for opt-in GitHub release checks (`github` flavor only).
 *
 * Privacy & security invariants:
 * - Single class opening a network connection in the entire codebase.
 * - Contacts ONLY `api.github.com` (or injected test localhost URL).
 * - Sends zero cookies, zero auth tokens, zero device identifiers; generic User-Agent.
 * - Uses conditional ETag (`If-None-Match`), 10s timeouts, 256 KB response cap,
 *   same-host redirect enforcement, and rate-limit backoff.
 */
class GitHubUpdateChecker(
    private val context: Context,
    private val endpointUrl: String = DEFAULT_ENDPOINT,
) {
    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun getCachedRelease(): CachedReleaseInfo? {
        val tag = prefs.getString(KEY_TAG, null) ?: return null
        return CachedReleaseInfo(
            tagName = tag,
            publishedAt = prefs.getString(KEY_PUBLISHED, "") ?: "",
            body = prefs.getString(KEY_BODY, "") ?: "",
            htmlUrl = prefs.getString(KEY_URL, "") ?: "",
            checkedAtMs = prefs.getLong(KEY_CHECKED_AT, 0L),
        )
    }

    fun checkLatestRelease(nowMs: Long = System.currentTimeMillis()): CachedReleaseInfo? {
        val backoffUntil = prefs.getLong(KEY_BACKOFF_UNTIL, 0L)
        if (nowMs < backoffUntil) {
            return getCachedRelease()
        }

        val url = URL(endpointUrl)
        val conn = (url.openConnection() as HttpURLConnection).apply {
            requestMethod = "GET"
            connectTimeout = TIMEOUT_MS
            readTimeout = TIMEOUT_MS
            instanceFollowRedirects = false
            useCaches = false
            setRequestProperty("Accept", "application/vnd.github+json")
            setRequestProperty("User-Agent", "StudyHelper-UpdateCheck")
            prefs.getString(KEY_ETAG, null)?.let { etag ->
                setRequestProperty("If-None-Match", etag)
            }
        }

        return try {
            var activeConn = conn
            var code = activeConn.responseCode
            if (code in 301..308) {
                val loc = activeConn.getHeaderField("Location") ?: return getCachedRelease()
                val redirectUrl = URL(loc)
                if (!isAllowedHost(url, redirectUrl)) {
                    return getCachedRelease()
                }
                activeConn.disconnect()
                activeConn = (redirectUrl.openConnection() as HttpURLConnection).apply {
                    requestMethod = "GET"
                    connectTimeout = TIMEOUT_MS
                    readTimeout = TIMEOUT_MS
                    instanceFollowRedirects = false
                    setRequestProperty("Accept", "application/vnd.github+json")
                    setRequestProperty("User-Agent", "StudyHelper-UpdateCheck")
                }
                code = activeConn.responseCode
            }

            if (code == HttpURLConnection.HTTP_NOT_MODIFIED) {
                prefs.edit().putLong(KEY_CHECKED_AT, nowMs).apply()
                return getCachedRelease()
            }

            if (code == 403 || code == 429) {
                val retrySec = activeConn.getHeaderField("Retry-After")?.toLongOrNull() ?: 3600L
                prefs.edit().putLong(KEY_BACKOFF_UNTIL, nowMs + retrySec * 1000L).apply()
                return getCachedRelease()
            }

            if (code !in 200..299) {
                return getCachedRelease()
            }

            val raw = readCapped(activeConn.inputStream, MAX_RESPONSE_BYTES) ?: return getCachedRelease()
            val obj = JSONObject(raw)
            if (obj.optBoolean("draft", false) || obj.optBoolean("prerelease", false)) {
                return getCachedRelease()
            }

            val tag = obj.optString("tag_name", "").trim()
            val htmlUrl = obj.optString("html_url", "").trim()
            if (tag.isEmpty() || !htmlUrl.startsWith("https://github.com/")) {
                return getCachedRelease()
            }

            val info = CachedReleaseInfo(
                tagName = tag,
                publishedAt = obj.optString("published_at", ""),
                body = obj.optString("body", ""),
                htmlUrl = htmlUrl,
                checkedAtMs = nowMs,
            )
            prefs.edit()
                .putString(KEY_TAG, info.tagName)
                .putString(KEY_PUBLISHED, info.publishedAt)
                .putString(KEY_BODY, info.body)
                .putString(KEY_URL, info.htmlUrl)
                .putLong(KEY_CHECKED_AT, nowMs)
                .apply {
                    activeConn.getHeaderField("ETag")?.let { putString(KEY_ETAG, it) }
                }
                .apply()
            info
        } catch (_: Exception) {
            getCachedRelease()
        } finally {
            conn.disconnect()
        }
    }

    private fun isAllowedHost(original: URL, redirect: URL): Boolean {
        if (redirect.protocol != "https" && original.protocol == "https") return false
        return redirect.host.equals(original.host, ignoreCase = true)
    }

    private fun readCapped(stream: java.io.InputStream, maxBytes: Int): String? {
        val out = ByteArrayOutputStream()
        val buf = ByteArray(4096)
        var total = 0
        stream.use { input ->
            while (true) {
                val n = input.read(buf)
                if (n <= 0) break
                total += n
                if (total > maxBytes) return null
                out.write(buf, 0, n)
            }
        }
        return out.toString(Charsets.UTF_8.name())
    }

    companion object {
        const val DEFAULT_ENDPOINT =
            "https://api.github.com/repos/itzadhi/studyhelper/releases/latest"
        private const val TIMEOUT_MS = 10_000
        private const val MAX_RESPONSE_BYTES = 256 * 1024
        private const val PREFS_NAME = "studyhelper_update_check"
        private const val KEY_ETAG = "etag"
        private const val KEY_TAG = "tag_name"
        private const val KEY_PUBLISHED = "published_at"
        private const val KEY_BODY = "body"
        private const val KEY_URL = "html_url"
        private const val KEY_CHECKED_AT = "checked_at_ms"
        private const val KEY_BACKOFF_UNTIL = "backoff_until_ms"
    }
}
