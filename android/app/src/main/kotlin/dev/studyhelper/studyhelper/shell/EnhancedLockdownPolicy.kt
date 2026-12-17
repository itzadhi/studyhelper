package dev.studyhelper.studyhelper.shell

import dev.studyhelper.studyhelper.protection.ProtectionStatus

enum class BackendKind {
    NONE,
    BUILT_IN,
    EXTERNAL_SHIZUKU,
}

data class EnhancedConfigSnapshot(
    val sessionToken: String = "",
    val selfHealA11y: Boolean = true,
    val adbLockdown: Boolean = true,
    val devOptionsGuard: Boolean = true,
    val appOpsKeeper: Boolean = true,
    val prevAdbEnabled: Int = 0,
    val prevAdbWifiEnabled: Int = 0,
    val prevDevSettingsEnabled: Int = 0,
    val restoreSaved: Boolean = false,
)

enum class LockdownDirective {
    NO_OP,
    APPLY_LOCKDOWN,
    RESTORE_PREVIOUS,
}

/**
 * Pure-Kotlin policy engine for backend selection and DEV_MODE-safe ADB lockdown.
 * Unit-tested on the JVM without Android dependencies.
 */
object EnhancedLockdownPolicy {
    fun selectBackend(
        builtInAvailable: Boolean,
        externalShizukuAvailable: Boolean,
    ): BackendKind {
        return when {
            builtInAvailable -> BackendKind.BUILT_IN
            externalShizukuAvailable -> BackendKind.EXTERNAL_SHIZUKU
            else -> BackendKind.NONE
        }
    }

    fun shouldEnforceDevOptionsGuard(
        protectionStatus: ProtectionStatus,
        devOptionsGuardEnabled: Boolean,
        isDevMode: Boolean,
    ): Boolean = false

    fun computeLockdownDirective(
        protectionStatus: ProtectionStatus,
        adbLockdownEnabled: Boolean,
        restoreSaved: Boolean,
        isDevMode: Boolean,
    ): LockdownDirective {
        // ADB / Developer options lockdown is intentionally disabled; only restore if previously saved.
        return if (restoreSaved) LockdownDirective.RESTORE_PREVIOUS else LockdownDirective.NO_OP
    }
}
