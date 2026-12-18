package dev.studyhelper.studyhelper.protection

import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import dev.studyhelper.studyhelper.vpn.VpnRuleConfig

enum class StrictnessDelta {
    TIGHTEN,
    SAME,
    LOOSEN,
}

enum class ReminderStyle(val raw: Int) {
    TOAST(0),
    NOTIFICATION(1),
    OFF(2);

    companion object {
        fun ofRaw(raw: Int): ReminderStyle =
            entries.firstOrNull { it.raw == raw } ?: TOAST
    }
}

data class PerAppRule(
    val packageName: String,
    val dailyTimerMinutes: Int = 0, // 0 = unlimited
    val launchLimit: Int = 0, // 0 = unlimited
    val activeStartMinute: Int = -1, // -1 = always allowed
    val activeEndMinute: Int = -1,
    val reminderStyle: ReminderStyle = ReminderStyle.TOAST, // preference only
    val internetBlocked: Boolean = false,
    val groupId: String? = null,
) {
    fun hasActivePeriod(): Boolean = activeStartMinute in 0..1439 && activeEndMinute in 0..1439
}

data class GroupRuleFull(
    val id: String,
    val name: String,
    val packages: Set<String>,
    val enabled: Boolean = true,
    val dailyLimitMinutes: Int = 0, // 0 = no combined limit
    val scheduleEnabled: Boolean = false,
    val startMinute: Int = 22 * 60,
    val endMinute: Int = 7 * 60,
    val daysMask: Int = 0b1111111, // bit 0 = Mon .. bit 6 = Sun
    val cutInternet: Boolean = true,
)

/**
 * Pure strictness classifier for the one-way ratchet policy.
 * Any `LOOSEN` classification is rejected by `ConfigGate` (except same-session
 * undo or a matured 30-day removal request when `ALLOW_DELAYED_REMOVAL` is true).
 */
object StrictnessPolicy {

    const val ALLOW_DELAYED_REMOVAL = true

    fun classifyLimit(oldLimit: Int, newLimit: Int): StrictnessDelta {
        if (oldLimit == newLimit) return StrictnessDelta.SAME
        if (oldLimit == 0 && newLimit > 0) return StrictnessDelta.TIGHTEN
        if (oldLimit > 0 && newLimit == 0) return StrictnessDelta.LOOSEN
        return if (newLimit < oldLimit) StrictnessDelta.TIGHTEN else StrictnessDelta.LOOSEN
    }

    fun classifyBooleanRestriction(oldEnabled: Boolean, newEnabled: Boolean): StrictnessDelta {
        if (oldEnabled == newEnabled) return StrictnessDelta.SAME
        return if (!oldEnabled && newEnabled) StrictnessDelta.TIGHTEN else StrictnessDelta.LOOSEN
    }

    fun classifySetAddition(oldSet: Set<String>, newSet: Set<String>): StrictnessDelta {
        if (oldSet == newSet) return StrictnessDelta.SAME
        return if (newSet.containsAll(oldSet)) StrictnessDelta.TIGHTEN else StrictnessDelta.LOOSEN
    }

    fun classifyActivePeriod(
        oldStart: Int,
        oldEnd: Int,
        newStart: Int,
        newEnd: Int,
    ): StrictnessDelta {
        val oldSet = oldStart in 0..1439 && oldEnd in 0..1439
        val newSet = newStart in 0..1439 && newEnd in 0..1439
        if (!oldSet && !newSet) return StrictnessDelta.SAME
        if (!oldSet && newSet) return StrictnessDelta.TIGHTEN
        if (oldSet && !newSet) return StrictnessDelta.LOOSEN
        if (oldStart == newStart && oldEnd == newEnd) return StrictnessDelta.SAME

        val oldAllowed = minuteSet(oldStart, oldEnd)
        val newAllowed = minuteSet(newStart, newEnd)
        return if (oldAllowed.containsAll(newAllowed)) {
            StrictnessDelta.TIGHTEN
        } else {
            StrictnessDelta.LOOSEN
        }
    }

    fun classifyBlockedSchedule(
        oldEnabled: Boolean,
        oldStart: Int,
        oldEnd: Int,
        oldDaysMask: Int,
        newEnabled: Boolean,
        newStart: Int,
        newEnd: Int,
        newDaysMask: Int,
    ): StrictnessDelta {
        if (!oldEnabled && !newEnabled) return StrictnessDelta.SAME
        if (!oldEnabled && newEnabled) return StrictnessDelta.TIGHTEN
        if (oldEnabled && !newEnabled) return StrictnessDelta.LOOSEN
        if (oldStart == newStart && oldEnd == newEnd && oldDaysMask == newDaysMask) {
            return StrictnessDelta.SAME
        }
        // Day mask must be a superset (no day removed)
        if ((oldDaysMask and newDaysMask) != oldDaysMask) return StrictnessDelta.LOOSEN
        val oldBlocked = minuteSet(oldStart, oldEnd)
        val newBlocked = minuteSet(newStart, newEnd)
        return if (newBlocked.containsAll(oldBlocked)) {
            StrictnessDelta.TIGHTEN
        } else {
            StrictnessDelta.LOOSEN
        }
    }

