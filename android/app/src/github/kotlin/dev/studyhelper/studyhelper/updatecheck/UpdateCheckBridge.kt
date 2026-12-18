package dev.studyhelper.studyhelper.updatecheck

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

object UpdateCheckBridge {
    private const val WORK_NAME = "studyhelper_github_update_check"

    fun isSupported(): Boolean = true

    fun getCachedRelease(context: Context): CachedReleaseInfo? =
        GitHubUpdateChecker(context).getCachedRelease()

    fun checkNow(context: Context): CachedReleaseInfo? =
        GitHubUpdateChecker(context).checkLatestRelease()

    fun syncPeriodicCheck(context: Context, enabled: Boolean) {
        val wm = WorkManager.getInstance(context)
        if (!enabled) {
            wm.cancelUniqueWork(WORK_NAME)
            return
        }
        val req = PeriodicWorkRequestBuilder<UpdateCheckWorker>(24, TimeUnit.HOURS)
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.UNMETERED)
                    .build(),
            )
            .build()
        wm.enqueueUniquePeriodicWork(WORK_NAME, ExistingPeriodicWorkPolicy.KEEP, req)
    }
}

class UpdateCheckWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        val latest = GitHubUpdateChecker(applicationContext).checkLatestRelease()
            ?: return Result.success()
        val currentVersion = runCatching {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                applicationContext.packageManager.getPackageInfo(
                    applicationContext.packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                applicationContext.packageManager.getPackageInfo(
                    applicationContext.packageName,
                    0,
                )
            }
            info.versionName ?: "0.0.0"
        }.getOrDefault("0.0.0")

        if (isNewer(latest.tagName, currentVersion)) {
            postUpdateNotification(latest)
        }
        return Result.success()
    }

    private fun isNewer(tag: String, current: String): Boolean {
        val a = tag.trim().removePrefix("v").split("-").first().split(".")
        val b = current.trim().removePrefix("v").split("-").first().split(".")
        for (i in 0 until 3) {
            val av = a.getOrNull(i)?.toIntOrNull() ?: 0
            val bv = b.getOrNull(i)?.toIntOrNull() ?: 0
            if (av != bv) return av > bv
        }
        return false
    }

    private fun postUpdateNotification(info: CachedReleaseInfo) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                applicationContext,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val nm = applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            nm.getNotificationChannel(CHANNEL_ID) == null
        ) {
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "App updates",
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        val openIntent = PendingIntent.getActivity(
            applicationContext,
            99,
            Intent(Intent.ACTION_VIEW, Uri.parse(info.htmlUrl)),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val n = NotificationCompat.Builder(applicationContext, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setContentTitle("StudyHelper ${info.tagName} available")
            .setContentText("Tap to view release notes on GitHub.")
            .setContentIntent(openIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
        nm.notify(4901, n)
    }

    companion object {
        private const val CHANNEL_ID = "studyhelper_app_updates"
    }
}
