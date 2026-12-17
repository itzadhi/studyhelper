package dev.studyhelper.studyhelper.ui

import kotlin.random.Random

object QuotesRepository {
    private val quotes = listOf(
        "\"Starve your distractions, feed your goals.\"",
        "\"Five minutes of calm beats an hour of mindless scrolling.\"",
        "\"You don't need to check everything right now. Protect your peace.\"",
        "\"Discipline is choosing between what you want now and what you want most.\"",
        "\"Almost everything will work again if you unplug it for a few minutes—including you.\"",
        "\"Your attention is your most valuable currency. Spend it deliberately.\"",
        "\"Small, quiet study sessions compound into extraordinary results.\"",
        "\"Breathe in focus. Exhale the noise.\"",
        "\"The feed will still be there tomorrow. Your present moment won't.\"",
        "\"Control your scroll, not algorithms.\"",
    )

    fun randomQuote(): String = quotes[Random.nextInt(quotes.size)]
}