    fun classifyPerAppRule(oldRule: PerAppRule, newRule: PerAppRule): StrictnessDelta {
        val deltas = listOf(
            classifyLimit(oldRule.dailyTimerMinutes, newRule.dailyTimerMinutes),
            classifyLimit(oldRule.launchLimit, newRule.launchLimit),
            classifyActivePeriod(
                oldRule.activeStartMinute,
                oldRule.activeEndMinute,
                newRule.activeStartMinute,
                newRule.activeEndMinute,
            ),
            classifyBooleanRestriction(oldRule.internetBlocked, newRule.internetBlocked),
            when {
                oldRule.groupId == newRule.groupId -> StrictnessDelta.SAME
                oldRule.groupId == null && newRule.groupId != null -> StrictnessDelta.TIGHTEN
                else -> StrictnessDelta.LOOSEN
            },
        )
        return combine(deltas)
    }

    fun classifyGroupRule(oldGroup: GroupRuleFull?, newGroup: GroupRuleFull?): StrictnessDelta {
        if (oldGroup == null && newGroup == null) return StrictnessDelta.SAME
        if (oldGroup == null && newGroup != null) return StrictnessDelta.TIGHTEN
        if (oldGroup != null && newGroup == null) return StrictnessDelta.LOOSEN
        val o = oldGroup!!
        val n = newGroup!!
        val deltas = listOf(
            classifyBooleanRestriction(o.enabled, n.enabled),
            classifySetAddition(o.packages, n.packages),
            classifyLimit(o.dailyLimitMinutes, n.dailyLimitMinutes),
            classifyBlockedSchedule(
                o.scheduleEnabled,
                o.startMinute,
                o.endMinute,
                o.daysMask,
                n.scheduleEnabled,
                n.startMinute,
                n.endMinute,
                n.daysMask,
            ),
            classifyBooleanRestriction(o.cutInternet, n.cutInternet),
        )
        return combine(deltas)
    }

    fun classifyVpnConfig(oldConfig: VpnRuleConfig, newConfig: VpnRuleConfig): StrictnessDelta {
        val deltas = mutableListOf(
            classifyBooleanRestriction(oldConfig.quickBlockEnabled, newConfig.quickBlockEnabled),
            classifySetAddition(oldConfig.blockedPackages, newConfig.blockedPackages),
            classifyBooleanRestriction(oldConfig.blockOnUsageLimit, newConfig.blockOnUsageLimit),
            classifyBooleanRestriction(oldConfig.blockOnOvernight, newConfig.blockOnOvernight),
            classifyBooleanRestriction(oldConfig.blockOnFocus, newConfig.blockOnFocus),
        )
        val newById = newConfig.groups.associateBy { it.id }
        for (oldG in oldConfig.groups) {
            val newG = newById[oldG.id]
            deltas.add(
                classifyGroupRule(
                    oldG.toFull(),
                    newG?.toFull(),
                ),
            )
        }
        val oldIds = oldConfig.groups.map { it.id }.toSet()
        for (newG in newConfig.groups) {
            if (!oldIds.contains(newG.id)) {
                deltas.add(StrictnessDelta.TIGHTEN)
            }
        }
        return combine(deltas)
    }

    fun classifyAntiDoom(
        oldEnabled: Boolean,
        oldUsageMin: Int,
        oldBlockMin: Int,
        oldReelEnabled: Boolean,
        oldMaxReels: Int,
        newEnabled: Boolean,
        newUsageMin: Int,
        newBlockMin: Int,
        newReelEnabled: Boolean,
        newMaxReels: Int,
    ): StrictnessDelta {
        val deltas = mutableListOf(
            classifyBooleanRestriction(oldEnabled, newEnabled),
            classifyBooleanRestriction(oldReelEnabled, newReelEnabled),
        )
        if (oldEnabled && newEnabled) {
            deltas.add(
                when {
                    newUsageMin < oldUsageMin -> StrictnessDelta.TIGHTEN
                    newUsageMin > oldUsageMin -> StrictnessDelta.LOOSEN
                    else -> StrictnessDelta.SAME
                },
            )
            deltas.add(
                when {
                    newBlockMin > oldBlockMin -> StrictnessDelta.TIGHTEN
                    newBlockMin < oldBlockMin -> StrictnessDelta.LOOSEN
                    else -> StrictnessDelta.SAME
                },
            )
            if (oldReelEnabled && newReelEnabled) {
                deltas.add(
                    when {
                        newMaxReels < oldMaxReels -> StrictnessDelta.TIGHTEN
                        newMaxReels > oldMaxReels -> StrictnessDelta.LOOSEN
                        else -> StrictnessDelta.SAME
                    },
                )
            }
        }
        return combine(deltas)
    }

    fun combine(deltas: List<StrictnessDelta>): StrictnessDelta {
        if (deltas.any { it == StrictnessDelta.LOOSEN }) return StrictnessDelta.LOOSEN
        if (deltas.any { it == StrictnessDelta.TIGHTEN }) return StrictnessDelta.TIGHTEN
        return StrictnessDelta.SAME
    }

    private fun VpnGroupRule.toFull(): GroupRuleFull = GroupRuleFull(
        id = id,
        name = name,
        packages = packages,
        enabled = enabled,
        dailyLimitMinutes = dailyLimitMinutes,
        scheduleEnabled = scheduleEnabled,
        startMinute = startMinute,
        endMinute = endMinute,
        daysMask = daysMask,
        cutInternet = cutInternet,
    )

    private fun minuteSet(startMin: Int, endMin: Int): Set<Int> {
        val s = ((startMin % 1440) + 1440) % 1440
        val e = ((endMin % 1440) + 1440) % 1440
        if (s == e) return (0 until 1440).toSet()
        val out = HashSet<Int>()
        var cur = s
        while (cur != e) {
            out.add(cur)
            cur = (cur + 1) % 1440
        }
        return out
    }
}
