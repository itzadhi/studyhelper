package dev.studyhelper.studyhelper.receiver

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper
import dev.studyhelper.studyhelper.protection.EngineHealthWorker
import dev.studyhelper.studyhelper.protection.ProtectionRepository
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.shell.PrivilegedBackendManager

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
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                Log.i(TAG, "Boot/replace received: re-arming StudyHelper engine")
                val db = EngineDatabaseHelper(context)
                db.setCooldownUntil(0L, null)
                db.stopFocusSession()
                val (rec, _) = repo.loadAndCheckpoint()
                EngineForegroundService.sync(context)
                EngineHealthWorker.schedule(context)
                if (rec.guardsActive()) {
                    val mgr = PrivilegedBackendManager(context, db)
                    if (!mgr.activeBackend().isAvailable() && !mgr.tryStartViaRoot()) {
                        val hasWriteSecure = ContextCompat.checkSelfPermission(
                            context,
                            Manifest.permission.WRITE_SECURE_SETTINGS,
                        ) == PackageManager.PERMISSION_GRANTED
                        if (hasWriteSecure && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && mgr.isCompanionInstalled()) {
                            runCatching {
                                Settings.Global.putInt(context.contentResolver, "adb_wifi_enabled", 1)
                            }
                            context.sendBroadcast(
                                Intent("dev.studyhelper.link.ACTION_BOOT_AUTOSTART").apply {
                                    setPackage("dev.studyhelper.link")
                                    putExtra("apk_path", context.applicationInfo.sourceDir)
                                    putExtra("token", mgr.getOrCreateSessionToken())
                                },
                            )
                        }
                    }
                }
            }
        }
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
    }
}
