package dev.studyhelper.studyhelper.data

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query

@Dao
interface MonitoredAppDao {
    @Query("SELECT packageName FROM monitored_apps")
    fun getAllPackages(): List<String>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun insert(entity: MonitoredAppEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun insertAll(entities: List<MonitoredAppEntity>)

    @Query("DELETE FROM monitored_apps WHERE packageName = :packageName")
    fun deleteByPackage(packageName: String)

    @Query("DELETE FROM monitored_apps")
    fun clearAll()
}

@Dao
interface EngineConfigDao {
    @Query("SELECT * FROM engine_config WHERE id = 1")
    fun get(): EngineConfigEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: EngineConfigEntity)
}

@Dao
interface ProtectionStateDao {
    @Query("SELECT * FROM protection_state WHERE id = 1")
    fun get(): ProtectionStateEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: ProtectionStateEntity)
}

@Dao
interface InvincibleWindowDao {
    @Query("SELECT * FROM invincible_window WHERE id = 1")
    fun get(): InvincibleWindowEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: InvincibleWindowEntity)
}

@Dao
interface PerAppRuleDao {
    @Query("SELECT * FROM per_app_rules WHERE packageName = :packageName")
    fun getByPackage(packageName: String): PerAppRuleEntity?

    @Query("SELECT * FROM per_app_rules")
    fun getAll(): List<PerAppRuleEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: PerAppRuleEntity)
}

@Dao
interface VpnRulesDao {
    @Query("SELECT * FROM vpn_rules WHERE id = 1")
    fun get(): VpnRulesEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: VpnRulesEntity)
}

@Dao
interface VpnAttemptStatDao {
    @Query("SELECT * FROM vpn_attempt_stats WHERE dayKey = :dayKey AND packageName = :packageName")
    fun get(dayKey: String, packageName: String): VpnAttemptStatEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: VpnAttemptStatEntity)

    @Query("SELECT COALESCE(SUM(attemptCount), 0) FROM vpn_attempt_stats WHERE dayKey = :dayKey")
    fun getDayTotalAttempts(dayKey: String): Long

    @Query("SELECT * FROM vpn_attempt_stats WHERE dayKey >= :minDayKey ORDER BY dayKey DESC, attemptCount DESC")
    fun getSince(minDayKey: String): List<VpnAttemptStatEntity>
}

@Dao
interface DailyUsageStateDao {
    @Query("SELECT * FROM daily_usage_state WHERE dayKey = :dayKey")
    fun getAllForDay(dayKey: String): List<DailyUsageStateEntity>

    @Query("SELECT * FROM daily_usage_state WHERE dayKey = :dayKey AND packageName = :packageName")
    fun get(dayKey: String, packageName: String): DailyUsageStateEntity?

    @Query("SELECT * FROM daily_usage_state WHERE dayKey = :dayKey AND sessionStartElapsedMs > 0")
    fun getOpenSessions(dayKey: String): List<DailyUsageStateEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: DailyUsageStateEntity)
}

@Dao
interface DailyLaunchCountDao {
    @Query("SELECT * FROM daily_launch_counts WHERE dayKey = :dayKey AND packageName = :packageName")
    fun get(dayKey: String, packageName: String): DailyLaunchCountEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(entity: DailyLaunchCountEntity)
}

@Dao
interface SessionUndoDao {
    @Query("SELECT * FROM session_undo WHERE sessionKey = :sessionKey ORDER BY id DESC")
    fun getBySession(sessionKey: String): List<SessionUndoEntity>

    @Query("SELECT * FROM session_undo WHERE id = :id")
    fun getById(id: Long): SessionUndoEntity?

    @Insert
    fun insert(entity: SessionUndoEntity): Long

    @Query("DELETE FROM session_undo WHERE id = :id")
    fun deleteById(id: Long)

    @Query("DELETE FROM session_undo WHERE sessionKey != :currentKey")
    fun deleteStale(currentKey: String)
}

@Dao
interface PendingRemovalDao {
    @Query("SELECT * FROM pending_removals ORDER BY id DESC")
    fun getAll(): List<PendingRemovalEntity>

    @Insert
    fun insert(entity: PendingRemovalEntity): Long

    @Query("DELETE FROM pending_removals WHERE id = :id")
    fun deleteById(id: Long)
}

@Dao
interface AuditLogDao {
    @Query("SELECT * FROM audit_logs WHERE kind = :kind ORDER BY id DESC LIMIT :limit")
    fun getByKind(kind: String, limit: Int): List<AuditLogEntity>

    @Insert
    fun insert(entity: AuditLogEntity): Long
}
