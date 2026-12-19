package dev.studyhelper.studyhelper.ui

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.random.Random

class WaitingRoomChallengeTest {

    @Test
    fun `generateMathChallenge produces valid sum and 4 distinct positive choices`() {
        val rng = Random(1234)
        repeat(100) {
            val challenge = WaitingRoomChallenge.generateMathChallenge(rng)
            assertEquals(challenge.a + challenge.b, challenge.correctAnswer)
            assertEquals("${challenge.a} + ${challenge.b} = ?", challenge.prompt)
            assertEquals(4, challenge.choices.size)
            assertEquals(4, challenge.choices.toSet().size)
            assertTrue(challenge.choices.all { it > 0 })
            assertTrue(challenge.choices.contains(challenge.correctAnswer))
        }
    }

    @Test
    fun `generateMathChallenge is deterministic for identical seeds`() {
        val first = WaitingRoomChallenge.generateMathChallenge(Random(42))
        val second = WaitingRoomChallenge.generateMathChallenge(Random(42))
        assertEquals(first, second)
    }

    @Test
    fun `isCorrect accepts only correctAnswer`() {
        val challenge = WaitingRoomChallenge.generateMathChallenge(Random(7))
        assertTrue(challenge.isCorrect(challenge.correctAnswer))
        for (choice in challenge.choices) {
            if (choice != challenge.correctAnswer) {
                assertFalse(challenge.isCorrect(choice))
            }
        }
        assertFalse(challenge.isCorrect(challenge.correctAnswer + 1))
    }

    @Test
    fun `increasingDelaySeconds follows 10-30-60-120 escalation curve`() {
        assertEquals(10, WaitingRoomChallenge.increasingDelaySeconds(-2))
        assertEquals(10, WaitingRoomChallenge.increasingDelaySeconds(0))
        assertEquals(10, WaitingRoomChallenge.increasingDelaySeconds(1))
        assertEquals(30, WaitingRoomChallenge.increasingDelaySeconds(2))
        assertEquals(60, WaitingRoomChallenge.increasingDelaySeconds(3))
        assertEquals(120, WaitingRoomChallenge.increasingDelaySeconds(4))
        assertEquals(120, WaitingRoomChallenge.increasingDelaySeconds(5))
        assertEquals(120, WaitingRoomChallenge.increasingDelaySeconds(20))
    }

    @Test
    fun `breathingPhase cycles 4-4-4 cleanly`() {
        assertEquals("Inhale...", WaitingRoomChallenge.breathingPhase(-1))
        assertEquals("Inhale...", WaitingRoomChallenge.breathingPhase(0))
        assertEquals("Inhale...", WaitingRoomChallenge.breathingPhase(3))
        assertEquals("Hold...", WaitingRoomChallenge.breathingPhase(4))
        assertEquals("Hold...", WaitingRoomChallenge.breathingPhase(7))
        assertEquals("Exhale...", WaitingRoomChallenge.breathingPhase(8))
        assertEquals("Exhale...", WaitingRoomChallenge.breathingPhase(11))
        assertEquals("Inhale...", WaitingRoomChallenge.breathingPhase(12))
    }
}
