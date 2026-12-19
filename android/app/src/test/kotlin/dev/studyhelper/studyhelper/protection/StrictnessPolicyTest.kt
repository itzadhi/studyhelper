package dev.studyhelper.studyhelper.protection

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Test
import kotlin.random.Random

class StrictnessPolicyTest {

    @Test
    fun `limit strictness treats 0 as unlimited and lower as stricter`() {
        assertEquals(StrictnessDelta.TIGHTEN, StrictnessPolicy.classifyLimit(0, 45))
        assertEquals(StrictnessDelta.TIGHTEN, StrictnessPolicy.classifyLimit(45, 30))
        assertEquals(StrictnessDelta.SAME, StrictnessPolicy.classifyLimit(30, 30))
        assertEquals(StrictnessDelta.LOOSEN, StrictnessPolicy.classifyLimit(30, 45))
        assertEquals(StrictnessDelta.LOOSEN, StrictnessPolicy.classifyLimit(30, 0))
    }

    @Test
    fun `active period allows narrowing and rejects widening or clearing`() {
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyActivePeriod(-1, -1, 9 * 60, 17 * 60),
        )
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyActivePeriod(9 * 60, 17 * 60, 10 * 60, 16 * 60),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyActivePeriod(10 * 60, 16 * 60, 8 * 60, 16 * 60),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyActivePeriod(9 * 60, 17 * 60, -1, -1),
        )
    }

    @Test
    fun `blocked schedule allows extending hours or days and rejects shortening`() {
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyBlockedSchedule(
                true, 22 * 60, 7 * 60, 0b1111100,
                true, 21 * 60, 7 * 60, 0b1111111,
            ),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyBlockedSchedule(
                true, 22 * 60, 7 * 60, 0b1111111,
                true, 22 * 60, 7 * 60, 0b1111100,
            ),
        )
    }

    @Test
    fun `anti-doom classification rejects disabling, raising usage limit, or shortening block`() {
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyAntiDoom(false, 15, 5, true, 15, 5),
        )
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyAntiDoom(true, 15, 5, true, 10, 10),
        )
        assertEquals(
            StrictnessDelta.SAME,
            StrictnessPolicy.classifyAntiDoom(true, 15, 5, true, 15, 5),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyAntiDoom(true, 15, 5, false, 15, 5),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyAntiDoom(true, 15, 5, true, 20, 5),
        )
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyAntiDoom(true, 15, 5, true, 15, 3),
        )
    }

    @Test
    fun `property check - random per-app mutations never classify weakening as TIGHTEN or SAME`() {
        val rng = Random(42)
        repeat(200) {
            val oldTimer = rng.nextInt(0, 120)
            val newTimer = rng.nextInt(0, 120)
            val oldInternet = rng.nextBoolean()
            val newInternet = rng.nextBoolean()
            val oldRule = PerAppRule(
                packageName = "com.example.app",
                dailyTimerMinutes = oldTimer,
                internetBlocked = oldInternet,
            )
            val newRule = oldRule.copy(
                dailyTimerMinutes = newTimer,
                internetBlocked = newInternet,
            )
            val delta = StrictnessPolicy.classifyPerAppRule(oldRule, newRule)
            val timerLoosened = (oldTimer > 0 && (newTimer == 0 || newTimer > oldTimer))
            val internetLoosened = oldInternet && !newInternet
            if (timerLoosened || internetLoosened) {
                assertEquals(StrictnessDelta.LOOSEN, delta)
            } else if (oldRule != newRule) {
                assertNotEquals(StrictnessDelta.LOOSEN, delta)
            }
        }
    }
}
