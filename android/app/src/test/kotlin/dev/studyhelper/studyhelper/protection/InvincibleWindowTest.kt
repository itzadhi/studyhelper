package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.ZonedDateTime
import java.time.ZoneId

class InvincibleWindowTest {

    @Test
    fun `disabled invincible mode keeps all config open`() {
        val status = InvincibleWindowStateMachine.evaluate(
            config = InvincibleWindowConfig(enabled = false, windowStartMinute = 21 * 60),
            nowWallMs = 1_700_000_000_000L,
            trustedElapsedMs = 0L,
            deviceZoneId = "UTC",
        )
        assertTrue(status.isOpen)
        assertFalse(status.timezoneMismatch)
    }

    @Test
    fun `locks outside 10-min window, opens inside, and handles midnight wrap`() {
        val zone = ZoneId.of("Asia/Kolkata")
        val cfg = InvincibleWindowConfig(
            enabled = true,
            windowStartMinute = 23 * 60 + 55, // 23:55 -> 00:05
            timezoneId = "Asia/Kolkata",
        )

        val before = ZonedDateTime.of(2026, 12, 18, 23, 50, 0, 0, zone).toInstant().toEpochMilli()
        val sBefore = InvincibleWindowStateMachine.evaluate(cfg, before, 1000L, "Asia/Kolkata")
        assertFalse(sBefore.isOpen)
        assertEquals("11:55 PM", sBefore.opensAtLabel)

        val insideWrap = ZonedDateTime.of(2026, 12, 19, 0, 2, 30, 0, zone).toInstant().toEpochMilli()
        val sInside = InvincibleWindowStateMachine.evaluate(cfg, insideWrap, 1000L, "Asia/Kolkata")
        assertTrue(sInside.isOpen)
        assertEquals(150L, sInside.remainingSeconds) // 2m30s left of 10m window

        val afterWrap = ZonedDateTime.of(2026, 12, 19, 0, 5, 0, 0, zone).toInstant().toEpochMilli()
        val sAfter = InvincibleWindowStateMachine.evaluate(cfg, afterWrap, 1000L, "Asia/Kolkata")
        assertFalse(sAfter.isOpen)
    }

    @Test
    fun `promotes pending window time after 24h trusted elapsed and detects timezone mismatch`() {
        val zone = ZoneId.of("Asia/Kolkata")
        val cfg = InvincibleWindowConfig(
            enabled = true,
            windowStartMinute = 21 * 60,
            timezoneId = "Asia/Kolkata",
            pendingStartMinute = 8 * 60,
            pendingEffectiveTrustedMs = 24L * 3_600_000L,
        )
        val now = ZonedDateTime.of(2026, 12, 18, 8, 3, 0, 0, zone).toInstant().toEpochMilli()

        // Before 24h trusted elapsed -> still 21:00, so 08:03 is locked
        val early = InvincibleWindowStateMachine.evaluate(
            cfg,
            now,
            trustedElapsedMs = 23L * 3_600_000L,
            deviceZoneId = "America/New_York",
        )
        assertFalse(early.isOpen)
        assertTrue(early.timezoneMismatch)
        assertEquals(21 * 60, early.config.windowStartMinute)

        // After 24h trusted elapsed -> promoted to 08:00, so 08:03 is open
        val promoted = InvincibleWindowStateMachine.evaluate(
            cfg,
            now,
            trustedElapsedMs = 24L * 3_600_000L,
            deviceZoneId = "Asia/Kolkata",
        )
        assertTrue(promoted.isOpen)
        assertEquals(8 * 60, promoted.config.windowStartMinute)
        assertEquals(-1, promoted.config.pendingStartMinute)
    }
}
