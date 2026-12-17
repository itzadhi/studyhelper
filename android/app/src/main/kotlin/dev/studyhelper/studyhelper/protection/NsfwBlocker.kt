package dev.studyhelper.studyhelper.protection

import android.content.Context
import org.json.JSONObject

/**
 * 100% offline NSFW / adult website blocker for Android browsers.
 * Combines curated domain lists (inspired by StevenBlack/hosts, HaGeZi NSFW,
 * BlockListProject, Energized, and bon-appetit/porn-domains) with Pi-hole/AdGuard
 * style regex patterns. Evaluates only a local boolean; never logs or stores history.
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

    fun shouldBlock(packageName: String?, eventTexts: List<String>): Boolean {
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
        return keywordRegexes.any { regex -> regex.containsMatchIn(combined) }
    }

    companion object {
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
