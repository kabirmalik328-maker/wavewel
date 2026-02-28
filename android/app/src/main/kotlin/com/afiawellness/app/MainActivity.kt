package com.afiawellness.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Prevent buffer overflow by properly configuring window flags
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        window.addFlags(WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED)
        // Create Sahha sync notification channel to ensure foreground service notifications have a valid channel
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channelId = "ai.sahha.SYNC_WORKER_CHANNEL_ID"
            val channelName = "Sahha Sync"
            val importance = NotificationManager.IMPORTANCE_LOW
            val channel = NotificationChannel(channelId, channelName, importance)
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }
            // Optional: If you need to configure Sahha's Android notification
            // appearance natively, you can add code like the following here
            // (make sure the Sahha Android SDK is added and the drawable exists):
            /*
            val notificationSettings = SahhaNotificationConfiguration(
                icon = R.drawable.ic_test, // add res/drawable/ic_test.png
                title = "Custom Title",
                shortDescription = "Custom Description"
            )

            // Example: SahhaAndroid.configure(notificationSettings)
            */
    }
}