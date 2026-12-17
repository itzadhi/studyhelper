package dev.studyhelper.studyhelper.receiver

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.service.EngineForegroundService

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            Log.i(TAG, "Boot/replace received: re-arming StudyHelper engine")
            val db = EngineDatabaseHelper(context)
            // elapsedRealtime() resets to 0 on reboot, so clear expired monotonic timers.
            db.setCooldownUntil(0L, null)
            db.stopFocusSession()
            EngineForegroundService.sync(context)
        }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
