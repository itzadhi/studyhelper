package dev.studyhelper.studyhelper.ui

import kotlin.random.Random

/**
 * Anti-shame supportive study quotes for native block screens.
 * Warm notebook-margin voice — zero guilt or punishing language.
 */
object QuotesRepository {
    private val quotes = listOf(
        "\"One quiet page at a time still builds the whole chapter.\"",
        "\"Resting your attention for five minutes is not falling behind.\"",
        "\"Your desk buddy Pip is holding this app so your mind can breathe.\"",
        "\"Progress doesn't require perfection—just coming back gently.\"",
        "\"Almost everything works better after a short pause, including focus.\"",
        "\"You chose this boundary to protect your peace and study energy.\"",
        "\"Small, calm study sprints add up faster than rushed multitasking.\"",
        "\"Breathe in clarity. Let the noisy feed wait.\"",
        "\"The feed will still be there later; your present study block won't.\"",
        "\"Kind boundaries beat willpower every single time.\"",
    )

    fun randomQuote(): String = quotes[Random.nextInt(quotes.size)]
}
