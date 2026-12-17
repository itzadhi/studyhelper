package dev.studyhelper.studyhelper.admin

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import dev.studyhelper.studyhelper.protection.ProtectionRepository

/**
 * Optional Device Admin receiver used strictly for uninstall friction while a lock
 * or 30-day Protection Mode is active.
 */
class StudyHelperDeviceAdminReceiver : DeviceAdminReceiver() {

    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
        Log.i(TAG, "Device Admin enabled")
    }

    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        val (rec, _) = ProtectionRepository(context).loadAndCheckpoint()
        if (rec.guardsActive()) {
            ProtectionRepository(context).appendLog(
                "tamper",
                "Device Admin deactivation attempted while protected.",
            )
            return "StudyHelper Protection Mode is active. File a 30-day disable request inside the app first."
        }
        return "Disabling StudyHelper Uninstall Guard."
    }

    override fun onDisabled(context: Context, intent: Intent) {
        super.onDisabled(context, intent)
        Log.i(TAG, "Device Admin disabled")
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
