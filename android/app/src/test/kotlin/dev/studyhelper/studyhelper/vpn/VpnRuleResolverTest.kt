package dev.studyhelper.studyhelper.vpn

import dev.studyhelper.studyhelper.protection.ProtectionStatus
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class VpnRuleResolverTest {

    @Test
    fun `resolves per-app, scheduled groups, usage-limit, overnight, focus and excludes whitelist`() {
        val group = VpnGroupRule(
            id = "social",
            name = "Social",
            packages = setOf("com.instagram.android", "com.google.android.dialer"),
            enabled = true,
            scheduleEnabled = true,
            startMinute = 22 * 60, // 22:00
            endMinute = 7 * 60, // 07:00
        )
        val config = VpnRuleConfig(
            quickBlockEnabled = true,
            blockedPackages = setOf("com.android.chrome", "dev.studyhelper.studyhelper"),
            groups = listOf(group),
            blockOnUsageLimit = true,
            blockOnOvernight = true,
            blockOnFocus = true,
        )

        // At 23:30 (inside 22:00..07:00 overnight schedule) with usageLimitActive=true
        val resolvedNight = VpnRuleResolver.resolveBlockedPackages(
            config = config,
            monitoredPackages = setOf("com.google.android.youtube"),
            whitelistPackages = setOf("com.google.android.dialer", "com.android.systemui"),
            usageLimitActive = true,
            overnightActive = false,
            focusActive = false,
            minuteOfDay = 23 * 60 + 30,
            ownPackageName = "dev.studyhelper.studyhelper",
        )
        assertEquals(
            setOf("com.android.chrome", "com.instagram.android", "com.google.android.youtube"),
            resolvedNight,
        )

        // At 14:00 (outside schedule) with usageLimitActive=false
        val resolvedDay = VpnRuleResolver.resolveBlockedPackages(
            config = config,
            monitoredPackages = setOf("com.google.android.youtube"),
            whitelistPackages = setOf("com.google.android.dialer"),
            usageLimitActive = false,
            overnightActive = false,
            focusActive = false,
            minuteOfDay = 14 * 60,
            ownPackageName = "dev.studyhelper.studyhelper",
        )
        assertEquals(setOf("com.android.chrome"), resolvedDay)
    }

    @Test
    fun `change policy allows tightening anytime and blocks loosening outside edit window`() {
        val base = VpnRuleConfig(
            quickBlockEnabled = true,
            blockedPackages = setOf("com.android.chrome"),
            blockOnUsageLimit = false,
        )
        val tightened = base.copy(
            blockedPackages = setOf("com.android.chrome", "com.instagram.android"),
            blockOnUsageLimit = true,
        )
        val loosened = base.copy(
            blockedPackages = emptySet(),
        )

        // Tightening is allowed even when PROTECTED and edit window closed
        assertTrue(
            VpnChangePolicy.canApply(
                oldConfig = base,
                newConfig = tightened,
                nowElapsedMs = 10_000L,
                protectionStatus = ProtectionStatus.PROTECTED,
            ),
        )

        // Loosening is blocked when PROTECTED and edit window closed
        assertFalse(
            VpnChangePolicy.canApply(
                oldConfig = base,
                newConfig = loosened,
                nowElapsedMs = 10_000L,
                protectionStatus = ProtectionStatus.PROTECTED,
            ),
        )

        // Loosening is allowed during an open edit window
        assertTrue(
            VpnChangePolicy.canApply(
                oldConfig = base.copy(editWindowUntilElapsedMs = 50_000L),
                newConfig = loosened,
                nowElapsedMs = 10_000L,
                protectionStatus = ProtectionStatus.PROTECTED,
            ),
        )

        // Loosening is allowed when UNPROTECTED
        assertTrue(
            VpnChangePolicy.canApply(
                oldConfig = base,
                newConfig = loosened,
                nowElapsedMs = 10_000L,
                protectionStatus = ProtectionStatus.UNPROTECTED,
            ),
        )
    }
}
