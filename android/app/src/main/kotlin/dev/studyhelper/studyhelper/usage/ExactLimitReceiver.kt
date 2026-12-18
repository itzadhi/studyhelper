package dev.studyhelper.studyhelper.usage

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import dev.studyhelper.studyhelper.service.EngineForegroundService

class ExactLimitReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != UsageLimitEngine.ACTION_ENFORCE_USAGE_LIMIT) return
        Log.i("StudyHelperEngine", "ExactLimitReceiver fired; nudging enforcement")
        val checkIntent = Intent(UsageLimitEngine.ACTION_ENFORCE_USAGE_LIMIT).apply {
            setPackage(context.packageName)
        }
        context.sendBroadcast(checkIntent)
        EngineForegroundService.sync(context)
    }
}
