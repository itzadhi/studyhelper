package dev.studyhelper.studyhelper.l10n

import android.app.LocaleManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.os.LocaleList
import dev.studyhelper.studyhelper.MainActivity
import java.util.Locale

/**
 * Applies saved app locale (`system`, `en`, `ta`) to both Android 13+
 * per-app system settings (`LocaleManager`) and background service contexts.
 */
object LocaleHelper {

    fun getSavedLocaleCode(context: Context): String {
        val prefs = context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString("app_locale", "en") ?: "en"
    }

    fun applyAppLocale(context: Context, localeCode: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val lm = context.getSystemService(LocaleManager::class.java)
            if (lm != null) {
                lm.applicationLocales = when (localeCode) {
                    "ta" -> LocaleList.forLanguageTags("ta")
                    "en" -> LocaleList.forLanguageTags("en")
                    else -> LocaleList.getEmptyLocaleList()
                }
            }
        }
    }

    fun localizedContext(context: Context): Context {
        val code = getSavedLocaleCode(context)
        if (code == "system") return context
        val locale = if (code == "ta") Locale("ta") else Locale.ENGLISH
        val config = Configuration(context.resources.configuration)
        config.setLocale(locale)
        return context.createConfigurationContext(config)
    }
}
