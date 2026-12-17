package dev.studyhelper.studyhelper.service

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import dev.studyhelper.studyhelper.MainActivity
import dev.studyhelper.studyhelper.data.EngineDatabaseHelper

/**
 * Lightweight foreground service keeping StudyHelper's blocking engine alive
 * independently of the Flutter UI process.
 */
class EngineForegroundService : Service() {

    override fun onCreate() {
        super.onCreate()
        ensureChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val db = EngineDatabaseHelper(this)
        val antiDoom = db.getAntiDoomState()
        val focus = db.getFocusState()
        val overnight = db.getOvernightState()
        if (!antiDoom.enabled && !focus.isActive() && !overnight.enabled) {
            stopSelf()
            return START_NOT_STICKY
        }

        val text = if (focus.isActive()) {
            "Focus Session active (${focus.durationMinutes}m — essential apps only)"
        } else if (overnight.isCurrentlyBlocking()) {
            "Overnight Block active (${overnight.nightStreak} Night Streak)"
        } else if (antiDoom.enabled) {
            "Anti-Doom Scrolling active (${antiDoom.usageMinutes}m limit → ${antiDoom.blockMinutes}m cooldown)"
        } else {
            "Overnight Block scheduled (${overnight.nightStreak} Night Streak)"
        }
        val notification = buildNotification(text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        Log.i(TAG, "EngineForegroundService started")
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                CHANNEL_ID,
                "StudyHelper Focus Engine",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Shows when app monitoring or focus cooldowns are active."
                setShowBadge(false)
            }
            nm.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(text: String): Notification {
        val tapIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setContentTitle("StudyHelper")
            .setContentText(text)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .build()
    }

    companion object {
        private const val TAG = "StudyHelperEngine"
        private const val CHANNEL_ID = "studyhelper_engine"
        private const val NOTIFICATION_ID = 4201

        fun sync(context: Context) {
            val db = EngineDatabaseHelper(context)
            val antiDoom = db.getAntiDoomState()
            val focus = db.getFocusState()
            val overnight = db.getOvernightState()
            val intent = Intent(context, EngineForegroundService::class.java)
            if (antiDoom.enabled || focus.isActive() || overnight.enabled) {
                ContextCompat.startForegroundService(context, intent)
            } else {
                context.stopService(intent)
            }
        }
    }
}
