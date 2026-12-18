package dev.studyhelper.studyhelper.apps

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Telephony
import android.telecom.TelecomManager

/**
 * Resolves essential packages that must remain accessible during "Block All Apps Now"
 * (Phone dialer, SMS/Messages, Maps, Launchers, Emergency Dialer, SystemUI).
 */
class WhitelistManager(private val context: Context) {

    @Volatile
    private var cachedAllowed: Set<String> = emptySet()

    @Volatile
    private var lastRefreshMs: Long = 0L

    fun isAlwaysAllowed(packageName: String): Boolean {
        if (packageName == context.packageName || STATIC_ALLOWED.contains(packageName)) {
            return true
        }
        val now = System.currentTimeMillis()
        if (now - lastRefreshMs > CACHE_TTL_MS || cachedAllowed.isEmpty()) {
            cachedAllowed = resolveDynamicAllowed()
            lastRefreshMs = now
        }
        return cachedAllowed.contains(packageName)
    }

    fun getAllowedSnapshot(): Set<String> {
        val now = System.currentTimeMillis()
        if (now - lastRefreshMs > CACHE_TTL_MS || cachedAllowed.isEmpty()) {
            cachedAllowed = resolveDynamicAllowed()
            lastRefreshMs = now
        }
        return STATIC_ALLOWED + cachedAllowed + context.packageName
    }

    private fun resolveDynamicAllowed(): Set<String> {
        val allowed = HashSet<String>()
        val pm = context.packageManager

        // Default Dialer
        try {
            val telecom = context.getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            telecom?.defaultDialerPackage?.let { allowed.add(it) }
        } catch (_: Exception) {
        }

        // Default SMS app
        try {
            Telephony.Sms.getDefaultSmsPackage(context)?.let { allowed.add(it) }
        } catch (_: Exception) {
        }

        // Home Launchers
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
        }
        queryPackages(pm, homeIntent, allowed)

        // Dialer & Maps fallbacks
        queryPackages(pm, Intent(Intent.ACTION_DIAL), allowed)
        queryPackages(
            pm,
            Intent(Intent.ACTION_VIEW, android.net.Uri.parse("geo:0,0?q=maps")),
            allowed,
        )

        return allowed
    }

    private fun queryPackages(
        pm: PackageManager,
        intent: Intent,
        target: MutableSet<String>,
    ) {
        val infos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }
        for (info in infos) {
            info.activityInfo?.packageName?.let { target.add(it) }
        }
    }

    companion object {
        private const val CACHE_TTL_MS = 60_000L
        private val STATIC_ALLOWED = setOf(
            "com.android.systemui",
            "com.android.phone",
            "com.android.server.telecom",
            "com.android.emergency",
            "com.google.android.dialer",
            "com.samsung.android.dialer",
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging",
            "com.google.android.apps.maps",
            "com.google.android.inputmethod.latin",
            "com.samsung.android.honeyboard",
            "com.android.settings",
        )
    }
}
