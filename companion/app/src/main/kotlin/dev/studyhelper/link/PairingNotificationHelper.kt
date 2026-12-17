package dev.studyhelper.link

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import androidx.core.app.RemoteInput

object PairingNotificationHelper {
    const val CHANNEL_ID = "studyhelper_link_pair"
    const val KEY_PAIRING_CODE = "pairing_code"
    const val ACTION_PAIR_REPLY = "dev.studyhelper.link.ACTION_PAIR_REPLY"
    const val NOTIFICATION_ID = 7001

    fun showPairingInputNotification(context: Context, apkPath: String, token: String) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Wireless Debugging Pairing",
            NotificationManager.IMPORTANCE_HIGH,
        )
        nm.createNotificationChannel(channel)

        val remoteInput = RemoteInput.Builder(KEY_PAIRING_CODE)
            .setLabel("6-digit pairing code")
            .build()

        val replyIntent = Intent(context, BootAutoStartReceiver::class.java).apply {
            action = ACTION_PAIR_REPLY
            putExtra("apk_path", apkPath)
            putExtra("token", token)
        }
        val replyPending = PendingIntent.getBroadcast(
            context,
            101,
            replyIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
        )

        val action = NotificationCompat.Action.Builder(
            android.R.drawable.ic_menu_send,
            "Enter Pairing Code",
            replyPending,
        )
            .addRemoteInput(remoteInput)
            .build()

        val notif = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_data_bluetooth)
            .setContentTitle("StudyHelper Link Ready to Pair")
            .setContentText("Tap 'Enter Pairing Code' and type the 6-digit code from Wireless Debugging.")
            .addAction(action)
            .setOngoing(true)
            .build()

        nm.notify(NOTIFICATION_ID, notif)
    }
}
