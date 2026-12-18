package dev.studyhelper.studyhelper.vpn

/**
 * Pure Kotlin resolver for the effective set of packages routed through the
 * local Blackhole VPN. Contains zero Android framework dependencies so it can
 * be exhaustively unit-tested on the JVM.
 */
object VpnRuleResolver {

    val SYSTEM_ESSENTIAL_PACKAGES = setOf(
        "com.android.systemui",
        "com.android.captiveportallogin",
        "com.google.android.captiveportallogin",
        "com.android.networkstack",
        "com.google.android.networkstack",
        "com.android.phone",
        "com.android.server.telecom",
    )

    fun resolveBlockedPackages(
        config: VpnRuleConfig,
        monitoredPackages: Set<String>,
        whitelistPackages: Set<String>,
        usageLimitActive: Boolean,
        overnightActive: Boolean,
        focusActive: Boolean,
        minuteOfDay: Int,
        ownPackageName: String,
    ): Set<String> {
        val blocked = LinkedHashSet<String>()

        if (config.quickBlockEnabled) {
            blocked.addAll(config.blockedPackages)
        }

        for (group in config.groups) {
            if (!group.enabled || !group.cutInternet) continue
            if (!group.scheduleEnabled ||
                isMinuteInSchedule(minuteOfDay, group.startMinute, group.endMinute)
            ) {
                blocked.addAll(group.packages)
            }
        }

        if (config.blockOnUsageLimit && usageLimitActive) {
            blocked.addAll(monitoredPackages)
        }

        if (config.blockOnOvernight && overnightActive) {
            blocked.addAll(monitoredPackages)
            blocked.addAll(config.blockedPackages)
        }

        if (config.blockOnFocus && focusActive) {
            blocked.addAll(monitoredPackages)
            blocked.addAll(config.blockedPackages)
        }

        blocked.remove(ownPackageName)
        blocked.removeAll(whitelistPackages)
        blocked.removeAll(SYSTEM_ESSENTIAL_PACKAGES)
        return blocked
    }

    fun isMinuteInSchedule(
        minuteOfDay: Int,
        startMinute: Int,
        endMinute: Int,
    ): Boolean {
        val now = ((minuteOfDay % 1440) + 1440) % 1440
        val start = ((startMinute % 1440) + 1440) % 1440
        val end = ((endMinute % 1440) + 1440) % 1440
        return if (start == end) {
            true
        } else if (start < end) {
            now in start until end
        } else {
            now >= start || now < end
        }
    }
}
