package dev.studyhelper.studyhelper.usage

import dev.studyhelper.studyhelper.protection.PerAppRule
import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class UsageLimitEvaluatorTest {

    @Test
    fun `mid-session daily timer returns exact remaining delay then blocks at limit`() {
        val rule = PerAppRule(packageName = "com.example.app", dailyTimerMinutes = 1)
        val before = UsageLimitEvaluator.evaluate(
            pkg = "com.example.app",
            appName = "Example",
            perApp = rule,
            matchingGroups = emptyList(),
            usedMsByPkg = mapOf("com.example.app" to 45_000L),
            launchCount = 1,
            minuteOfDay = 600,
        )
        assertFalse(before.isBlocked)
        assertEquals(15_000L, before.nextEnforcementDelayMs)

        val atLimit = UsageLimitEvaluator.evaluate(
            pkg = "com.example.app",
            appName = "Example",
            perApp = rule,
            matchingGroups = emptyList(),
            usedMsByPkg = mapOf("com.example.app" to 60_000L),
            launchCount = 1,
            minuteOfDay = 600,
        )
        assertTrue(atLimit.isBlocked)
        assertEquals(LimitDecisionKind.DAILY_TIMER, atLimit.kind)
    }

    @Test
    fun `screen off does not accumulate usage and midnight resets counter`() {
        val initial = DailyUsageCounter(dayKey = "2026-12-18", packageName = "com.example.app", usedMs = 30_000L)
        val screenOff = UsageLimitEvaluator.accumulateDelta(
            counter = initial,
            currentDayKey = "2026-12-18",
            deltaMs = 120_000L,
            heartbeatElapsedMs = 500_000L,
            isInteractive = false,
        )
        assertEquals(30_000L, screenOff.usedMs)

        val nextDay = UsageLimitEvaluator.accumulateDelta(
            counter = screenOff,
            currentDayKey = "2026-12-19",
            deltaMs = 10_000L,
            heartbeatElapsedMs = 510_000L,
            isInteractive = true,
        )
        assertEquals("2026-12-19", nextDay.dayKey)
        assertEquals(10_000L, nextDay.usedMs)
    }

    @Test
    fun `recoverOpenSession credits heartbeat delta capped at 60s`() {
        val counter = DailyUsageCounter(
            dayKey = "2026-12-18",
            packageName = "com.example.app",
            usedMs = 20_000L,
            lastHeartbeatElapsedMs = 150_000L,
        )
        val recovered = UsageLimitEvaluator.recoverOpenSession(
            counter = counter,
            currentDayKey = "2026-12-18",
            sessionStartElapsedMs = 135_000L,
        )
        assertEquals(35_000L, recovered.usedMs)
    }

    @Test
    fun `group combined daily limit sums member packages`() {
        val group = VpnGroupRule(
            id = "social",
            name = "Social",
            enabled = true,
            packages = setOf("com.a", "com.b"),
            scheduleEnabled = false,
            startMinute = 0,
            endMinute = 0,
            dailyLimitMinutes = 2,
        )
        val under = UsageLimitEvaluator.evaluate(
            pkg = "com.a",
            appName = "App A",
            perApp = PerAppRule("com.a"),
            matchingGroups = listOf(group),
            usedMsByPkg = mapOf("com.a" to 70_000L, "com.b" to 30_000L),
            launchCount = 1,
            minuteOfDay = 700,
        )
        assertFalse(under.isBlocked)
        assertNotNull(under.nextEnforcementDelayMs)
        assertEquals(20_000L, under.nextEnforcementDelayMs)

        val over = UsageLimitEvaluator.evaluate(
            pkg = "com.a",
            appName = "App A",
            perApp = PerAppRule("com.a"),
            matchingGroups = listOf(group),
            usedMsByPkg = mapOf("com.a" to 70_000L, "com.b" to 50_000L),
            launchCount = 1,
            minuteOfDay = 700,
        )
        assertTrue(over.isBlocked)
        assertEquals(LimitDecisionKind.GROUP_LIMIT, over.kind)
    }

    @Test
    fun `launch limit and active period are enforced`() {
        val launchBlocked = UsageLimitEvaluator.evaluate(
            pkg = "com.a",
            appName = "App A",
            perApp = PerAppRule("com.a", launchLimit = 3),
            matchingGroups = emptyList(),
            usedMsByPkg = emptyMap(),
            launchCount = 4,
            minuteOfDay = 700,
        )
        assertEquals(LimitDecisionKind.LAUNCH_LIMIT, launchBlocked.kind)

        val periodBlocked = UsageLimitEvaluator.evaluate(
            pkg = "com.a",
            appName = "App A",
            perApp = PerAppRule("com.a", activeStartMinute = 540, activeEndMinute = 1020),
            matchingGroups = emptyList(),
            usedMsByPkg = emptyMap(),
            launchCount = 1,
            minuteOfDay = 1200,
        )
        assertEquals(LimitDecisionKind.ACTIVE_PERIOD, periodBlocked.kind)
    }
}
