package dev.studyhelper.studyhelper.data

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase

@Database(
    entities = [
        MonitoredAppEntity::class,
        EngineConfigEntity::class,
        ProtectionStateEntity::class,
        InvincibleWindowEntity::class,
        PerAppRuleEntity::class,
        VpnRulesEntity::class,
        VpnAttemptStatEntity::class,
        DailyUsageStateEntity::class,
        DailyLaunchCountEntity::class,
        SessionUndoEntity::class,
        PendingRemovalEntity::class,
        AuditLogEntity::class,
    ],
    version = 1,
    exportSchema = false,
)
abstract class EngineDatabase : RoomDatabase() {
    abstract fun monitoredAppDao(): MonitoredAppDao
    abstract fun engineConfigDao(): EngineConfigDao
    abstract fun protectionStateDao(): ProtectionStateDao
    abstract fun invincibleWindowDao(): InvincibleWindowDao
    abstract fun perAppRuleDao(): PerAppRuleDao
    abstract fun vpnRulesDao(): VpnRulesDao
    abstract fun vpnAttemptStatDao(): VpnAttemptStatDao
    abstract fun dailyUsageStateDao(): DailyUsageStateDao
    abstract fun dailyLaunchCountDao(): DailyLaunchCountDao
    abstract fun sessionUndoDao(): SessionUndoDao
    abstract fun pendingRemovalDao(): PendingRemovalDao
    abstract fun auditLogDao(): AuditLogDao

    companion object {
        private const val DB_NAME = "studyhelper_v2_engine.db"

        @Volatile
        private var instance: EngineDatabase? = null

        fun getInstance(context: Context): EngineDatabase {
            return instance ?: synchronized(this) {
                instance ?: Room.databaseBuilder(
                    context.applicationContext,
                    EngineDatabase::class.java,
                    DB_NAME,
                )
                    .allowMainThreadQueries()
                    .build()
                    .also { instance = it }
            }
        }
    }
}
