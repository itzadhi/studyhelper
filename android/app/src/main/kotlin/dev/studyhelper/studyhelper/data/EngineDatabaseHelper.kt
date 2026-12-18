package dev.studyhelper.studyhelper.data

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.os.SystemClock
import dev.studyhelper.studyhelper.protection.InvincibleWindowConfig
import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import dev.studyhelper.studyhelper.vpn.VpnRuleConfig
import dev.studyhelper.studyhelper.vpn.VpnRulesIntegrity
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/**
 * Lightweight native SQLite store for the Kotlin engine so monitoring/blocking
 * state survives UI process death and reboots without needing Flutter running.
 */
class EngineDatabaseHelper(context: Context) : SQLiteOpenHelper(
    context.applicationContext,
    DATABASE_NAME,
    null,
    DATABASE_VERSION,
) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_MONITORED_APPS (
                package_name TEXT PRIMARY KEY,
                added_at INTEGER NOT NULL
            )
            """.trimIndent(),
        )
        createEngineStateTable(db)
        createProtectionTables(db)
        createEnhancedTables(db)
        createVpnTables(db)
        createInvincibleWindowTable(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        if (oldVersion < 2) {
            createEngineStateTable(db)
        }
        if (oldVersion < 3) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN focus_until_elapsed_ms INTEGER NOT NULL DEFAULT 0",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN focus_duration_minutes INTEGER NOT NULL DEFAULT 25",
            )
        }
        if (oldVersion < 4) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN overnight_enabled INTEGER NOT NULL DEFAULT 0",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN overnight_start_min INTEGER NOT NULL DEFAULT 1320",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN overnight_end_min INTEGER NOT NULL DEFAULT 420",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN night_streak INTEGER NOT NULL DEFAULT 0",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN last_streak_date TEXT NOT NULL DEFAULT ''",
            )
        }
        if (oldVersion < 5) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN focus_locked INTEGER NOT NULL DEFAULT 0",
            )
        }
        if (oldVersion < 6) {
            createProtectionTables(db)
        }
        if (oldVersion < 7) {
            createEnhancedTables(db)
        }
        if (oldVersion < 8) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN reel_limit_enabled INTEGER NOT NULL DEFAULT 0",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN max_reels INTEGER NOT NULL DEFAULT 10",
            )
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN current_reel_count INTEGER NOT NULL DEFAULT 0",
            )
        }
        if (oldVersion < 9) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN nsfw_block_enabled INTEGER NOT NULL DEFAULT 1",
            )
        }
        if (oldVersion < 10) {
            db.execSQL(
                "ALTER TABLE $TABLE_ENGINE_STATE ADD COLUMN custom_nsfw_patterns TEXT NOT NULL DEFAULT ''",
            )
        }
        if (oldVersion < 11) {
            createVpnTables(db)
        }
        if (oldVersion < 12) {
            createInvincibleWindowTable(db)
        }
    }

    private fun createInvincibleWindowTable(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_INVINCIBLE_WINDOW (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                enabled INTEGER NOT NULL DEFAULT 0,
                window_start_minute INTEGER NOT NULL DEFAULT 1260,
                timezone_id TEXT NOT NULL DEFAULT 'UTC',
                pending_start_minute INTEGER NOT NULL DEFAULT -1,
                pending_effective_trusted_ms INTEGER NOT NULL DEFAULT 0,
                notify_on_open INTEGER NOT NULL DEFAULT 1
            )
            """.trimIndent(),
        )
        db.execSQL("INSERT OR IGNORE INTO $TABLE_INVINCIBLE_WINDOW (id) VALUES (1)")
    }

    private fun createVpnTables(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_VPN_RULES (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                rules_json TEXT NOT NULL DEFAULT '',
                hmac_tag TEXT NOT NULL DEFAULT ''
            )
            """.trimIndent(),
        )
        db.execSQL("INSERT OR IGNORE INTO $TABLE_VPN_RULES (id) VALUES (1)")
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_VPN_ATTEMPT_STATS (
                day_key TEXT NOT NULL,
                package_name TEXT NOT NULL,
                attempt_count INTEGER NOT NULL DEFAULT 0,
                blocked_seconds INTEGER NOT NULL DEFAULT 0,
                PRIMARY KEY (day_key, package_name)
            )
            """.trimIndent(),
        )
    }

    private fun createEnhancedTables(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_ENHANCED_CONFIG (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                session_token TEXT NOT NULL DEFAULT '',
                self_heal_a11y INTEGER NOT NULL DEFAULT 1,
                adb_lockdown INTEGER NOT NULL DEFAULT 1,
                dev_options_guard INTEGER NOT NULL DEFAULT 1,
                appops_keeper INTEGER NOT NULL DEFAULT 1,
                prev_adb_enabled INTEGER NOT NULL DEFAULT 0,
                prev_adb_wifi_enabled INTEGER NOT NULL DEFAULT 0,
                prev_dev_settings_enabled INTEGER NOT NULL DEFAULT 0,
                restore_saved INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent(),
        )
        db.execSQL("INSERT OR IGNORE INTO $TABLE_ENHANCED_CONFIG (id) VALUES (1)")
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_PRIVILEGED_LOGS (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                action TEXT NOT NULL,
                detail TEXT NOT NULL,
                backend TEXT NOT NULL,
                created_at_ms INTEGER NOT NULL
            )
            """.trimIndent(),
        )
    }

    private fun createProtectionTables(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_PROTECTION_STATE (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                status INTEGER NOT NULL DEFAULT 0,
                request_start_trusted_ms INTEGER NOT NULL DEFAULT 0,
                unlock_window_start_trusted_ms INTEGER NOT NULL DEFAULT 0,
                trusted_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                last_checkpoint_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                last_checkpoint_wall_ms INTEGER NOT NULL DEFAULT 0,
                last_boot_count INTEGER NOT NULL DEFAULT 0,
                saw_time_change INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent(),
        )
        db.execSQL("INSERT OR IGNORE INTO $TABLE_PROTECTION_STATE (id) VALUES (1)")

        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_PROTECTION_LOGS (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kind TEXT NOT NULL,
                message TEXT NOT NULL,
                created_at_ms INTEGER NOT NULL
            )
            """.trimIndent(),
        )
    }

    private fun createEngineStateTable(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE IF NOT EXISTS $TABLE_ENGINE_STATE (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                anti_doom_enabled INTEGER NOT NULL DEFAULT 0,
                usage_minutes INTEGER NOT NULL DEFAULT 5,
                block_minutes INTEGER NOT NULL DEFAULT 5,
                cooldown_until_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                cooldown_package TEXT,
                focus_until_elapsed_ms INTEGER NOT NULL DEFAULT 0,
                focus_duration_minutes INTEGER NOT NULL DEFAULT 25,
                focus_locked INTEGER NOT NULL DEFAULT 0,
                overnight_enabled INTEGER NOT NULL DEFAULT 0,
                overnight_start_min INTEGER NOT NULL DEFAULT 1320,
                overnight_end_min INTEGER NOT NULL DEFAULT 420,
                night_streak INTEGER NOT NULL DEFAULT 0,
                last_streak_date TEXT NOT NULL DEFAULT '',
                reel_limit_enabled INTEGER NOT NULL DEFAULT 0,
                max_reels INTEGER NOT NULL DEFAULT 10,
                current_reel_count INTEGER NOT NULL DEFAULT 0,
                nsfw_block_enabled INTEGER NOT NULL DEFAULT 1,
                custom_nsfw_patterns TEXT NOT NULL DEFAULT ''
            )
            """.trimIndent(),
        )
        db.execSQL(
            "INSERT OR IGNORE INTO $TABLE_ENGINE_STATE (id) VALUES (1)",
        )
    }

    fun getMonitoredPackages(): Set<String> {
        val result = linkedSetOf<String>()
        readableDatabase.rawQuery(
            "SELECT package_name FROM $TABLE_MONITORED_APPS ORDER BY added_at ASC",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                result.add(cursor.getString(0))
            }
        }
        return result
    }

    fun setAppMonitored(packageName: String, monitored: Boolean) {
        val db = writableDatabase
        if (monitored) {
            val values = ContentValues().apply {
                put("package_name", packageName)
                put("added_at", System.currentTimeMillis())
            }
            db.insertWithOnConflict(
                TABLE_MONITORED_APPS,
                null,
                values,
                SQLiteDatabase.CONFLICT_REPLACE,
            )
        } else {
            db.delete(TABLE_MONITORED_APPS, "package_name = ?", arrayOf(packageName))
        }
    }

    fun setMonitoredPackages(packages: List<String>) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            db.delete(TABLE_MONITORED_APPS, null, null)
            val now = System.currentTimeMillis()
            for ((index, pkg) in packages.withIndex()) {
                val values = ContentValues().apply {
                    put("package_name", pkg)
                    put("added_at", now + index)
                }
                db.insertWithOnConflict(
                    TABLE_MONITORED_APPS,
                    null,
                    values,
                    SQLiteDatabase.CONFLICT_REPLACE,
                )
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    data class AntiDoomState(
        val enabled: Boolean,
        val usageMinutes: Int,
        val blockMinutes: Int,
        val cooldownUntilElapsedMs: Long,
        val cooldownPackage: String?,
        val reelLimitEnabled: Boolean = false,
        val maxReels: Int = 10,
        val currentReelCount: Int = 0,
    ) {
        fun cooldownRemainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
            val remainingMs = cooldownUntilElapsedMs - nowElapsedMs
            return if (remainingMs > 0L) (remainingMs + 999L) / 1000L else 0L
        }
    }

    fun getAntiDoomState(): AntiDoomState {
        readableDatabase.rawQuery(
            """
            SELECT anti_doom_enabled, usage_minutes, block_minutes,
                   cooldown_until_elapsed_ms, cooldown_package,
                   reel_limit_enabled, max_reels, current_reel_count
            FROM $TABLE_ENGINE_STATE WHERE id = 1
            """.trimIndent(),
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return AntiDoomState(
                    enabled = cursor.getInt(0) == 1,
                    usageMinutes = cursor.getInt(1).coerceAtLeast(1),
                    blockMinutes = cursor.getInt(2).coerceAtLeast(1),
                    cooldownUntilElapsedMs = cursor.getLong(3),
                    cooldownPackage = cursor.getString(4),
                    reelLimitEnabled = cursor.getInt(5) == 1,
                    maxReels = cursor.getInt(6).coerceIn(1, 200),
                    currentReelCount = cursor.getInt(7).coerceAtLeast(0),
                )
            }
        }
        return AntiDoomState(false, 5, 5, 0L, null)
    }

    fun setAntiDoomConfig(
        enabled: Boolean,
        usageMinutes: Int,
        blockMinutes: Int,
        reelLimitEnabled: Boolean = false,
        maxReels: Int = 10,
    ) {
        val values = ContentValues().apply {
            put("anti_doom_enabled", if (enabled) 1 else 0)
            put("usage_minutes", usageMinutes.coerceIn(1, 120))
            put("block_minutes", blockMinutes.coerceIn(1, 120))
            put("reel_limit_enabled", if (reelLimitEnabled) 1 else 0)
            put("max_reels", maxReels.coerceIn(1, 200))
            if (!enabled) {
                put("cooldown_until_elapsed_ms", 0L)
                putNull("cooldown_package")
                put("current_reel_count", 0)
            }
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun setReelCount(count: Int) {
        val values = ContentValues().apply {
            put("current_reel_count", count.coerceAtLeast(0))
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun isNsfwBlockEnabled(): Boolean {
        readableDatabase.rawQuery(
            "SELECT nsfw_block_enabled FROM $TABLE_ENGINE_STATE WHERE id = 1",
            null,
        ).use { c ->
            if (c.moveToFirst()) return c.getInt(0) == 1
        }
        return true
    }

    fun setNsfwBlockEnabled(enabled: Boolean) {
        val values = ContentValues().apply {
            put("nsfw_block_enabled", if (enabled) 1 else 0)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun getCustomNsfwPatterns(): List<String> {
        readableDatabase.rawQuery(
            "SELECT custom_nsfw_patterns FROM $TABLE_ENGINE_STATE WHERE id = 1",
            null,
        ).use { c ->
            if (c.moveToFirst()) {
                val raw = c.getString(0) ?: ""
                return raw.split('\n').map { it.trim() }.filter { it.isNotEmpty() }
            }
        }
        return emptyList()
    }

    fun setCustomNsfwPatterns(patterns: List<String>) {
        val joined = patterns.map { it.trim() }.filter { it.isNotEmpty() }.distinct().joinToString("\n")
        val values = ContentValues().apply {
            put("custom_nsfw_patterns", joined)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun setCooldownUntil(elapsedMs: Long, packageName: String?) {
        val values = ContentValues().apply {
            put("cooldown_until_elapsed_ms", elapsedMs)
            if (packageName != null) {
                put("cooldown_package", packageName)
            } else {
                putNull("cooldown_package")
            }
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    data class FocusState(
        val durationMinutes: Int,
        val focusUntilElapsedMs: Long,
        val locked: Boolean,
    ) {
        fun remainingSeconds(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Long {
            val remainingMs = focusUntilElapsedMs - nowElapsedMs
            return if (remainingMs > 0L) (remainingMs + 999L) / 1000L else 0L
        }

        fun isActive(nowElapsedMs: Long = SystemClock.elapsedRealtime()): Boolean {
            return remainingSeconds(nowElapsedMs) > 0L
        }
    }

    fun getFocusState(): FocusState {
        readableDatabase.rawQuery(
            "SELECT focus_duration_minutes, focus_until_elapsed_ms, focus_locked FROM $TABLE_ENGINE_STATE WHERE id = 1",
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return FocusState(
                    durationMinutes = cursor.getInt(0).coerceAtLeast(1),
                    focusUntilElapsedMs = cursor.getLong(1),
                    locked = cursor.getInt(2) == 1,
                )
            }
        }
        return FocusState(25, 0L, false)
    }

    fun startFocusSession(durationMinutes: Int, locked: Boolean = false) {
        val clamped = durationMinutes.coerceIn(1, 1440)
        val until = SystemClock.elapsedRealtime() + clamped * 60_000L
        val values = ContentValues().apply {
            put("focus_duration_minutes", clamped)
            put("focus_until_elapsed_ms", until)
            put("focus_locked", if (locked) 1 else 0)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun stopFocusSession() {
        val values = ContentValues().apply {
            put("focus_until_elapsed_ms", 0L)
            put("focus_locked", 0)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    data class OvernightState(
        val enabled: Boolean,
        val startMinutesOfDay: Int,
        val endMinutesOfDay: Int,
        val nightStreak: Int,
        val lastStreakDate: String,
    ) {
        val startHour: Int get() = startMinutesOfDay / 60
        val startMinute: Int get() = startMinutesOfDay % 60
        val endHour: Int get() = endMinutesOfDay / 60
        val endMinute: Int get() = endMinutesOfDay % 60

        fun isCurrentlyBlocking(cal: Calendar = Calendar.getInstance()): Boolean {
            if (!enabled) return false
            val nowMin = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
            return if (startMinutesOfDay > endMinutesOfDay) {
                // Wraps past midnight (e.g. 22:00 -> 07:00)
                nowMin >= startMinutesOfDay || nowMin < endMinutesOfDay
            } else if (startMinutesOfDay < endMinutesOfDay) {
                nowMin in startMinutesOfDay until endMinutesOfDay
            } else {
                false
            }
        }

        fun remainingSecondsUntilWake(cal: Calendar = Calendar.getInstance()): Long {
            if (!isCurrentlyBlocking(cal)) return 0L
            val nowSec = cal.get(Calendar.HOUR_OF_DAY) * 3600L +
                cal.get(Calendar.MINUTE) * 60L +
                cal.get(Calendar.SECOND)
            val endSec = endMinutesOfDay * 60L
            return if (endSec > nowSec) {
                endSec - nowSec
            } else {
                (24L * 3600L - nowSec) + endSec
            }
        }
    }

    fun getOvernightState(): OvernightState {
        readableDatabase.rawQuery(
            """
            SELECT overnight_enabled, overnight_start_min, overnight_end_min,
                   night_streak, last_streak_date
            FROM $TABLE_ENGINE_STATE WHERE id = 1
            """.trimIndent(),
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                val state = OvernightState(
                    enabled = cursor.getInt(0) == 1,
                    startMinutesOfDay = cursor.getInt(1),
                    endMinutesOfDay = cursor.getInt(2),
                    nightStreak = cursor.getInt(3),
                    lastStreakDate = cursor.getString(4) ?: "",
                )
                return maybeIncrementNightStreak(state)
            }
        }
        return OvernightState(false, 22 * 60, 7 * 60, 0, "")
    }

    private fun maybeIncrementNightStreak(state: OvernightState): OvernightState {
        if (!state.enabled || state.isCurrentlyBlocking()) return state
        val cal = Calendar.getInstance()
        val nowMin = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        if (nowMin < state.endMinutesOfDay) return state
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)
        if (state.lastStreakDate == today) return state

        val nextStreak = state.nightStreak + 1
        val values = ContentValues().apply {
            put("night_streak", nextStreak)
            put("last_streak_date", today)
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
        return state.copy(nightStreak = nextStreak, lastStreakDate = today)
    }

    fun setOvernightConfig(
        enabled: Boolean,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
    ) {
        val startMin = (startHour.coerceIn(0, 23) * 60) + startMinute.coerceIn(0, 59)
        val endMin = (endHour.coerceIn(0, 23) * 60) + endMinute.coerceIn(0, 59)
        val values = ContentValues().apply {
            put("overnight_enabled", if (enabled) 1 else 0)
            put("overnight_start_min", startMin)
            put("overnight_end_min", endMin)
            if (!enabled) {
                put("night_streak", 0)
            }
        }
        writableDatabase.update(TABLE_ENGINE_STATE, values, "id = 1", null)
    }

    fun getVpnRuleConfig(): VpnRuleConfig {
        readableDatabase.rawQuery(
            "SELECT rules_json FROM $TABLE_VPN_RULES WHERE id = 1",
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                val json = cursor.getString(0) ?: ""
                if (json.isNotBlank()) {
                    return deserializeVpnConfig(json)
                }
            }
        }
        return VpnRuleConfig()
    }

    fun saveVpnRuleConfig(config: VpnRuleConfig) {
        val json = serializeVpnConfig(config)
        val tag = VpnRulesIntegrity.sign(json)
        val values = ContentValues().apply {
            put("rules_json", json)
            put("hmac_tag", tag)
        }
        writableDatabase.update(TABLE_VPN_RULES, values, "id = 1", null)
    }

    fun isVpnRulesIntegrityValid(): Boolean {
        readableDatabase.rawQuery(
            "SELECT rules_json, hmac_tag FROM $TABLE_VPN_RULES WHERE id = 1",
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                val json = cursor.getString(0) ?: ""
                val tag = cursor.getString(1) ?: ""
                if (json.isBlank()) return true
                return VpnRulesIntegrity.verify(json, tag)
            }
        }
        return true
    }

    fun recordVpnBlockedAttempts(
        dayKey: String,
        activePackages: Set<String>,
        attemptsDelta: Long,
        durationDeltaSeconds: Long,
    ) {
        if (activePackages.isEmpty()) return
        if (attemptsDelta <= 0L && durationDeltaSeconds <= 0L) return
        val db = writableDatabase
        db.beginTransaction()
        try {
            for (pkg in activePackages) {
                db.execSQL(
                    """
                    INSERT INTO $TABLE_VPN_ATTEMPT_STATS (day_key, package_name, attempt_count, blocked_seconds)
                    VALUES (?, ?, ?, ?)
                    ON CONFLICT(day_key, package_name) DO UPDATE SET
                        attempt_count = attempt_count + excluded.attempt_count,
                        blocked_seconds = blocked_seconds + excluded.blocked_seconds
                    """.trimIndent(),
                    arrayOf<Any>(dayKey, pkg, attemptsDelta, durationDeltaSeconds),
                )
            }
            db.setTransactionSuccessful()
        } finally {
            db.endTransaction()
        }
    }

    data class VpnDailyAppStat(
        val dayKey: String,
        val packageName: String,
        val attemptCount: Long,
        val blockedSeconds: Long,
    )

    fun getVpnAttemptStats(daysBack: Int = 7): List<VpnDailyAppStat> {
        val cal = Calendar.getInstance()
        cal.add(Calendar.DAY_OF_YEAR, -(daysBack - 1).coerceAtLeast(0))
        val minDay = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)
        val out = ArrayList<VpnDailyAppStat>()
        readableDatabase.rawQuery(
            """
            SELECT day_key, package_name, attempt_count, blocked_seconds
            FROM $TABLE_VPN_ATTEMPT_STATS
            WHERE day_key >= ?
            ORDER BY day_key DESC, attempt_count DESC
            """.trimIndent(),
            arrayOf(minDay),
        ).use { cursor ->
            while (cursor.moveToNext()) {
                out.add(
                    VpnDailyAppStat(
                        dayKey = cursor.getString(0),
                        packageName = cursor.getString(1),
                        attemptCount = cursor.getLong(2),
                        blockedSeconds = cursor.getLong(3),
                    ),
                )
            }
        }
        return out
    }

    fun getTodayVpnBlockedCount(): Long {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)
        readableDatabase.rawQuery(
            "SELECT COALESCE(SUM(attempt_count), 0) FROM $TABLE_VPN_ATTEMPT_STATS WHERE day_key = ?",
            arrayOf(today),
        ).use { cursor ->
            if (cursor.moveToFirst()) return cursor.getLong(0)
        }
        return 0L
    }

    private fun serializeVpnConfig(config: VpnRuleConfig): String {
        val obj = JSONObject()
        obj.put("quickBlockEnabled", config.quickBlockEnabled)
        obj.put("blockedPackages", JSONArray(config.blockedPackages.sorted()))
        obj.put("blockOnUsageLimit", config.blockOnUsageLimit)
        obj.put("blockOnOvernight", config.blockOnOvernight)
        obj.put("blockOnFocus", config.blockOnFocus)
        obj.put("editWindowUntilElapsedMs", config.editWindowUntilElapsedMs)
        val groupsArr = JSONArray()
        for (g in config.groups) {
            val gObj = JSONObject()
            gObj.put("id", g.id)
            gObj.put("name", g.name)
            gObj.put("packages", JSONArray(g.packages.sorted()))
            gObj.put("enabled", g.enabled)
            gObj.put("scheduleEnabled", g.scheduleEnabled)
            gObj.put("startMinute", g.startMinute)
            gObj.put("endMinute", g.endMinute)
            groupsArr.put(gObj)
        }
        obj.put("groups", groupsArr)
        return obj.toString()
    }

    private fun deserializeVpnConfig(json: String): VpnRuleConfig {
        return runCatching {
            val obj = JSONObject(json)
            val pkgsArr = obj.optJSONArray("blockedPackages") ?: JSONArray()
            val pkgs = LinkedHashSet<String>()
            for (i in 0 until pkgsArr.length()) {
                val p = pkgsArr.optString(i)
                if (p.isNotBlank()) pkgs.add(p)
            }
            val groupsArr = obj.optJSONArray("groups") ?: JSONArray()
            val groups = ArrayList<VpnGroupRule>()
            for (i in 0 until groupsArr.length()) {
                val g = groupsArr.optJSONObject(i) ?: continue
                val gPkgsArr = g.optJSONArray("packages") ?: JSONArray()
                val gPkgs = LinkedHashSet<String>()
                for (j in 0 until gPkgsArr.length()) {
                    val p = gPkgsArr.optString(j)
                    if (p.isNotBlank()) gPkgs.add(p)
                }
                groups.add(
                    VpnGroupRule(
                        id = g.optString("id"),
                        name = g.optString("name"),
                        packages = gPkgs,
                        enabled = g.optBoolean("enabled", true),
                        scheduleEnabled = g.optBoolean("scheduleEnabled", false),
                        startMinute = g.optInt("startMinute", 22 * 60),
                        endMinute = g.optInt("endMinute", 7 * 60),
                    ),
                )
            }
            VpnRuleConfig(
                quickBlockEnabled = obj.optBoolean("quickBlockEnabled", true),
                blockedPackages = pkgs,
                groups = groups,
                blockOnUsageLimit = obj.optBoolean("blockOnUsageLimit", false),
                blockOnOvernight = obj.optBoolean("blockOnOvernight", false),
                blockOnFocus = obj.optBoolean("blockOnFocus", false),
                editWindowUntilElapsedMs = obj.optLong("editWindowUntilElapsedMs", 0L),
            )
        }.getOrDefault(VpnRuleConfig())
    }

    companion object {
        private const val DATABASE_NAME = "studyhelper_engine.db"
        private const val DATABASE_VERSION = 12
        private const val TABLE_MONITORED_APPS = "monitored_apps"
        private const val TABLE_ENGINE_STATE = "engine_state"
        private const val TABLE_PROTECTION_STATE = "protection_state"
        private const val TABLE_PROTECTION_LOGS = "protection_logs"
        private const val TABLE_ENHANCED_CONFIG = "enhanced_config"
        private const val TABLE_PRIVILEGED_LOGS = "privileged_logs"
        private const val TABLE_VPN_RULES = "vpn_rules"
        private const val TABLE_VPN_ATTEMPT_STATS = "vpn_attempt_stats"
        private const val TABLE_INVINCIBLE_WINDOW = "invincible_window"
    }

    fun getInvincibleWindowConfig(): InvincibleWindowConfig {
        readableDatabase.rawQuery(
            """
            SELECT enabled, window_start_minute, timezone_id,
                   pending_start_minute, pending_effective_trusted_ms, notify_on_open
            FROM $TABLE_INVINCIBLE_WINDOW WHERE id = 1
            """.trimIndent(),
            null,
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return InvincibleWindowConfig(
                    enabled = cursor.getInt(0) == 1,
                    windowStartMinute = cursor.getInt(1),
                    timezoneId = cursor.getString(2)?.takeIf { it.isNotBlank() }
                        ?: java.time.ZoneId.systemDefault().id,
                    pendingStartMinute = cursor.getInt(3),
                    pendingEffectiveTrustedMs = cursor.getLong(4),
                    notifyOnOpen = cursor.getInt(5) == 1,
                )
            }
        }
        return InvincibleWindowConfig()
    }

    fun saveInvincibleWindowConfig(config: InvincibleWindowConfig) {
        val values = ContentValues().apply {
            put("enabled", if (config.enabled) 1 else 0)
            put("window_start_minute", config.windowStartMinute.coerceIn(0, 1439))
            put("timezone_id", config.timezoneId)
            put("pending_start_minute", config.pendingStartMinute)
            put("pending_effective_trusted_ms", config.pendingEffectiveTrustedMs)
            put("notify_on_open", if (config.notifyOnOpen) 1 else 0)
        }
        writableDatabase.update(TABLE_INVINCIBLE_WINDOW, values, "id = 1", null)
    }
}
