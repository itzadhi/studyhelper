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
        // None -> 09:00..17:00 = TIGHTEN
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyActivePeriod(-1, -1, 9 * 60, 17 * 60),
        )
        // 09:00..17:00 -> 10:00..16:00 = TIGHTEN (subset of allowed minutes)
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyActivePeriod(9 * 60, 17 * 60, 10 * 60, 16 * 60),
        )
        // 10:00..16:00 -> 08:00..16:00 = LOOSEN
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyActivePeriod(10 * 60, 16 * 60, 8 * 60, 16 * 60),
        )
        // 09:00..17:00 -> None = LOOSEN
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyActivePeriod(9 * 60, 17 * 60, -1, -1),
        )
    }

    @Test
    fun `blocked schedule allows extending hours or days and rejects shortening`() {
        // 22:00..07:00 -> 21:00..07:00 = TIGHTEN
        assertEquals(
            StrictnessDelta.TIGHTEN,
            StrictnessPolicy.classifyBlockedSchedule(
                true, 22 * 60, 7 * 60, 0b1111100,
                true, 21 * 60, 7 * 60, 0b1111111,
            ),
        )
        // Removing a day = LOOSEN
        assertEquals(
            StrictnessDelta.LOOSEN,
            StrictnessPolicy.classifyBlockedSchedule(
                true, 22 * 60, 7 * 60, 0b1111111,
                true, 22 * 60, 7 * 60, 0b1111100,
            ),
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
