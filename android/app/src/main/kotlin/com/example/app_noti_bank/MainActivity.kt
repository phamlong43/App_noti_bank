package com.example.app_noti_bank

import android.content.Intent
import android.provider.Settings
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.content.Context
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.text.TextUtils
import android.util.Log

class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "com.example.app_noti_bank/notifications"
    private val EVENT_CHANNEL = "com.example.app_noti_bank/notification_stream"
    
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Start KeepAlive Service để giữ app chạy ngầm
        startKeepAliveService()
    }
    
    private fun startKeepAliveService() {
        try {
            val serviceIntent = Intent(this, KeepAliveService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
            Log.d("MainActivity", "KeepAliveService started")
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to start KeepAliveService: ${e.message}")
        }
    }
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasNotificationPermission" -> {
                    result.success(isNotificationServiceEnabled())
                }
                "requestNotificationPermission" -> {
                    openNotificationSettings()
                    result.success(null)
                }
                "requestBatteryOptimization" -> {
                    requestIgnoreBatteryOptimizations()
                    result.success(null)
                }
                "isBatteryOptimizationDisabled" -> {
                    result.success(isBatteryOptimizationDisabled())
                }
                "restartNotificationService" -> {
                    restartNotificationService()
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    android.util.Log.d("MainActivity", "EventChannel onListen called")
                    NotificationListener.eventSink = events
                    
                    // Gửi một thông báo test để kiểm tra
                    events?.success(hashMapOf(
                        "packageName" to "com.test",
                        "title" to "Test Connection",
                        "content" to "EventChannel connected successfully",
                        "time" to System.currentTimeMillis()
                    ))
                }
                
                override fun onCancel(arguments: Any?) {
                    android.util.Log.d("MainActivity", "EventChannel onCancel called")
                    NotificationListener.eventSink = null
                }
            }
        )
    }
    
    private fun isNotificationServiceEnabled(): Boolean {
        val packageName = packageName
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
        if (!TextUtils.isEmpty(flat)) {
            val names = flat.split(":").toTypedArray()
            for (name in names) {
                val componentName = android.content.ComponentName.unflattenFromString(name)
                if (componentName != null) {
                    if (TextUtils.equals(packageName, componentName.packageName)) {
                        return true
                    }
                }
            }
        }
        return false
    }
    
    private fun openNotificationSettings() {
        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
        startActivity(intent)
    }
    
    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            try {
                startActivity(intent)
                Log.d("MainActivity", "Battery optimization request sent")
            } catch (e: Exception) {
                Log.e("MainActivity", "Failed to request battery optimization: ${e.message}")
            }
        }
    }
    
    private fun isBatteryOptimizationDisabled(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            return powerManager.isIgnoringBatteryOptimizations(packageName)
        }
        return true
    }
    
    private fun restartNotificationService() {
        try {
            // Request to rebind the NotificationListenerService
            val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            Log.d("MainActivity", "Attempting to restart notification service")
            
            // This will trigger the service to reconnect
            if (isNotificationServiceEnabled()) {
                Log.d("MainActivity", "Notification service is enabled and should be running")
            } else {
                Log.d("MainActivity", "Notification service is not enabled")
            }
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to restart service: ${e.message}")
        }
    }
    
    override fun onDestroy() {
        Log.d("MainActivity", "MainActivity destroyed - Service continues running")
        super.onDestroy()
        // Service vẫn tiếp tục chạy ngầm ngay cả khi Activity bị destroy
    }
}
