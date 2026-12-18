package dev.studyhelper.studyhelper.protection

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import dev.studyhelper.studyhelper.service.EngineForegroundService
import dev.studyhelper.studyhelper.vpn.BlackholeVpnService
import java.util.concurrent.TimeUnit

class EngineHealthWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        ProtectionRepository(applicationContext).loadAndCheckpoint()
        EngineForegroundService.sync(applicationContext)
        BlackholeVpnService.sync(applicationContext)
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "studyhelper_engine_health"

        fun schedule(context: Context) {
            val req = PeriodicWorkRequestBuilder<EngineHealthWorker>(15, TimeUnit.MINUTES)
                .build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                req,
            )
        }
    }
}
