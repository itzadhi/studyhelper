package dev.studyhelper.studyhelper.ui

import kotlin.random.Random

/**
 * Pure Kotlin offline arithmetic challenge for the Waiting Room.
 */
data class MathChallenge(
    val a: Int,
    val b: Int,
    val correctAnswer: Int,
    val choices: List<Int>,
) {
    val prompt: String
        get() = "$a + $b = ?"

    fun isCorrect(answer: Int): Boolean = answer == correctAnswer
}

/**
 * Pure Kotlin helpers for Waiting Room arithmetic challenges, escalating
 * focus-break delays, and 4-4-4 guided breathing phases.
 */
object WaitingRoomChallenge {
    const val BREATHING_PHASE_SECONDS = 4
    const val BREATHING_CYCLE_SECONDS = BREATHING_PHASE_SECONDS * 3

    fun generateMathChallenge(random: Random = Random.Default): MathChallenge {
        val a = random.nextInt(12, 50)
        val b = random.nextInt(12, 50)
        val correct = a + b

        val optionSet = LinkedHashSet<Int>(4)
        optionSet.add(correct)
        while (optionSet.size < 4) {
            val magnitude = random.nextInt(1, 13)
            val sign = if (random.nextBoolean()) 1 else -1
            val candidate = correct + magnitude * sign
            if (candidate > 0) {
                optionSet.add(candidate)
            }
        }

        return MathChallenge(
            a = a,
            b = b,
            correctAnswer = correct,
            choices = optionSet.toList().shuffled(random),
        )
    }

    /**
     * Returns the escalating pause duration in seconds for INCREASING focus mode.
     * Attempt 1 (and <= 0 floor): 10s, Attempt 2: 30s, Attempt 3: 60s, Attempt 4+: 120s.
     */
    fun increasingDelaySeconds(attemptCount: Int): Int {
        return when {
            attemptCount <= 1 -> 10
            attemptCount == 2 -> 30
            attemptCount == 3 -> 60
            else -> 120
        }
    }

    /**
     * Returns the calm 4-4-4 guided breathing cue for [elapsedSeconds].
     */
    fun breathingPhase(elapsedSeconds: Int): String {
        val secondInCycle = elapsedSeconds.coerceAtLeast(0) % BREATHING_CYCLE_SECONDS
        return when {
            secondInCycle < BREATHING_PHASE_SECONDS -> "Inhale..."
            secondInCycle < BREATHING_PHASE_SECONDS * 2 -> "Hold..."
            else -> "Exhale..."
        }
    }
}
