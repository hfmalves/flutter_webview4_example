package com.example.flutter_webview_example

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

object TestNotification {
    fun show(context: Context) {
        val notifications = context.getSystemService(NotificationManager::class.java)
        if (!notifications.areNotificationsEnabled()) return

        // O canal dá ao utilizador controlo sobre a apresentação da faixa de teste.
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "sgi_test", "Alertas de teste", NotificationManager.IMPORTANCE_HIGH
            )
            notifications.createNotificationChannel(channel)
            Notification.Builder(context, channel.id)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
                .setPriority(Notification.PRIORITY_HIGH)
                .setDefaults(Notification.DEFAULT_SOUND)
        }

        val openApp = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE
        )
        notifications.notify(
            1,
            builder.setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle("SGI - RC")
                .setContentText("Notificação de teste do SGI.")
                .setContentIntent(openApp)
                .setAutoCancel(true)
                .build()
        )
    }
}
