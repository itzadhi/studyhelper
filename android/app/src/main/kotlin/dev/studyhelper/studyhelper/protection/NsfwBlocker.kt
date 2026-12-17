package dev.studyhelper.studyhelper.protection

import android.content.Context
import org.json.JSONObject

/**
 * 100% offline NSFW / adult website blocker for Android browsers.
 * Combines curated domain lists (StevenBlack/hosts, HaGeZi NSFW, BlockListProject,
 * Energized, bon-appetit/porn-domains, mhxion/pornaway) with regex patterns and
 * user-defined custom patterns. Evaluates only a local boolean; never logs or stores URLs.
 */
class NsfwBlocker(
    private val browserPackages: Set<String>,
    private val blockedDomains: List<String>,
    private val blockedKeywords: List<String>,
    private val blockedRegexes: List<Regex> = emptyList(),
) {
    private val keywordRegexes: List<Regex> = blockedKeywords.map { kw ->
        Regex("""\b${Regex.escape(kw)}\b""", RegexOption.IGNORE_CASE)
    }

    fun isBrowser(packageName: String?): Boolean {
        return packageName != null && browserPackages.contains(packageName)
    }

    fun urlBarViewIdsFor(packageName: String): List<String> {
        return BROWSER_URL_BAR_IDS[packageName] ?: DEFAULT_URL_BAR_IDS
    }

    fun shouldBlock(
        packageName: String?,
        eventTexts: List<String>,
        customPatterns: List<String> = emptyList(),
    ): Boolean {
        if (!isBrowser(packageName)) return false
        if (eventTexts.isEmpty()) return false
        val combined = eventTexts.joinToString(" ").lowercase()
        if (combined.isBlank()) return false

        if (blockedDomains.any { domain -> combined.contains(domain) }) {
            return true
        }
        if (blockedRegexes.any { regex -> regex.containsMatchIn(combined) }) {
            return true
        }
        if (keywordRegexes.any { regex -> regex.containsMatchIn(combined) }) {
            return true
        }
        for (raw in customPatterns) {
            val pat = raw.trim()
            if (pat.isEmpty()) continue
            if (pat.startsWith("/") && pat.endsWith("/") && pat.length > 2) {
                val re = runCatching {
                    Regex(pat.substring(1, pat.length - 1), RegexOption.IGNORE_CASE)
                }.getOrNull()
                if (re != null && re.containsMatchIn(combined)) return true
            } else if (combined.contains(pat.lowercase())) {
                return true
            }
        }
        return false
    }

    companion object {
        private val DEFAULT_URL_BAR_IDS = listOf(
            "com.android.chrome:id/url_bar",
            "com.sec.android.app.sbrowser:id/location_bar_edit_text",
        )

        private val BROWSER_URL_BAR_IDS = mapOf(
            "com.android.chrome" to listOf("com.android.chrome:id/url_bar"),
            "com.chrome.beta" to listOf("com.chrome.beta:id/url_bar"),
            "com.chrome.dev" to listOf("com.chrome.dev:id/url_bar"),
            "com.sec.android.app.sbrowser" to listOf("com.sec.android.app.sbrowser:id/location_bar_edit_text"),
            "org.mozilla.firefox" to listOf("org.mozilla.firefox:id/mozac_browser_toolbar_url_view"),
            "org.mozilla.fenix" to listOf("org.mozilla.fenix:id/mozac_browser_toolbar_url_view"),
            "com.microsoft.emmx" to listOf("com.microsoft.emmx:id/url_bar"),
            "com.brave.browser" to listOf("com.brave.browser:id/url_bar"),
            "com.opera.browser" to listOf("com.opera.browser:id/url_field"),
            "com.opera.mini.native" to listOf("com.opera.mini.native:id/url_field"),
            "com.vivaldi.browser" to listOf("com.vivaldi.browser:id/url_bar"),
            "com.duckduckgo.mobile.android" to listOf("com.duckduckgo.mobile.android:id/omnibarTextInput"),
            "com.kiwibrowser.browser" to listOf("com.kiwibrowser.browser:id/url_bar"),
        )

        fun fromJson(jsonText: String): NsfwBlocker {
            val obj = JSONObject(jsonText)
            val browsers = obj.getJSONArray("browserPackages").toList().toSet()
            val domains = obj.getJSONArray("blockedDomains").toList().map { it.lowercase() }
            val keywords = obj.getJSONArray("blockedKeywords").toList().map { it.lowercase() }
            val regexes = if (obj.has("blockedRegexes")) {
                obj.getJSONArray("blockedRegexes").toList().mapNotNull { pattern ->
                    runCatching { Regex(pattern, RegexOption.IGNORE_CASE) }.getOrNull()
                }
            } else {
                emptyList()
            }
            return NsfwBlocker(browsers, domains, keywords, regexes)
        }

        fun loadFromAssets(context: Context): NsfwBlocker {
            val json = try {
                context.assets.open("flutter_assets/assets/nsfw_domains.json")
                    .bufferedReader()
                    .use { it.readText() }
            } catch (_: Exception) {
                FALLBACK_JSON
            }
            return fromJson(json)
        }

        private fun org.json.JSONArray.toList(): List<String> =
            List(length()) { idx -> getString(idx) }

        private const val FALLBACK_JSON = """
        {
          "browserPackages": ["com.android.chrome", "com.sec.android.app.sbrowser", "org.mozilla.firefox"],
          "blockedDomains": ["pornhub.com", "xvideos.com", "xnxx.com", "xhamster.com", "redtube.com"],
          "blockedKeywords": ["pornhub", "xvideos", "xnxx", "xhamster", "nsfw"],
          "blockedRegexes": ["[a-z0-9-]+\\.(xxx|porn|sex|adult|webcam)\\b"]
        }
        """
    }
}
