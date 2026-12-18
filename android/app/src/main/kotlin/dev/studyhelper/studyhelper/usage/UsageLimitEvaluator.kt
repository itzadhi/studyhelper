package dev.studyhelper.studyhelper.usage

import dev.studyhelper.studyhelper.protection.PerAppRule
import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import dev.studyhelper.studyhelper.vpn.VpnRuleResolver

enum class LimitDecisionKind {
    ALLOWED,
    LAUNCH_LIMIT,
    ACTIVE_PERIOD,
    GROUP_SCHEDULE,
    DAILY_TIMER,
    GROUP_LIMIT,
}

data class LimitDecision(
    val kind: LimitDecisionKind,
    val badgeLabel: String,
    val subtitle: String,
    val blockedGroupName: String? = null,
    val nextEnforcementDelayMs: Long? = null,
) {
    val isBlocked: Boolean get() = kind != LimitDecisionKind.ALLOWED
}

data class DailyUsageCounter(
    val dayKey: String,
    val packageName: String,
    val usedMs: Long = 0L,
    val lastHeartbeatElapsedMs: Long = 0L,
)

/**
 * Pure Kotlin usage-limit & session-counter evaluator (no Android dependencies).
 *
 * Separates runtime counters (`DailyUsageCounter`) from configuration (`PerAppRule`,
 * `VpnGroupRule`) so counters are never blocked by `ConfigGate` or `InvincibleWindow`.
 */
object UsageLimitEvaluator {

    const val MAX_HEARTBEAT_RECOVERY_MS = 60_000L

    fun accumulateDelta(
        counter: DailyUsageCounter,
        currentDayKey: String,
        deltaMs: Long,
        heartbeatElapsedMs: Long,
        isInteractive: Boolean,
    ): DailyUsageCounter {
        val base = if (counter.dayKey == currentDayKey) {
            counter
        } else {
            DailyUsageCounter(dayKey = currentDayKey, packageName = counter.packageName)
        }
        if (!isInteractive || deltaMs <= 0L) {
            return base.copy(lastHeartbeatElapsedMs = heartbeatElapsedMs)
        }
        return base.copy(
            usedMs = base.usedMs + deltaMs,
            lastHeartbeatElapsedMs = heartbeatElapsedMs,
        )
    }

    /**
     * Recovers an open session after a process crash/restart using the persisted
     * `lastHeartbeatElapsedMs`, capped to `MAX_HEARTBEAT_RECOVERY_MS`.
     */
    fun recoverOpenSession(
        counter: DailyUsageCounter,
        currentDayKey: String,
        sessionStartElapsedMs: Long,
    ): DailyUsageCounter {
        if (counter.dayKey != currentDayKey) {
            return DailyUsageCounter(dayKey = currentDayKey, packageName = counter.packageName)
        }
        if (sessionStartElapsedMs <= 0L || counter.lastHeartbeatElapsedMs <= sessionStartElapsedMs) {
            return counter
        }
        val delta = (counter.lastHeartbeatElapsedMs - sessionStartElapsedMs)
            .coerceIn(0L, MAX_HEARTBEAT_RECOVERY_MS)
        return counter.copy(usedMs = counter.usedMs + delta)
    }

    fun reconcileUsedMs(persistedUsedMs: Long, usageEventsUsedMs: Long): Long {
        return maxOf(persistedUsedMs.coerceAtLeast(0L), usageEventsUsedMs.coerceAtLeast(0L))
    }

    fun evaluate(
        pkg: String,
        appName: String,
        perApp: PerAppRule,
        matchingGroups: List<VpnGroupRule>,
        usedMsByPkg: Map<String, Long>,
        launchCount: Int,
        minuteOfDay: Int,
    ): LimitDecision {
        if (perApp.launchLimit > 0 && launchCount > perApp.launchLimit) {
            return LimitDecision(
                kind = LimitDecisionKind.LAUNCH_LIMIT,
                badgeLabel = "LAUNCH LIMIT REACHED",
                subtitle = "$appName reached ${perApp.launchLimit} opens today.",
            )
        }

        if (perApp.hasActivePeriod() &&
            !VpnRuleResolver.isMinuteInSchedule(
                minuteOfDay,
                perApp.activeStartMinute,
                perApp.activeEndMinute,
            )
        ) {
            return LimitDecision(
                kind = LimitDecisionKind.ACTIVE_PERIOD,
                badgeLabel = "OUTSIDE ACTIVE PERIOD",
                subtitle = "$appName is paused outside its allowed hours.",
            )
        }

        val scheduledGroup = matchingGroups.firstOrNull {
            it.enabled &&
                it.scheduleEnabled &&
                VpnRuleResolver.isMinuteInSchedule(minuteOfDay, it.startMinute, it.endMinute)
        }
        if (scheduledGroup != null) {
            return LimitDecision(
                kind = LimitDecisionKind.GROUP_SCHEDULE,
                badgeLabel = "GROUP SCHEDULE",
                subtitle = "$appName is paused by ${scheduledGroup.name}.",
                blockedGroupName = scheduledGroup.name,
            )
        }

        val appUsedMs = usedMsByPkg[pkg] ?: 0L
        var minRemainingMs: Long? = null

        if (perApp.dailyTimerMinutes > 0) {
            val limitMs = perApp.dailyTimerMinutes * 60_000L
            if (appUsedMs >= limitMs) {
                return LimitDecision(
                    kind = LimitDecisionKind.DAILY_TIMER,
                    badgeLabel = "DAILY TIMER REACHED",
                    subtitle = "$appName reached its ${perApp.dailyTimerMinutes}m daily limit.",
                )
            }
            val rem = (limitMs - appUsedMs).coerceAtLeast(1L)
            minRemainingMs = minRemainingMs?.let { minOf(it, rem) } ?: rem
        }

        for (g in matchingGroups) {
            if (!g.enabled || g.dailyLimitMinutes <= 0) continue
            val groupLimitMs = g.dailyLimitMinutes * 60_000L
            val groupUsedMs = g.packages.sumOf { p -> usedMsByPkg[p] ?: 0L }
            if (groupUsedMs >= groupLimitMs) {
                return LimitDecision(
                    kind = LimitDecisionKind.GROUP_LIMIT,
                    badgeLabel = "GROUP LIMIT REACHED",
                    subtitle = "${g.name} reached its ${g.dailyLimitMinutes}m combined daily limit.",
                    blockedGroupName = g.name,
                )
            }
            val rem = (groupLimitMs - groupUsedMs).coerceAtLeast(1L)
            minRemainingMs = minRemainingMs?.let { minOf(it, rem) } ?: rem
        }

        return LimitDecision(
            kind = LimitDecisionKind.ALLOWED,
            badgeLabel = "ALLOWED",
            subtitle = "Within limits",
            nextEnforcementDelayMs = minRemainingMs,
        )
    }
}
