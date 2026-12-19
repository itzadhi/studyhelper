package dev.studyhelper.studyhelper.data

import android.os.SystemClock
import dev.studyhelper.studyhelper.vpn.VpnRuleResolver
import java.util.Calendar

data class AntiDoomState(
    val enabled: Boolean,
    val usageMinutes: Int,
    val blockMinutes: Int,
    val cooldownUntilElapsedMs: Long,
    val cooldownPackage: String?,
) {
    fun cooldownRemainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
        if (cooldownUntilElapsedMs <= 0L) return 0L
        return ((cooldownUntilElapsedMs - nowElapsedMs).coerceAtLeast(0L)) / 1000L
    }
}

data class FocusState(
    val durationMinutes: Int,
    val untilElapsedMs: Long,
    val locked: Boolean,
) {
    fun remainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
        if (untilElapsedMs <= 0L) return 0L
        return ((untilElapsedMs - nowElapsedMs).coerceAtLeast(0L)) / 1000L
    }

    fun isActive(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Boolean =
        remainingSeconds(nowElapsedMs) > 0L
}

data class OvernightState(
    val enabled: Boolean,
    val startHour: Int,
    val startMinute: Int,
    val endHour: Int,
    val endMinute: Int,
    val nightStreak: Int,
    val lastStreakDate: String,
) {
    fun startTotalMinutes(): Int = startHour * 60 + startMinute

    fun endTotalMinutes(): Int = endHour * 60 + endMinute

    fun isCurrentlyBlocking(cal: Calendar = Calendar.getInstance()): Boolean {
        if (!enabled) return false
        val minuteOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        return VpnRuleResolver.isMinuteInSchedule(
            minuteOfDay = minuteOfDay,
            startMinute = startTotalMinutes(),
            endMinute = endTotalMinutes(),
        )
    }

    fun remainingSecondsUntilWake(cal: Calendar = Calendar.getInstance()): Long {
        if (!isCurrentlyBlocking(cal)) return 0L
        val nowSec = cal.get(Calendar.HOUR_OF_DAY) * 3600L +
            cal.get(Calendar.MINUTE) * 60L +
            cal.get(Calendar.SECOND)
        val endSec = endTotalMinutes() * 60L
        val diff = ((endSec - nowSec) % 86400L + 86400L) % 86400L
        return if (diff == 0L) 86400L else diff
    }
}

data class VpnAttemptStatRecord(
    val dayKey: String,
    val packageName: String,
    val attemptCount: Long,
    val blockedSeconds: Long,
)
