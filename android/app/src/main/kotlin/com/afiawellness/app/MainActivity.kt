package com.afiawellness.app

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.ContextCompat

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val BLUETOOTH_METHOD_CHANNEL = "afiawellness/bluetooth"
        private const val WEARABLE_CONNECTION_CHANNEL = "wearable_connection_channel"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        installHealthConnectCrashGuard()
        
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

            val wearableChannel = NotificationChannel(
                WEARABLE_CONNECTION_CHANNEL,
                "Wearable Connection",
                NotificationManager.IMPORTANCE_HIGH,
            )
            wearableChannel.description = "Wearable connection status messages"
            manager.createNotificationChannel(wearableChannel)
        }
    }

    /**
     * On Android 14 devices with an older Health Connect APEX, the Sahha SDK calls
     * AggregateRecordsGroupedByDurationResponse.getZoneOffset() which does not exist
     * in that firmware's health-fitness module. This causes a NoSuchMethodError on a
     * background worker thread that normally kills the process.
     *
     * We intercept the global uncaught-exception handler and silently discard that one
     * specific error so the app survives. All other uncaught exceptions are forwarded
     * to the original handler (and will crash as expected).
     */
    private fun installHealthConnectCrashGuard() {
        val delegate = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            if (isHealthConnectZoneOffsetError(throwable)) {
                Log.w(
                    "AffiaWellness",
                    "Sahha: Health Connect getZoneOffset() not available on this device — " +
                        "skipping aggregation (device needs a Health Connect APEX update)",
                    throwable,
                )
                // Do NOT forward — let the worker thread die quietly while the app lives.
            } else {
                delegate?.uncaughtException(thread, throwable)
            }
        }
    }

    private fun isHealthConnectZoneOffsetError(t: Throwable): Boolean {
        if (t !is NoSuchMethodError) return false
        val msg = t.message ?: ""
        return msg.contains("getZoneOffset") &&
            msg.contains("AggregateRecordsGroupedByDurationResponse")
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLUETOOTH_METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBondedDevices" -> result.success(getBondedDevices())
                    "notifyConnectedWearable" -> {
                        val args = call.arguments as? Map<*, *>
                        result.success(notifyConnectedWearable(args))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun notifyConnectedWearable(args: Map<*, *>?): Boolean {
        return try {
            val deviceId = args?.get("deviceId")?.toString()?.trim().orEmpty()
            val title = args?.get("title")?.toString()?.trim().takeUnless { it.isNullOrEmpty() }
                ?: "Device Connected"
            val message = args?.get("message")?.toString()?.trim().takeUnless { it.isNullOrEmpty() }
                ?: "A wearable device has been connected."

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val granted = ContextCompat.checkSelfPermission(
                    this,
                    Manifest.permission.POST_NOTIFICATIONS,
                ) == PackageManager.PERMISSION_GRANTED
                if (!granted) {
                    return false
                }
            }

            val notificationId = (if (deviceId.isNotEmpty()) {
                "wearable_connected_$deviceId"
            } else {
                "wearable_connected_$message"
            }).hashCode()

            val notification = NotificationCompat.Builder(this, WEARABLE_CONNECTION_CHANNEL)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(message)
                .setStyle(NotificationCompat.BigTextStyle().bigText(message))
                .setPriority(NotificationCompat.PRIORITY_MAX)
                .setCategory(NotificationCompat.CATEGORY_MESSAGE)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setOnlyAlertOnce(true)
                .setLocalOnly(false)
                .build()

            NotificationManagerCompat.from(this).notify(notificationId, notification)
            true
        } catch (e: Throwable) {
            Log.w("AffiaWellness", "Failed to notify connected wearable", e)
            false
        }
    }

    private fun getBondedDevices(): List<Map<String, Any?>> {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val granted = ContextCompat.checkSelfPermission(
                    this,
                    Manifest.permission.BLUETOOTH_CONNECT,
                ) == PackageManager.PERMISSION_GRANTED
                if (!granted) {
                    return emptyList()
                }
            }

            val bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            val adapter = bluetoothManager.adapter ?: return emptyList()
            val bonded = adapter.bondedDevices ?: return emptyList()

            bonded.map { device ->
                mapOf(
                    "id" to device.address,
                    "name" to (device.name ?: "Unknown Device"),
                    "bondState" to device.bondState,
                    "type" to device.type,
                )
            }
        } catch (e: Throwable) {
            Log.w("AffiaWellness", "Failed to fetch bonded devices", e)
            emptyList()
        }
    }
}