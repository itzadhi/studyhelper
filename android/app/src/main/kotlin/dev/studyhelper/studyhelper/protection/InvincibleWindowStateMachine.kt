package dev.studyhelper.studyhelper.protection

import java.time.Instant
import java.time.ZoneId
import java.time.ZonedDateTime
import java.util.Locale

data class InvincibleWindowConfig(
    val enabled: Boolean = false,
    val windowStartMinute: Int = 21 * 60, // 21:00
    val timezoneId: String = ZoneId.systemDefault().id,
    val pendingStartMinute: Int = -1,
    val pendingEffectiveTrustedMs: Long = 0L,
    val notifyOnOpen: Boolean = true,
)

data class InvincibleWindowStatus(
    val config: InvincibleWindowConfig,
    val isOpen: Boolean,
    val remainingSeconds: Long,
    val opensAtLabel: String,
    val timezoneMismatch: Boolean,
)

/**
 * Pure state machine & trusted-clock evaluator for Mindful-style 10-minute
 * daily Invincible Window. Zero Android framework dependencies for JVM testing.
 */
object InvincibleWindowStateMachine {

    const val WINDOW_DURATION_MINUTES = 10
    const val CHANGE_DELAY_MS = 24L * 3_600_000L
    const val ALLOW_BLOCK_NOW_OUTSIDE_WINDOW = true
    const val LOCK_IN_PHRASE = "LOCK IN"

    fun evaluate(
        config: InvincibleWindowConfig,
        nowWallMs: Long,
        trustedElapsedMs: Long,
        deviceZoneId: String,
    ): InvincibleWindowStatus {
        val effectiveConfig = if (config.pendingStartMinute in 0..1439 &&
            config.pendingEffectiveTrustedMs > 0L &&
            trustedElapsedMs >= config.pendingEffectiveTrustedMs
        ) {
            config.copy(
                windowStartMinute = config.pendingStartMinute,
                pendingStartMinute = -1,
                pendingEffectiveTrustedMs = 0L,
            )
        } else {
            config
        }

        val storedZone = runCatching { ZoneId.of(effectiveConfig.timezoneId) }
            .getOrElse { ZoneId.systemDefault() }
        val zdt = ZonedDateTime.ofInstant(Instant.ofEpochMilli(nowWallMs), storedZone)
        val minuteOfDay = zdt.hour * 60 + zdt.minute
        val secondOfMinute = zdt.second

        if (!effectiveConfig.enabled) {
            return InvincibleWindowStatus(
                config = effectiveConfig,
                isOpen = true,
                remainingSeconds = 0L,
                opensAtLabel = formatMinute(effectiveConfig.windowStartMinute),
                timezoneMismatch = false,
            )
        }

        val elapsedIntoWindowMin =
            ((minuteOfDay - effectiveConfig.windowStartMinute) % 1440 + 1440) % 1440
        val isOpen = elapsedIntoWindowMin < WINDOW_DURATION_MINUTES
        val remainingSeconds = if (isOpen) {
            ((WINDOW_DURATION_MINUTES - elapsedIntoWindowMin) * 60L - secondOfMinute)
                .coerceAtLeast(1L)
        } else {
            0L
        }

        return InvincibleWindowStatus(
            config = effectiveConfig,
            isOpen = isOpen,
            remainingSeconds = remainingSeconds,
            opensAtLabel = formatMinute(effectiveConfig.windowStartMinute),
            timezoneMismatch = effectiveConfig.timezoneId != deviceZoneId,
        )
    }

    fun formatMinute(minuteOfDay: Int): String {
        val clamped = ((minuteOfDay % 1440) + 1440) % 1440
        val h24 = clamped / 60
        val m = clamped % 60
        val period = if (h24 >= 12) "PM" else "AM"
        val h12 = if (h24 % 12 == 0) 12 else h24 % 12
        return String.format(Locale.US, "%d:%02d %s", h12, m, period)
    }
}
