package dev.studyhelper.studyhelper.data

import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import dev.studyhelper.studyhelper.bridge.FocusDifficulty
import dev.studyhelper.studyhelper.bridge.WaitingRoomConfig
import dev.studyhelper.studyhelper.protection.InvincibleWindowConfig
import dev.studyhelper.studyhelper.protection.PerAppRule
import dev.studyhelper.studyhelper.protection.ProtectionRecord
import dev.studyhelper.studyhelper.protection.ProtectionStatus
import dev.studyhelper.studyhelper.protection.ReminderStyle
import dev.studyhelper.studyhelper.protection.RuleIntegrityManager
import dev.studyhelper.studyhelper.protection.TrustedClockSnapshot
import dev.studyhelper.studyhelper.ui.WaitingRoomChallenge
import dev.studyhelper.studyhelper.usage.DailyUsageCounter
import dev.studyhelper.studyhelper.usage.UsageLimitEvaluator
import dev.studyhelper.studyhelper.vpn.VpnGroupRule
import dev.studyhelper.studyhelper.vpn.VpnRuleConfig
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/**
 * Room-backed storage facade for StudyHelper's native blocking, usage-limit,
 * protection, and local VPN engine.
 */
class EngineStore private constructor(
    private val db: EngineDatabase,
    private val prefs: SharedPreferences,
    private val ruleIntegrity: RuleIntegrityManager = RuleIntegrityManager(),
) {

    fun todayDayKey(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

    private fun dayKeyOffset(daysOffset: Int): String {
        val cal = Calendar.getInstance()
        cal.add(Calendar.DAY_OF_YEAR, daysOffset)
        return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)
    }

    // --- Monitored Packages ---

    fun getMonitoredPackages(): Set<String> =
        db.monitoredAppDao().getAllPackages().toSet()

    fun setAppMonitored(packageName: String, monitored: Boolean) {
        if (monitored) {
            db.monitoredAppDao().insert(
                MonitoredAppEntity(packageName = packageName, addedAtMs = System.currentTimeMillis()),
            )
        } else {
            db.monitoredAppDao().deleteByPackage(packageName)
        }
    }

    fun setMonitoredPackages(packages: List<String>) {
        db.runInTransaction {
            db.monitoredAppDao().clearAll()
            val now = System.currentTimeMillis()
            val rows = packages.distinct().map {
                MonitoredAppEntity(packageName = it, addedAtMs = now)
            }
            if (rows.isNotEmpty()) {
                db.monitoredAppDao().insertAll(rows)
            }
        }
    }

    // --- Engine Config (Anti-Doom, Focus, Overnight) ---

    private fun getOrDefaultConfig(): EngineConfigEntity =
        db.engineConfigDao().get() ?: EngineConfigEntity()

    fun getAntiDoomState(): AntiDoomState {
        val cfg = getOrDefaultConfig()
        return AntiDoomState(
            enabled = cfg.antiDoomEnabled,
            usageMinutes = cfg.usageMinutes,
            blockMinutes = cfg.blockMinutes,
            cooldownUntilElapsedMs = cfg.cooldownUntilElapsedMs,
            cooldownPackage = cfg.cooldownPackage,
        )
    }

    fun setAntiDoomConfig(enabled: Boolean, usageMinutes: Int, blockMinutes: Int) {
        val cur = getOrDefaultConfig()
        db.engineConfigDao().upsert(
            cur.copy(
                antiDoomEnabled = enabled,
                usageMinutes = usageMinutes.coerceIn(1, 240),
                blockMinutes = blockMinutes.coerceIn(1, 240),
            ),
        )
    }

    fun setCooldownUntil(untilElapsedMs: Long, packageName: String?) {
        val cur = getOrDefaultConfig()
        db.engineConfigDao().upsert(
            cur.copy(
                cooldownUntilElapsedMs = untilElapsedMs,
                cooldownPackage = packageName,
            ),
        )
    }

    fun getFocusState(): FocusState {
        val cfg = getOrDefaultConfig()
        return FocusState(
            durationMinutes = cfg.focusDurationMinutes,
            untilElapsedMs = cfg.focusUntilElapsedMs,
            locked = cfg.focusLocked,
        )
    }

    fun startFocusSession(
        durationMinutes: Int,
        locked: Boolean,
        difficulty: FocusDifficulty = FocusDifficulty.EASY,
    ) {
        val mins = durationMinutes.coerceIn(1, 720)
        val until = SystemClock.elapsedRealtime() + mins * 60_000L
        val effectiveLocked = locked || difficulty == FocusDifficulty.HARD
        val cur = getOrDefaultConfig()
        db.engineConfigDao().upsert(
            cur.copy(
                focusDurationMinutes = mins,
                focusUntilElapsedMs = until,
                focusLocked = effectiveLocked,
            ),
        )
        prefs.edit()
            .putInt(KEY_FOCUS_DIFFICULTY, difficulty.raw)
            .apply()
    }

    fun getFocusDifficulty(): FocusDifficulty {
        val raw = prefs.getInt(KEY_FOCUS_DIFFICULTY, FocusDifficulty.EASY.raw)
        return FocusDifficulty.ofRaw(raw) ?: FocusDifficulty.EASY
    }

    fun getWaitingRoomConfig(): WaitingRoomConfig {
        return WaitingRoomConfig(
            mindfulBreathingEnabled = prefs.getBoolean(KEY_WR_MINDFUL_BREATHING, true),
            brainGameEnabled = prefs.getBoolean(KEY_WR_BRAIN_GAME, false),
            pauseSeconds = prefs.getLong(KEY_WR_PAUSE_SECONDS, DEFAULT_PAUSE_SECONDS),
        )
    }

    fun setWaitingRoomConfig(config: WaitingRoomConfig) {
        prefs.edit()
            .putBoolean(KEY_WR_MINDFUL_BREATHING, config.mindfulBreathingEnabled)
            .putBoolean(KEY_WR_BRAIN_GAME, config.brainGameEnabled)
            .putLong(KEY_WR_PAUSE_SECONDS, config.pauseSeconds.coerceIn(0L, 300L))
            .apply()
    }

    fun nextIncreasingDelaySeconds(): Int {
        val today = todayDayKey()
        val storedDay = prefs.getString(KEY_FOCUS_BREAK_DAY, "") ?: ""
        val currentAttempts = if (storedDay == today) {
            prefs.getInt(KEY_FOCUS_BREAK_ATTEMPTS, 0)
        } else {
            0
        }
        val nextAttempts = currentAttempts + 1
        prefs.edit()
            .putString(KEY_FOCUS_BREAK_DAY, today)
            .putInt(KEY_FOCUS_BREAK_ATTEMPTS, nextAttempts)
            .apply()
        return WaitingRoomChallenge.increasingDelaySeconds(nextAttempts)
    }

    fun stopFocusSession() {
        val cur = getOrDefaultConfig()
        db.engineConfigDao().upsert(
            cur.copy(
                focusUntilElapsedMs = 0L,
                focusLocked = false,
            ),
        )
    }

    fun getOvernightState(): OvernightState {
        var cfg = getOrDefaultConfig()
        val today = todayDayKey()
        if (cfg.overnightEnabled && cfg.lastStreakDate != today) {
            val cal = Calendar.getInstance()
            val minuteOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
            val blocking = dev.studyhelper.studyhelper.vpn.VpnRuleResolver.isMinuteInSchedule(
                minuteOfDay,
                cfg.overnightStartMin,
                cfg.overnightEndMin,
            )
            if (blocking || cfg.lastStreakDate.isNotEmpty()) {
                val nextStreak = if (cfg.lastStreakDate.isEmpty()) cfg.nightStreak else cfg.nightStreak + 1
                cfg = cfg.copy(nightStreak = nextStreak, lastStreakDate = today)
                db.engineConfigDao().upsert(cfg)
            }
        }
        return OvernightState(
            enabled = cfg.overnightEnabled,
            startHour = cfg.overnightStartMin / 60,
            startMinute = cfg.overnightStartMin % 60,
            endHour = cfg.overnightEndMin / 60,
            endMinute = cfg.overnightEndMin % 60,
            nightStreak = cfg.nightStreak,
            lastStreakDate = cfg.lastStreakDate,
        )
    }

    fun setOvernightConfig(
        enabled: Boolean,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
    ) {
        val cur = getOrDefaultConfig()
        val startMin = startHour.coerceIn(0, 23) * 60 + startMinute.coerceIn(0, 59)
        val endMin = endHour.coerceIn(0, 23) * 60 + endMinute.coerceIn(0, 59)
        db.engineConfigDao().upsert(
            cur.copy(
                overnightEnabled = enabled,
                overnightStartMin = startMin,
                overnightEndMin = endMin,
                lastStreakDate = if (enabled && cur.lastStreakDate.isEmpty()) todayDayKey() else cur.lastStreakDate,
            ),
        )
    }

    // --- Protection State & Audit Logs ---

    fun getProtectionRaw(): Pair<ProtectionRecord, TrustedClockSnapshot>? {
        val e = db.protectionStateDao().get() ?: return null
        val rec = ProtectionRecord(
            status = ProtectionStatus.ofRaw(e.status),
            requestStartTrustedMs = e.requestStartTrustedMs,
            unlockWindowStartTrustedMs = e.unlockWindowStartTrustedMs,
        )
        val snap = TrustedClockSnapshot(
            trustedElapsedMs = e.trustedElapsedMs,
            lastCheckpointElapsedMs = e.lastCheckpointElapsedMs,
            lastCheckpointWallMs = e.lastCheckpointWallMs,
            lastBootCount = e.lastBootCount,
            sawTimeChangeBroadcast = e.sawTimeChange,
        )
        return Pair(rec, snap)
    }

    fun saveProtectionRaw(rec: ProtectionRecord, snap: TrustedClockSnapshot) {
        db.protectionStateDao().upsert(
            ProtectionStateEntity(
                id = 1,
                status = rec.status.raw,
                requestStartTrustedMs = rec.requestStartTrustedMs,
                unlockWindowStartTrustedMs = rec.unlockWindowStartTrustedMs,
                trustedElapsedMs = snap.trustedElapsedMs,
                lastCheckpointElapsedMs = snap.lastCheckpointElapsedMs,
                lastCheckpointWallMs = snap.lastCheckpointWallMs,
                lastBootCount = snap.lastBootCount,
                sawTimeChange = snap.sawTimeChangeBroadcast,
            ),
        )
    }

    fun appendAuditLog(kind: String, message: String) {
        db.auditLogDao().insert(
            AuditLogEntity(
                kind = kind,
                message = message,
                createdAtMs = System.currentTimeMillis(),
            ),
        )
    }

    fun getAuditLogs(kind: String, limit: Int = 25): List<AuditLogEntity> =
        db.auditLogDao().getByKind(kind, limit)

    // --- Invincible Window ---

    fun getInvincibleWindowConfig(): InvincibleWindowConfig {
        val e = db.invincibleWindowDao().get() ?: return InvincibleWindowConfig()
        return InvincibleWindowConfig(
            enabled = e.enabled,
            windowStartMinute = e.windowStartMinute,
            timezoneId = e.timezoneId,
            pendingStartMinute = e.pendingStartMinute,
            pendingEffectiveTrustedMs = e.pendingEffectiveTrustedMs,
            notifyOnOpen = e.notifyOnOpen,
        )
    }

    fun saveInvincibleWindowConfig(config: InvincibleWindowConfig) {
        db.invincibleWindowDao().upsert(
            InvincibleWindowEntity(
                id = 1,
                enabled = config.enabled,
                windowStartMinute = config.windowStartMinute,
                timezoneId = config.timezoneId,
                pendingStartMinute = config.pendingStartMinute,
                pendingEffectiveTrustedMs = config.pendingEffectiveTrustedMs,
                notifyOnOpen = config.notifyOnOpen,
            ),
        )
    }

    // --- Per-App Rules ---

    fun getPerAppRule(packageName: String): PerAppRule {
        val e = db.perAppRuleDao().getByPackage(packageName)
            ?: return PerAppRule(packageName = packageName)
        return PerAppRule(
            packageName = e.packageName,
            dailyTimerMinutes = e.dailyTimerMinutes,
            launchLimit = e.launchLimit,
            activeStartMinute = e.activeStartMinute,
            activeEndMinute = e.activeEndMinute,
            reminderStyle = ReminderStyle.ofRaw(e.reminderStyle),
            internetBlocked = e.internetBlocked,
            groupId = e.groupId,
        )
    }

    fun getAllPerAppRules(): List<PerAppRule> =
        db.perAppRuleDao().getAll().map { e ->
            PerAppRule(
                packageName = e.packageName,
                dailyTimerMinutes = e.dailyTimerMinutes,
                launchLimit = e.launchLimit,
                activeStartMinute = e.activeStartMinute,
                activeEndMinute = e.activeEndMinute,
                reminderStyle = ReminderStyle.ofRaw(e.reminderStyle),
                internetBlocked = e.internetBlocked,
                groupId = e.groupId,
            )
        }

    fun savePerAppRule(rule: PerAppRule) {
        db.perAppRuleDao().upsert(
            PerAppRuleEntity(
                packageName = rule.packageName,
                dailyTimerMinutes = rule.dailyTimerMinutes,
                launchLimit = rule.launchLimit,
                activeStartMinute = rule.activeStartMinute,
                activeEndMinute = rule.activeEndMinute,
                reminderStyle = rule.reminderStyle.raw,
                internetBlocked = rule.internetBlocked,
                groupId = rule.groupId,
            ),
        )
    }

    // --- VPN Rules & HMAC Integrity ---

    fun getVpnRuleConfig(): VpnRuleConfig {
        val row = db.vpnRulesDao().get() ?: return VpnRuleConfig()
        return parseVpnRuleConfigJson(row.rulesJson)
    }

    fun saveVpnRuleConfig(config: VpnRuleConfig) {
        val json = serializeVpnRuleConfig(config)
        val tag = ruleIntegrity.sign(json)
        db.vpnRulesDao().upsert(VpnRulesEntity(id = 1, rulesJson = json, hmacTag = tag))
    }

    fun isVpnRulesIntegrityValid(): Boolean {
        val row = db.vpnRulesDao().get() ?: return true
        return ruleIntegrity.verify(row.rulesJson, row.hmacTag)
    }

    fun recordVpnBlockedAttempts(
        dayKey: String,
        packages: Set<String>,
        attempts: Long,
        deltaSec: Long,
    ) {
        if (packages.isEmpty() || attempts <= 0L) return
        db.runInTransaction {
            for (pkg in packages) {
                val cur = db.vpnAttemptStatDao().get(dayKey, pkg)
                db.vpnAttemptStatDao().upsert(
                    VpnAttemptStatEntity(
                        dayKey = dayKey,
                        packageName = pkg,
                        attemptCount = (cur?.attemptCount ?: 0L) + attempts,
                        blockedSeconds = (cur?.blockedSeconds ?: 0L) + deltaSec,
                    ),
                )
            }
        }
    }

    fun getTodayVpnBlockedCount(): Long =
        db.vpnAttemptStatDao().getDayTotalAttempts(todayDayKey())

    fun getVpnAttemptStats(days: Int = 7): List<VpnAttemptStatRecord> {
        val minDayKey = dayKeyOffset(-(days.coerceAtLeast(1) - 1))
        return db.vpnAttemptStatDao().getSince(minDayKey).map {
            VpnAttemptStatRecord(
                dayKey = it.dayKey,
                packageName = it.packageName,
                attemptCount = it.attemptCount,
                blockedSeconds = it.blockedSeconds,
            )
        }
    }

    // --- Daily Usage & Launch Counters ---

    fun getAllTodayUsageMs(dayKey: String = todayDayKey()): Map<String, Long> =
        db.dailyUsageStateDao().getAllForDay(dayKey).associate { it.packageName to it.usedMs }

    fun getDailyUsageMs(packageName: String, dayKey: String = todayDayKey()): Long =
        db.dailyUsageStateDao().get(dayKey, packageName)?.usedMs ?: 0L

    fun addDailyUsageMs(
        packageName: String,
        deltaMs: Long,
        heartbeatElapsedMs: Long,
        dayKey: String = todayDayKey(),
    ) {
        if (deltaMs <= 0L) return
        val cur = db.dailyUsageStateDao().get(dayKey, packageName)
        db.dailyUsageStateDao().upsert(
            DailyUsageStateEntity(
                dayKey = dayKey,
                packageName = packageName,
                usedMs = (cur?.usedMs ?: 0L) + deltaMs,
                lastHeartbeatElapsedMs = heartbeatElapsedMs,
                sessionStartElapsedMs = 0L,
            ),
        )
    }

    fun markOpenSessionHeartbeat(
        packageName: String,
        sessionStartElapsedMs: Long,
        heartbeatElapsedMs: Long,
        dayKey: String = todayDayKey(),
    ) {
        val cur = db.dailyUsageStateDao().get(dayKey, packageName)
        db.dailyUsageStateDao().upsert(
            DailyUsageStateEntity(
                dayKey = dayKey,
                packageName = packageName,
                usedMs = cur?.usedMs ?: 0L,
                lastHeartbeatElapsedMs = heartbeatElapsedMs,
                sessionStartElapsedMs = sessionStartElapsedMs,
            ),
        )
    }

    fun recoverOpenUsageSessions() {
        val dayKey = todayDayKey()
        val openRows = db.dailyUsageStateDao().getOpenSessions(dayKey)
        for (row in openRows) {
            val recovered = UsageLimitEvaluator.recoverOpenSession(
                counter = DailyUsageCounter(
                    dayKey = row.dayKey,
                    packageName = row.packageName,
                    usedMs = row.usedMs,
                    lastHeartbeatElapsedMs = row.lastHeartbeatElapsedMs,
                ),
                currentDayKey = dayKey,
                sessionStartElapsedMs = row.sessionStartElapsedMs,
            )
            db.dailyUsageStateDao().upsert(
                row.copy(
                    usedMs = recovered.usedMs,
                    sessionStartElapsedMs = 0L,
                ),
            )
        }
    }

    fun getDailyLaunchCount(packageName: String, dayKey: String = todayDayKey()): Int =
        db.dailyLaunchCountDao().get(dayKey, packageName)?.launchCount ?: 0

    fun incrementDailyLaunch(packageName: String, dayKey: String = todayDayKey()): Int {
        val next = getDailyLaunchCount(packageName, dayKey) + 1
        db.dailyLaunchCountDao().upsert(
            DailyLaunchCountEntity(
                dayKey = dayKey,
                packageName = packageName,
                launchCount = next,
            ),
        )
        return next
    }

    // --- Session Undo & Pending Removals ---

    fun addSessionUndo(
        sessionKey: String,
        label: String,
        undoType: String,
        payloadJson: String,
    ): Long {
        return db.sessionUndoDao().insert(
            SessionUndoEntity(
                sessionKey = sessionKey,
                label = label,
                undoType = undoType,
                payloadJson = payloadJson,
                createdAtMs = System.currentTimeMillis(),
            ),
        )
    }

    fun getSessionUndos(sessionKey: String): List<SessionUndoEntity> =
        db.sessionUndoDao().getBySession(sessionKey)

    fun deleteSessionUndo(id: Long) =
        db.sessionUndoDao().deleteById(id)

    fun clearStaleSessionUndos(currentKey: String) =
        db.sessionUndoDao().deleteStale(currentKey)

    fun getPendingRemovals(): List<PendingRemovalEntity> =
        db.pendingRemovalDao().getAll()

    fun addPendingRemoval(
        targetType: String,
        targetId: String,
        label: String,
        maturedTrustedMs: Long,
    ): Long {
        return db.pendingRemovalDao().insert(
            PendingRemovalEntity(
                targetType = targetType,
                targetId = targetId,
                label = label,
                maturedTrustedMs = maturedTrustedMs,
                createdAtMs = System.currentTimeMillis(),
            ),
        )
    }

    fun deletePendingRemoval(id: Long) =
        db.pendingRemovalDao().deleteById(id)

    // --- VPN Rule JSON Serialization ---

    private fun serializeVpnRuleConfig(config: VpnRuleConfig): String {
        val groupsArr = JSONArray()
        for (g in config.groups.sortedBy { it.id }) {
            val pkgsArr = JSONArray()
            for (p in g.packages.sorted()) pkgsArr.put(p)
            groupsArr.put(
                JSONObject().apply {
                    put("id", g.id)
                    put("name", g.name)
                    put("packages", pkgsArr)
                    put("enabled", g.enabled)
                    put("scheduleEnabled", g.scheduleEnabled)
                    put("startMinute", g.startMinute)
                    put("endMinute", g.endMinute)
                    put("dailyLimitMinutes", g.dailyLimitMinutes)
                    put("daysMask", g.daysMask)
                    put("cutInternet", g.cutInternet)
                },
            )
        }
        val blockedArr = JSONArray()
        for (p in config.blockedPackages.sorted()) blockedArr.put(p)

        return JSONObject().apply {
            put("quickBlockEnabled", config.quickBlockEnabled)
            put("blockedPackages", blockedArr)
            put("groups", groupsArr)
            put("blockOnUsageLimit", config.blockOnUsageLimit)
            put("blockOnOvernight", config.blockOnOvernight)
            put("blockOnFocus", config.blockOnFocus)
            put("editWindowUntilElapsedMs", config.editWindowUntilElapsedMs)
        }.toString()
    }

    private fun parseVpnRuleConfigJson(json: String): VpnRuleConfig {
        return runCatching {
            val obj = JSONObject(json)
            val blockedArr = obj.optJSONArray("blockedPackages") ?: JSONArray()
            val blocked = LinkedHashSet<String>()
            for (i in 0 until blockedArr.length()) {
                val p = blockedArr.optString(i)
                if (p.isNotBlank()) blocked.add(p)
            }
            val groupsArr = obj.optJSONArray("groups") ?: JSONArray()
            val groups = ArrayList<VpnGroupRule>(groupsArr.length())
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
                        dailyLimitMinutes = g.optInt("dailyLimitMinutes", 0),
                        daysMask = g.optInt("daysMask", 0b1111111),
                        cutInternet = g.optBoolean("cutInternet", true),
                    ),
                )
            }
            VpnRuleConfig(
                quickBlockEnabled = obj.optBoolean("quickBlockEnabled", true),
                blockedPackages = blocked,
                groups = groups,
                blockOnUsageLimit = obj.optBoolean("blockOnUsageLimit", true),
                blockOnOvernight = obj.optBoolean("blockOnOvernight", false),
                blockOnFocus = obj.optBoolean("blockOnFocus", false),
                editWindowUntilElapsedMs = obj.optLong("editWindowUntilElapsedMs", 0L),
            )
        }.getOrDefault(VpnRuleConfig())
    }

    companion object {
        private const val PREFS_NAME = "studyhelper_engine_prefs"
        private const val KEY_FOCUS_DIFFICULTY = "focus_difficulty"
        private const val KEY_FOCUS_BREAK_DAY = "focus_break_attempts_day"
        private const val KEY_FOCUS_BREAK_ATTEMPTS = "focus_break_attempts_count"
        private const val KEY_WR_MINDFUL_BREATHING = "wr_mindful_breathing"
        private const val KEY_WR_BRAIN_GAME = "wr_brain_game"
        private const val KEY_WR_PAUSE_SECONDS = "wr_pause_seconds"
        private const val DEFAULT_PAUSE_SECONDS = 12L

        @Volatile
        private var instance: EngineStore? = null

        fun getInstance(context: Context): EngineStore {
            return instance ?: synchronized(this) {
                val appCtx = context.applicationContext
                instance ?: EngineStore(
                    db = EngineDatabase.getInstance(appCtx),
                    prefs = appCtx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE),
                ).also {
                    instance = it
                }
            }
        }
    }
}
