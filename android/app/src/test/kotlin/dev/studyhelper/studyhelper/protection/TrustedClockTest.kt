package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private class FakeClockSource(
    var elapsed: Long = 10_000L,
    var wall: Long = 1_700_000_000_000L,
    var boot: Int = 1,
    var autoTime: Boolean = true,
) : ClockSource {
    override fun elapsedRealtimeMs(): Long = elapsed
    override fun wallTimeMs(): Long = wall
    override fun bootCount(): Int = boot
    override fun isAutoTimeEnabled(): Boolean = autoTime
}

class TrustedClockTest {

    @Test
    fun `clock set forward 40 days while running does not advance trustedElapsed`() {
        val fake = FakeClockSource()
        val clock = TrustedClock(fake)
        val initial = clock.initialize()

        // User sets date +40 days ahead while 60 seconds actually pass
        fake.elapsed += 60_000L
        fake.wall += 40L * 24 * 3600_000L

        val res = clock.checkpoint(initial)
        assertEquals(60_000L, res.snapshot.trustedElapsedMs)
        assertTrue(res.clockTamperDetected)
        assertFalse(res.rebootDetected)
    }

    @Test
    fun `clock set back 40 days while running does not reduce trustedElapsed`() {
        val fake = FakeClockSource()
        val clock = TrustedClock(fake)
        val initial = clock.initialize()

        fake.elapsed += 120_000L
        fake.wall -= 40L * 24 * 3600_000L

        val res = clock.checkpoint(initial)
        assertEquals(120_000L, res.snapshot.trustedElapsedMs)
        assertTrue(res.clockTamperDetected)
    }

    @Test
    fun `reboot with autoTime ON and no tamper credits powered-off gap`() {
        val fake = FakeClockSource()
        val clock = TrustedClock(fake)
        val initial = clock.initialize()

        // Device reboots after 2 hours powered off
        fake.boot = 2
        fake.elapsed = 5_000L
        fake.wall += 2L * 3600_000L

        val res = clock.checkpoint(initial)
        assertTrue(res.rebootDetected)
        assertFalse(res.clockTamperDetected)
        assertEquals(2L * 3600_000L, res.snapshot.trustedElapsedMs)
    }

    @Test
    fun `reboot with autoTime OFF credits zero for powered-off gap`() {
        val fake = FakeClockSource(autoTime = false)
        val clock = TrustedClock(fake)
        val initial = clock.initialize()

        fake.boot = 2
        fake.elapsed = 5_000L
        fake.wall += 5L * 24 * 3600_000L

        val res = clock.checkpoint(initial)
        assertTrue(res.rebootDetected)
        assertEquals(0L, res.snapshot.trustedElapsedMs)
    }

    @Test
    fun `reboot after time-change broadcast credits zero for powered-off gap`() {
        val fake = FakeClockSource(autoTime = true)
        val clock = TrustedClock(fake)
        val initial = clock.markTimeChanged(clock.initialize())

        fake.boot = 2
        fake.elapsed = 5_000L
        fake.wall += 10L * 24 * 3600_000L

        val res = clock.checkpoint(initial)
        assertTrue(res.rebootDetected)
        assertTrue(res.clockTamperDetected)
        assertEquals(0L, res.snapshot.trustedElapsedMs)
    }
}
