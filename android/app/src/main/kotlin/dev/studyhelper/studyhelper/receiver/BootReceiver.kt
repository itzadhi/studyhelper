package dev.studyhelper.studyhelper.receiver

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import dev.studyhelper.studyhelper.data.EngineStore
import dev.studyhelper.studyhelper.protection.EngineHealthWorker
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val repo = ProtectionRepository(context)
        when (action) {
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                Log.i(TAG, "Clock/timezone change broadcast received")
                repo.loadAndCheckpoint(markTimeChanged = true)
            }
            Intent.ACTION_SHUTDOWN -> {
                Log.i(TAG, "Shutdown broadcast received: saving trusted clock checkpoint")
                repo.loadAndCheckpoint()
            }
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_USER_UNLOCKED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                Log.i(TAG, "Boot/unlock/replace received: re-arming StudyHelper engine & VPN")
                val store = EngineStore.getInstance(context)
                store.setCooldownUntil(0L, null)
                store.stopFocusSession()
                repo.loadAndCheckpoint()
                EngineForegroundService.sync(context)
                BlackholeVpnService.sync(context)
                EngineHealthWorker.schedule(context)
            }
        }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
