package dev.studyhelper.studyhelper.usage

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import dev.studyhelper.studyhelper.bridge.AppUsageSummary
import dev.studyhelper.studyhelper.bridge.DailyUsagePoint
import dev.studyhelper.studyhelper.bridge.UsageStatsSnapshot
import java.io.ByteArrayOutputStream
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.max
import kotlin.math.min

class UsageTracker(private val context: Context) {

    fun collectSnapshot(
        hasUsageAccess: Boolean,
        monitoredPackages: Set<String>,
    ): UsageStatsSnapshot {
        if (!hasUsageAccess) {
            return UsageStatsSnapshot(
                hasUsageAccess = false,
                todayTotalSeconds = 0L,
                todayHourlyMinutes = List(24) { 0L },
                weeklyPoints = emptyList(),
                appUsages = emptyList(),
            )
        }

        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        val todayStart = startOfDayMillis(0)

        val todayResult = computeDayUsage(usm, todayStart, now)
        val weeklyPoints = ArrayList<DailyUsagePoint>(7)
        val dayFormat = SimpleDateFormat("EEE", Locale.getDefault())

        for (daysAgo in 6 downTo 0) {
            val dayStart = startOfDayMillis(-daysAgo)
            val dayEnd = if (daysAgo == 0) now else startOfDayMillis(-(daysAgo - 1))
            val totalMs = if (daysAgo == 0) {
                todayResult.totalMs
            } else {
                computeDayUsage(usm, dayStart, dayEnd).totalMs
            }
            val cal = Calendar.getInstance().apply { timeInMillis = dayStart }
            weeklyPoints.add(
                DailyUsagePoint(
                    dayLabel = dayFormat.format(cal.time),
                    totalMinutes = totalMs / 60_000L,
                ),
            )
        }

        val pm = context.packageManager
        val summaries = todayResult.perPackageMs.entries
            .filter { it.value >= 1_000L }
            .sortedByDescending { it.value }
            .take(30)
            .mapNotNull { (pkg, ms) ->
                val appInfo = try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        pm.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0))
                    } else {
                        @Suppress("DEPRECATION")
                        pm.getApplicationInfo(pkg, 0)
                    }
                } catch (_: PackageManager.NameNotFoundException) {
                    return@mapNotNull null
                }
                val label = pm.getApplicationLabel(appInfo)?.toString()?.trim()
                    .takeUnless { it.isNullOrEmpty() } ?: pkg
                AppUsageSummary(
                    packageName = pkg,
                    appName = label,
                    totalSeconds = ms / 1_000L,
                    isMonitored = monitoredPackages.contains(pkg),
                    iconBytes = drawableToPngBytes(pm.getApplicationIcon(appInfo)),
                )
            }

        return UsageStatsSnapshot(
            hasUsageAccess = true,
            todayTotalSeconds = todayResult.totalMs / 1_000L,
            todayHourlyMinutes = todayResult.hourlyMs.map { it / 60_000L },
            weeklyPoints = weeklyPoints,
            appUsages = summaries,
        )
    }

    private data class DayUsageResult(
        val totalMs: Long,
        val hourlyMs: LongArray,
        val perPackageMs: Map<String, Long>,
    )

    private fun computeDayUsage(
        usm: UsageStatsManager,
        startMs: Long,
        endMs: Long,
    ): DayUsageResult {
        val events = usm.queryEvents(startMs, endMs)
        val event = UsageEvents.Event()
        val activeStarts = HashMap<String, Long>()
        val perPackageMs = HashMap<String, Long>()
        val hourlyMs = LongArray(24)

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName ?: continue
            if (pkg == context.packageName) continue

            val type = event.eventType
            val isResume = type == UsageEvents.Event.ACTIVITY_RESUMED ||
                @Suppress("DEPRECATION")
                (type == UsageEvents.Event.MOVE_TO_FOREGROUND)
            val isPause = type == UsageEvents.Event.ACTIVITY_PAUSED ||
                type == UsageEvents.Event.ACTIVITY_STOPPED ||
                @Suppress("DEPRECATION")
                (type == UsageEvents.Event.MOVE_TO_BACKGROUND)

            if (isResume) {
                activeStarts[pkg] = event.timeStamp
            } else if (isPause) {
                val startedAt = activeStarts.remove(pkg) ?: continue
                recordInterval(startedAt, event.timeStamp, startMs, pkg, perPackageMs, hourlyMs)
            }
        }

        // Close any app still in the foreground at endMs
        for ((pkg, startedAt) in activeStarts) {
            recordInterval(startedAt, endMs, startMs, pkg, perPackageMs, hourlyMs)
        }

        val totalMs = perPackageMs.values.sum()
        return DayUsageResult(totalMs, hourlyMs, perPackageMs)
    }

    private fun recordInterval(
        rawStart: Long,
        rawEnd: Long,
        dayStartMs: Long,
        pkg: String,
        perPackageMs: MutableMap<String, Long>,
        hourlyMs: LongArray,
    ) {
        val start = max(rawStart, dayStartMs)
        val end = max(start, rawEnd)
        val duration = end - start
        if (duration <= 0L || duration > MAX_SINGLE_SESSION_MS) return

        perPackageMs[pkg] = (perPackageMs[pkg] ?: 0L) + duration

        var cursor = start
        while (cursor < end) {
            val hourIdx = (((cursor - dayStartMs) / 3_600_000L).toInt()).coerceIn(0, 23)
            val hourEnd = dayStartMs + (hourIdx + 1) * 3_600_000L
            val sliceEnd = min(end, hourEnd)
            hourlyMs[hourIdx] += (sliceEnd - cursor)
            cursor = sliceEnd
        }
    }

    private fun startOfDayMillis(dayOffset: Int): Long {
        return Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, dayOffset)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
    }

    private fun drawableToPngBytes(drawable: Drawable?): ByteArray? {
        if (drawable == null) return null
        val size = 96
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888).also { bmp ->
                val canvas = Canvas(bmp)
                drawable.setBounds(0, 0, canvas.width, canvas.height)
                drawable.draw(canvas)
            }
        }
        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
            stream.toByteArray()
        }
    }

    companion object {
        // Guard against missing pause events spanning >12 hours.
        private const val MAX_SINGLE_SESSION_MS = 12L * 3_600_000L
    }
}
