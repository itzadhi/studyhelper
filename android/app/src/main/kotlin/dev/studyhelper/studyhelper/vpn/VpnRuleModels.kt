package dev.studyhelper.studyhelper.vpn

import dev.studyhelper.studyhelper.protection.ProtectionStatus

data class VpnGroupRule(
    val id: String,
    val name: String,
    val packages: Set<String>,
    val enabled: Boolean,
    val scheduleEnabled: Boolean,
    val startMinute: Int,
    val endMinute: Int,
    val dailyLimitMinutes: Int = 0,
    val daysMask: Int = 0b1111111,
    val cutInternet: Boolean = true,
)

data class VpnRuleConfig(
    val quickBlockEnabled: Boolean = true,
    val blockedPackages: Set<String> = emptySet(),
    val groups: List<VpnGroupRule> = emptyList(),
    val blockOnUsageLimit: Boolean = false,
    val blockOnOvernight: Boolean = false,
    val blockOnFocus: Boolean = false,
    val editWindowUntilElapsedMs: Long = 0L,
)

data class VpnSharedUidWarning(
    val sharedUid: String,
    val packages: List<String>,
)

/**
 * Policy governing rule changes:
 * - Tightening (adding blocked apps/groups, enabling triggers/quick-block, or
 *   extending a schedule) is allowed anytime.
 * - Loosening (removing blocked apps/groups or disabling triggers) is only
 *   allowed during an Edit Window or when Protection is UNPROTECTED / UNLOCK_WINDOW.
 */
object VpnChangePolicy {

    fun isEditWindowOpen(
        nowElapsedMs: Long,
        protectionStatus: ProtectionStatus,
        config: VpnRuleConfig,
    ): Boolean {
        if (protectionStatus == ProtectionStatus.UNPROTECTED ||
            protectionStatus == ProtectionStatus.UNLOCK_WINDOW
        ) {
            return true
        }
        return config.editWindowUntilElapsedMs > nowElapsedMs
    }

    fun isLoosening(oldConfig: VpnRuleConfig, newConfig: VpnRuleConfig): Boolean {
        if (oldConfig.quickBlockEnabled && !newConfig.quickBlockEnabled) return true
        if (oldConfig.blockOnUsageLimit && !newConfig.blockOnUsageLimit) return true
        if (oldConfig.blockOnOvernight && !newConfig.blockOnOvernight) return true
        if (oldConfig.blockOnFocus && !newConfig.blockOnFocus) return true

        // Removing any individually blocked package is loosening.
        if (!newConfig.blockedPackages.containsAll(oldConfig.blockedPackages)) return true

        // Disabling or removing an enabled group, or removing packages from it, is loosening.
        val newGroupsById = newConfig.groups.associateBy { it.id }
        for (oldGroup in oldConfig.groups) {
            if (!oldGroup.enabled) continue
            val updated = newGroupsById[oldGroup.id] ?: return true
            if (!updated.enabled) return true
            if (!updated.packages.containsAll(oldGroup.packages)) return true
            if (oldGroup.scheduleEnabled && !updated.scheduleEnabled) {
                // Turning off schedule makes a group always-on (tightening), not loosening.
                continue
            }
            if (!oldGroup.scheduleEnabled && updated.scheduleEnabled) {
                // Restricting an always-on group to a schedule is loosening.
                return true
            }
        }
        return false
    }

    fun canApply(
        oldConfig: VpnRuleConfig,
        newConfig: VpnRuleConfig,
        nowElapsedMs: Long,
        protectionStatus: ProtectionStatus,
    ): Boolean {
        if (!isLoosening(oldConfig, newConfig)) return true
        return isEditWindowOpen(nowElapsedMs, protectionStatus, oldConfig)
    }
}
