package dev.studyhelper.link

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.RemoteInput
import kotlin.concurrent.thread

class BootAutoStartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        val apkPath = intent.getStringExtra("apk_path") ?: resolveMainApkPath(context)
        val token = intent.getStringExtra("token") ?: ""

        thread {
            try {
                val mgr = LoopbackAdbManager.getInstance(context)
                when (intent.action) {
                    PairingNotificationHelper.ACTION_PAIR_REPLY -> {
                        val bundle = RemoteInput.getResultsFromIntent(intent)
                        val code = bundle?.getCharSequence(PairingNotificationHelper.KEY_PAIRING_CODE)?.toString()?.trim()
                        if (!code.isNullOrEmpty()) {
                            val pairPort = mgr.discoverPort(LoopbackAdbManager.SERVICE_PAIRING)
                            if (pairPort != null && mgr.pairLoopback(pairPort, code)) {
                                context.getSharedPreferences("link_prefs", Context.MODE_PRIVATE)
                                    .edit().putBoolean("paired", true).apply()
                                val connectPort = mgr.discoverPort(LoopbackAdbManager.SERVICE_CONNECT)
                                if (connectPort != null && !apkPath.isNullOrEmpty() && token.isNotEmpty()) {
                                    mgr.connectAndStartServer(connectPort, apkPath, token)
                                }
                            }
                        }
                        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        nm.cancel(PairingNotificationHelper.NOTIFICATION_ID)
                    }

                    "dev.studyhelper.link.ACTION_BOOT_AUTOSTART" -> {
                        val connectPort = mgr.discoverPort(LoopbackAdbManager.SERVICE_CONNECT, timeoutSeconds = 8)
                        if (connectPort != null && !apkPath.isNullOrEmpty() && token.isNotEmpty()) {
                            mgr.connectAndStartServer(connectPort, apkPath, token)
                        }
                    }
                }
            } catch (_: Throwable) {
                // Best-effort auto-start; main app falls back to notification reminder.
            } finally {
                pending.finish()
            }
        }
    }

    private fun resolveMainApkPath(context: Context): String? {
        return runCatching {
            context.packageManager.getApplicationInfo("dev.studyhelper.studyhelper", 0).sourceDir
        }.getOrNull()
    }
}
