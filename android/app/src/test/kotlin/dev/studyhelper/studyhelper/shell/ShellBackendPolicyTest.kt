package dev.studyhelper.studyhelper.shell

import dev.studyhelper.studyhelper.protection.ProtectionStatus
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ShellBackendPolicyTest {

    @Test
    fun `backend selection prefers builtIn over external Shizuku over none`() {
        assertEquals(
            BackendKind.BUILT_IN,
            EnhancedLockdownPolicy.selectBackend(builtInAvailable = true, externalShizukuAvailable = true),
        )
        assertEquals(
            BackendKind.EXTERNAL_SHIZUKU,
            EnhancedLockdownPolicy.selectBackend(builtInAvailable = false, externalShizukuAvailable = true),
        )
        assertEquals(
            BackendKind.NONE,
            EnhancedLockdownPolicy.selectBackend(builtInAvailable = false, externalShizukuAvailable = false),
        )
    }

    @Test
    fun `DEV_MODE never enforces adb lockdown or dev options guard`() {
        assertFalse(
            EnhancedLockdownPolicy.shouldEnforceDevOptionsGuard(
                protectionStatus = ProtectionStatus.PROTECTED,
                devOptionsGuardEnabled = true,
                isDevMode = true,
            ),
        )
        assertEquals(
            LockdownDirective.NO_OP,
            EnhancedLockdownPolicy.computeLockdownDirective(
                protectionStatus = ProtectionStatus.PROTECTED,
                adbLockdownEnabled = true,
                restoreSaved = false,
                isDevMode = true,
            ),
        )
    }

    @Test
    fun `adb lockdown is disabled and restores previous settings if saved`() {
        assertFalse(
            EnhancedLockdownPolicy.shouldEnforceDevOptionsGuard(
                protectionStatus = ProtectionStatus.PROTECTED,
                devOptionsGuardEnabled = true,
                isDevMode = false,
            ),
        )
        assertEquals(
            LockdownDirective.NO_OP,
            EnhancedLockdownPolicy.computeLockdownDirective(
                protectionStatus = ProtectionStatus.PROTECTED,
                adbLockdownEnabled = true,
                restoreSaved = false,
                isDevMode = false,
            ),
        )
        assertEquals(
            LockdownDirective.RESTORE_PREVIOUS,
            EnhancedLockdownPolicy.computeLockdownDirective(
                protectionStatus = ProtectionStatus.PROTECTED,
                adbLockdownEnabled = true,
                restoreSaved = true,
                isDevMode = false,
            ),
        )
    }

    @Test
    fun `caller verification and AIDL whitelist reject unauthorized callers and args`() {
        assertTrue(ShellWhitelistValidator.isCallerAllowed(callingUid = 10234, targetAppUid = 10234))
        assertFalse(ShellWhitelistValidator.isCallerAllowed(callingUid = 10999, targetAppUid = 10234))
        assertFalse(ShellWhitelistValidator.isCallerAllowed(callingUid = 2000, targetAppUid = -1))

        assertTrue(ShellWhitelistValidator.isAllowedGlobalKey("adb_enabled"))
        assertFalse(ShellWhitelistValidator.isAllowedGlobalKey("device_provisioned"))

        assertTrue(ShellWhitelistValidator.isAllowedAppOp("dev.studyhelper.studyhelper", "GET_USAGE_STATS"))
        assertFalse(ShellWhitelistValidator.isAllowedAppOp("com.other.app", "GET_USAGE_STATS"))
        assertFalse(ShellWhitelistValidator.isAllowedAppOp("dev.studyhelper.studyhelper", "RUN_IN_BACKGROUND"))

        assertFalse(ShellWhitelistValidator.isAllowedForceStopPackage("dev.studyhelper.studyhelper"))
        assertFalse(ShellWhitelistValidator.isAllowedForceStopPackage("com.android.systemui"))
        assertFalse(ShellWhitelistValidator.isAllowedForceStopPackage("sh -c rm"))
        assertTrue(ShellWhitelistValidator.isAllowedForceStopPackage("com.google.android.youtube"))
    }
}
