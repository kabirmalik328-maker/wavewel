package com.afiawellness.app

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Prevent buffer overflow by properly configuring window flags
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        window.addFlags(WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED)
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