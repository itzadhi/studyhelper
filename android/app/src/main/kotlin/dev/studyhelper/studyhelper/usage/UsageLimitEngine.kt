package dev.studyhelper.studyhelper.usage

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import java.util.Calendar
import java.util.concurrent.ConcurrentHashMap

data class UsageDiagnosticEntry(
    val packageName: String,
    val usedMsToday: Long,
    val limitMs: Long,
    val dataSource: String,
    val launchCount: Int,
    val launchLimit: Int,
    val nextEnforcementMs: Long,
    val lastDecision: String,
    val lastReason: String,
)

/**
 * Stateful Android coordinator for per-app & group usage limits.
 *
 * Tracks live interactive foreground sessions, persists increments to SQLite,
 * reconciles with UsageEvents, and schedules exact AlarmManager enforcement.
 */
class UsageLimitEngine(
    private val context: Context,
    private val dbHelper: EngineDatabaseHelper,
) {
    private val usageTracker = UsageTracker(context)
    private val activeStartByPkg = ConcurrentHashMap<String, Long>()
    private var cachedEventsMs: Map<String, Long> = emptyMap()
    private var lastEventsQueryElapsedMs: Long = 0L

    private val diagnosticsByPkg = ConcurrentHashMap<String, UsageDiagnosticEntry>()
    @Volatile
    var lastEventsSummary: String = "none"
        private set

    init {
        dbHelper.recoverOpenUsageSessions()
    }

    fun isInteractive(): Boolean {
        val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return true
        return pm.isInteractive
    }

    fun onForegroundChanged(visiblePkgs: Set<String>, nowElapsedMs: Long) {
        val interactive = isInteractive()
        val dayKey = dbHelper.todayDayKey()

        // Flush & close packages that are no longer visible.
        val toClose = activeStartByPkg.keys.filter { !visiblePkgs.contains(it) || !interactive }
        for (pkg in toClose) {
            val startedAt = activeStartByPkg.remove(pkg) ?: continue
            if (interactive && nowElapsedMs > startedAt) {
                val delta = (nowElapsedMs - startedAt).coerceAtMost(MAX_FLUSH_SLICE_MS)
                dbHelper.addDailyUsageMs(pkg, delta, nowElapsedMs, dayKey)
            }
        }

        if (!interactive) return

        // Start tracking newly visible packages (each visible package counted once).
        for (pkg in visiblePkgs) {
            if (!activeStartByPkg.containsKey(pkg)) {
                activeStartByPkg[pkg] = nowElapsedMs
                dbHelper.markOpenSessionHeartbeat(pkg, nowElapsedMs, nowElapsedMs, dayKey)
            }
        }
        lastEventsSummary = "fg=${visiblePkgs.joinToString(",")} @${nowElapsedMs}"
    }

    fun onScreenOff(nowElapsedMs: Long) {
        val dayKey = dbHelper.todayDayKey()
        for ((pkg, startedAt) in activeStartByPkg.entries.toList()) {
            activeStartByPkg.remove(pkg)
            if (nowElapsedMs > startedAt) {
                val delta = (nowElapsedMs - startedAt).coerceAtMost(MAX_FLUSH_SLICE_MS)
                dbHelper.addDailyUsageMs(pkg, delta, nowElapsedMs, dayKey)
            }
        }
        cancelExactEnforcement()
        lastEventsSummary = "screen_off @$nowElapsedMs"
    }

    fun flushActiveHeartbeat(nowElapsedMs: Long) {
        if (!isInteractive()) {
            onScreenOff(nowElapsedMs)
            return
        }
        val dayKey = dbHelper.todayDayKey()
        for ((pkg, startedAt) in activeStartByPkg.entries.toList()) {
            if (nowElapsedMs > startedAt) {
                val delta = (nowElapsedMs - startedAt).coerceAtMost(MAX_FLUSH_SLICE_MS)
                dbHelper.addDailyUsageMs(pkg, delta, nowElapsedMs, dayKey)
                activeStartByPkg[pkg] = nowElapsedMs
                dbHelper.markOpenSessionHeartbeat(pkg, nowElapsedMs, nowElapsedMs, dayKey)
            }
        }
    }

    fun getEffectiveUsedMsMap(nowElapsedMs: Long, forceEventsRefresh: Boolean = false): Map<String, Long> {
        val dayKey = dbHelper.todayDayKey()
        val persisted = dbHelper.getAllTodayUsageMs(dayKey)
        if (forceEventsRefresh || nowElapsedMs - lastEventsQueryElapsedMs >= EVENTS_CACHE_TTL_MS) {
            cachedEventsMs = runCatching { usageTracker.computeTodayPerPackageMs() }.getOrDefault(emptyMap())
            lastEventsQueryElapsedMs = nowElapsedMs
        }

        val allPkgs = (persisted.keys + cachedEventsMs.keys + activeStartByPkg.keys).toSet()
        val result = HashMap<String, Long>(allPkgs.size)
        val interactive = isInteractive()
        for (pkg in allPkgs) {
            val base = UsageLimitEvaluator.reconcileUsedMs(
                persisted[pkg] ?: 0L,
                cachedEventsMs[pkg] ?: 0L,
            )
            val liveDelta = if (interactive) {
                val start = activeStartByPkg[pkg]
                if (start != null && nowElapsedMs > start) {
                    (nowElapsedMs - start).coerceAtMost(MAX_FLUSH_SLICE_MS)
                } else {
                    0L
                }
            } else {
                0L
            }
            result[pkg] = base + liveDelta
        }
        return result
    }

    fun evaluatePackage(
        pkg: String,
        appName: String,
        nowElapsedMs: Long,
        launchCount: Int,
        forceEventsRefresh: Boolean = false,
    ): LimitDecision {
        val perApp = dbHelper.getPerAppRule(pkg)
        val vpnCfg = dbHelper.getVpnRuleConfig()
        val matchingGroups = vpnCfg.groups.filter { it.enabled && it.packages.contains(pkg) }
        val usedMap = getEffectiveUsedMsMap(nowElapsedMs, forceEventsRefresh)

        val cal = Calendar.getInstance()
        val minuteOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val decision = UsageLimitEvaluator.evaluate(
            pkg = pkg,
            appName = appName,
            perApp = perApp,
            matchingGroups = matchingGroups,
            usedMsByPkg = usedMap,
            launchCount = launchCount,
            minuteOfDay = minuteOfDay,
        )

        val groupLimitMs = matchingGroups
            .filter { it.dailyLimitMinutes > 0 }
            .minOfOrNull { it.dailyLimitMinutes * 60_000L } ?: 0L
        val appLimitMs = if (perApp.dailyTimerMinutes > 0) perApp.dailyTimerMinutes * 60_000L else 0L
        val effectiveLimitMs = listOf(appLimitMs, groupLimitMs).filter { it > 0L }.minOrNull() ?: 0L

        val dataSource = when {
            activeStartByPkg.containsKey(pkg) -> "live_fg+sqlite+UsageEvents"
            (cachedEventsMs[pkg] ?: 0L) > (dbHelper.getDailyUsageMs(pkg) ) -> "UsageEvents"
            else -> "sqlite+UsageEvents"
        }

        diagnosticsByPkg[pkg] = UsageDiagnosticEntry(
            packageName = pkg,
            usedMsToday = usedMap[pkg] ?: 0L,
            limitMs = effectiveLimitMs,
            dataSource = dataSource,
            launchCount = launchCount,
            launchLimit = perApp.launchLimit,
            nextEnforcementMs = decision.nextEnforcementDelayMs ?: 0L,
            lastDecision = decision.kind.name,
            lastReason = decision.subtitle,
        )

        if (decision.kind == LimitDecisionKind.DAILY_TIMER ||
            decision.kind == LimitDecisionKind.GROUP_LIMIT
        ) {
            if (vpnCfg.blockOnUsageLimit) {
                BlackholeVpnService.sync(context)
            }
        }
        return decision
    }

    fun scheduleExactEnforcement(delayMs: Long) {
        if (delayMs <= 0L) return
        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val intent = Intent(context, ExactLimitReceiver::class.java).apply {
            action = ACTION_ENFORCE_USAGE_LIMIT
        }
        val pi = PendingIntent.getBroadcast(
            context,
            REQ_EXACT_LIMIT,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val triggerAt = SystemClock.elapsedRealtime() + delayMs
        try {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()) {
                am.setExactAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "Exact alarm denied, using inexact fallback: ${e.message}")
            am.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, triggerAt, pi)
        }
    }

    fun cancelExactEnforcement() {
        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val intent = Intent(context, ExactLimitReceiver::class.java).apply {
            action = ACTION_ENFORCE_USAGE_LIMIT
        }
        val pi = PendingIntent.getBroadcast(
            context,
            REQ_EXACT_LIMIT,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        am.cancel(pi)
    }

    fun snapshotDiagnostics(): List<UsageDiagnosticEntry> {
        return diagnosticsByPkg.values.sortedByDescending { it.usedMsToday }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
        private const val EVENTS_CACHE_TTL_MS = 5_000L
        private const val MAX_FLUSH_SLICE_MS = 120_000L
        private const val REQ_EXACT_LIMIT = 4102
        const val ACTION_ENFORCE_USAGE_LIMIT = "dev.studyhelper.studyhelper.ACTION_ENFORCE_USAGE_LIMIT"
    }
}
