package dev.studyhelper.studyhelper.protection

/**
 * Platform-independent clock & environment snapshot for TrustedClock.
 * Production uses SystemClock.elapsedRealtime(), System.currentTimeMillis(),
 * Settings.Global.BOOT_COUNT, and Settings.Global.AUTO_TIME.
 */
interface ClockSource {
    fun elapsedRealtimeMs(): Long
    fun wallTimeMs(): Long
    fun bootCount(): Int
    fun isAutoTimeEnabled(): Boolean
}

data class TrustedClockSnapshot(
    val trustedElapsedMs: Long,
    val lastCheckpointElapsedMs: Long,
    val lastCheckpointWallMs: Long,
    val lastBootCount: Int,
    val sawTimeChangeBroadcast: Boolean,
)

data class CheckpointResult(
    val snapshot: TrustedClockSnapshot,
    val clockTamperDetected: Boolean,
    val rebootDetected: Boolean,
)

/**
 * Monotonic, reboot-aware trusted elapsed clock.
 *
 * - While running (same bootCount, elapsed >= lastCheckpointElapsed): credits exact
 *   elapsedRealtime delta, immune to wall-clock changes.
 * - Across a reboot (bootCount changed or elapsed < lastCheckpointElapsed): credits
 *   wall-clock gap ONLY if auto-time is ON, no time-change broadcast was seen, and
 *   gap is positive. Otherwise credits 0 for powered-off time.
 * - If wall clock jumps backwards or suspiciously forwards while running, logs a
 *   tamper event and never credits the wall-clock jump.
 */
class TrustedClock(private val clockSource: ClockSource) {

    fun initialize(): TrustedClockSnapshot {
        return TrustedClockSnapshot(
            trustedElapsedMs = 0L,
            lastCheckpointElapsedMs = clockSource.elapsedRealtimeMs(),
            lastCheckpointWallMs = clockSource.wallTimeMs(),
            lastBootCount = clockSource.bootCount(),
            sawTimeChangeBroadcast = false,
        )
    }

    fun checkpoint(current: TrustedClockSnapshot): CheckpointResult {
        val nowElapsed = clockSource.elapsedRealtimeMs()
        val nowWall = clockSource.wallTimeMs()
        val nowBoot = clockSource.bootCount()
        val autoTime = clockSource.isAutoTimeEnabled()

        val rebooted = nowBoot != current.lastBootCount || nowElapsed < current.lastCheckpointElapsedMs
        var tamper = current.sawTimeChangeBroadcast
        var deltaMs = 0L

        if (!rebooted) {
            deltaMs = (nowElapsed - current.lastCheckpointElapsedMs).coerceAtLeast(0L)
            val wallDelta = nowWall - current.lastCheckpointWallMs
            // Detect manual wall-clock jump while device remained booted.
            if (wallDelta < -WALL_JITTER_TOLERANCE_MS ||
                kotlin.math.abs(wallDelta - deltaMs) > WALL_JUMP_THRESHOLD_MS
            ) {
                tamper = true
            }
        } else {
            val wallGap = nowWall - current.lastCheckpointWallMs
            if (autoTime && !current.sawTimeChangeBroadcast && wallGap > 0L) {
                deltaMs = wallGap
            } else {
                // Powered-off gap not trusted when auto-time is off or clock was tampered.
                deltaMs = 0L
                if (wallGap < 0L) {
                    tamper = true
                }
            }
        }

        val updated = TrustedClockSnapshot(
            trustedElapsedMs = current.trustedElapsedMs + deltaMs,
            lastCheckpointElapsedMs = nowElapsed,
            lastCheckpointWallMs = nowWall,
            lastBootCount = nowBoot,
            sawTimeChangeBroadcast = false,
        )
        return CheckpointResult(
            snapshot = updated,
            clockTamperDetected = tamper,
            rebootDetected = rebooted,
        )
    }

    fun markTimeChanged(current: TrustedClockSnapshot): TrustedClockSnapshot {
        return current.copy(sawTimeChangeBroadcast = true)
    }

    companion object {
        const val WALL_JITTER_TOLERANCE_MS = 60_000L
        const val WALL_JUMP_THRESHOLD_MS = 5 * 60_000L
    }
}
