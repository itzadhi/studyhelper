package dev.studyhelper.studyhelper.protection

import android.content.Context
import android.os.SystemClock
import android.provider.Settings

class AndroidClockSource(private val context: Context) : ClockSource {
    override fun elapsedRealtimeMs(): Long = SystemClock.elapsedRealtime()

    override fun wallTimeMs(): Long = System.currentTimeMillis()

    override fun bootCount(): Int {
        return try {
            Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, 0)
        } catch (_: Exception) {
            0
        }
    }

    override fun isAutoTimeEnabled(): Boolean {
        return try {
            Settings.Global.getInt(context.contentResolver, Settings.Global.AUTO_TIME, 0) == 1
        } catch (_: Exception) {
            false
        }
    }
}
