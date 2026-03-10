package com.afiawellness.app

import android.Manifest
import android.bluetooth.BluetoothManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.ContextCompat

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val BLUETOOTH_METHOD_CHANNEL = "afiawellness/bluetooth"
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
                    else -> result.notImplemented()
                }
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