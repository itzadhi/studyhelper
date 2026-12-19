package dev.studyhelper.studyhelper.data

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "monitored_apps")
data class MonitoredAppEntity(
    @PrimaryKey
    val packageName: String,
    val addedAtMs: Long,
)

@Entity(tableName = "engine_config")
data class EngineConfigEntity(
    @PrimaryKey
    val id: Int = 1,
    val antiDoomEnabled: Boolean = false,
    val usageMinutes: Int = 15,
    val blockMinutes: Int = 5,
    val cooldownUntilElapsedMs: Long = 0L,
    val cooldownPackage: String? = null,
    val focusDurationMinutes: Int = 25,
    val focusUntilElapsedMs: Long = 0L,
    val focusLocked: Boolean = false,
    val overnightEnabled: Boolean = false,
    val overnightStartMin: Int = 22 * 60,
    val overnightEndMin: Int = 7 * 60,
    val nightStreak: Int = 0,
    val lastStreakDate: String = "",
)

@Entity(tableName = "protection_state")
data class ProtectionStateEntity(
    @PrimaryKey
    val id: Int = 1,
    val status: Int = 0,
    val requestStartTrustedMs: Long = 0L,
    val unlockWindowStartTrustedMs: Long = 0L,
    val trustedElapsedMs: Long = 0L,
    val lastCheckpointElapsedMs: Long = 0L,
    val lastCheckpointWallMs: Long = 0L,
    val lastBootCount: Int = 0,
    val sawTimeChange: Boolean = false,
)

@Entity(tableName = "invincible_window")
data class InvincibleWindowEntity(
    @PrimaryKey
    val id: Int = 1,
    val enabled: Boolean = false,
    val windowStartMinute: Int = 21 * 60,
    val timezoneId: String = "UTC",
    val pendingStartMinute: Int = -1,
    val pendingEffectiveTrustedMs: Long = 0L,
    val notifyOnOpen: Boolean = true,
)

@Entity(tableName = "per_app_rules")
data class PerAppRuleEntity(
    @PrimaryKey
    val packageName: String,
    val dailyTimerMinutes: Int = 0,
    val launchLimit: Int = 0,
    val activeStartMinute: Int = -1,
    val activeEndMinute: Int = -1,
    val reminderStyle: Int = 0,
    val internetBlocked: Boolean = false,
    val groupId: String? = null,
)

@Entity(tableName = "vpn_rules")
data class VpnRulesEntity(
    @PrimaryKey
    val id: Int = 1,
    val rulesJson: String,
    val hmacTag: String,
)

@Entity(
    tableName = "vpn_attempt_stats",
    primaryKeys = ["dayKey", "packageName"],
)
data class VpnAttemptStatEntity(
    val dayKey: String,
    val packageName: String,
    val attemptCount: Long = 0L,
    val blockedSeconds: Long = 0L,
)

@Entity(
    tableName = "daily_usage_state",
    primaryKeys = ["dayKey", "packageName"],
)
data class DailyUsageStateEntity(
    val dayKey: String,
    val packageName: String,
    val usedMs: Long = 0L,
    val lastHeartbeatElapsedMs: Long = 0L,
    val sessionStartElapsedMs: Long = 0L,
)

@Entity(
    tableName = "daily_launch_counts",
    primaryKeys = ["dayKey", "packageName"],
)
data class DailyLaunchCountEntity(
    val dayKey: String,
    val packageName: String,
    val launchCount: Int = 0,
)

@Entity(tableName = "session_undo")
data class SessionUndoEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0L,
    val sessionKey: String,
    val label: String,
    val undoType: String,
    val payloadJson: String,
    val createdAtMs: Long,
)

@Entity(tableName = "pending_removals")
data class PendingRemovalEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0L,
    val targetType: String,
    val targetId: String,
    val label: String,
    val maturedTrustedMs: Long,
    val createdAtMs: Long,
)

@Entity(tableName = "audit_logs")
data class AuditLogEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0L,
    val kind: String,
    val message: String,
    val createdAtMs: Long,
)
