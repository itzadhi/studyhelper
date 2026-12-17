package dev.studyhelper.studyhelper.shell

/**
 * Pure-Kotlin strict whitelist validator for AIDL arguments in [ShellServerMain]
 * and caller UID verification. Kept free of Android framework calls so it can
 * be exhaustively unit-tested on the JVM.
 */
object ShellWhitelistValidator {
    const val TARGET_PACKAGE = "dev.studyhelper.studyhelper"

    val ALLOWED_GLOBAL_KEYS = setOf(
        "adb_enabled",
        "adb_wifi_enabled",
        "development_settings_enabled",
    )

    val ALLOWED_APP_OPS = setOf(
        "GET_USAGE_STATS",
        "SYSTEM_ALERT_WINDOW",
    )

    val ALLOWED_APP_OP_MODES = setOf("allow", "ignore", "default")

    val PROTECTED_PACKAGES = setOf(
        TARGET_PACKAGE,
        "android",
        "com.android.systemui",
        "com.android.settings",
        "com.android.phone",
    )

    private val PACKAGE_REGEX = Regex("^[a-zA-Z][a-zA-Z0-9_]*(\\.[a-zA-Z0-9_]+)+$")
    private val COMPONENT_REGEX = Regex("^[a-zA-Z][a-zA-Z0-9_.]*/[a-zA-Z0-9_.]+$")

    fun isCallerAllowed(callingUid: Int, targetAppUid: Int): Boolean {
        if (targetAppUid <= 0) return false
        return callingUid == targetAppUid
    }

    fun isTargetPackage(packageName: String?): Boolean {
        return packageName == TARGET_PACKAGE
    }

    fun isAllowedGlobalKey(key: String?): Boolean {
        return key != null && key in ALLOWED_GLOBAL_KEYS
    }

    fun isAllowedAppOp(packageName: String?, opName: String?): Boolean {
        return isTargetPackage(packageName) && opName != null && opName in ALLOWED_APP_OPS
    }

    fun isValidAccessibilityComponent(componentFlatName: String?): Boolean {
        if (componentFlatName.isNullOrBlank()) return false
        if (!componentFlatName.startsWith("$TARGET_PACKAGE/")) return false
        return COMPONENT_REGEX.matches(componentFlatName)
    }

    fun isAllowedForceStopPackage(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        if (packageName in PROTECTED_PACKAGES) return false
        return PACKAGE_REGEX.matches(packageName)
    }
}
