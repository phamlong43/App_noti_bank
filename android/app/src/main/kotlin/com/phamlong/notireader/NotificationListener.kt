package com.phamlong.notireader

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import android.util.Log
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

class NotificationListener : NotificationListenerService() {
    
    companion object {
        var eventSink: EventChannel.EventSink? = null
        private const val TAG = "NotificationListener"
        private const val CHANNEL_ID = "notification_listener_channel"
        private const val NOTIFICATION_ID = 1001
    }
    
    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d(TAG, "NotificationListener connected")
        startForegroundService()
        
        // Gửi test notification để Flutter biết service đã connected
        eventSink?.success(hashMapOf(
            "packageName" to "system",
            "title" to "Service Connected",
            "content" to "NotificationListener đã kết nối thành công",
            "time" to System.currentTimeMillis()
        ))
    }
    
    private fun startForegroundService() {
        createNotificationChannel()
        
        val notificationIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        val pendingIntent = PendingIntent.getActivity(
            this, 0, notificationIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("🏦 App Đọc Thông Báo Ngân Hàng")
            .setContentText("✅ Đang chạy ngầm và lắng nghe thông báo...")
            .setSmallIcon(android.R.drawable.stat_notify_sync)
            .setContentIntent(pendingIntent)
            .setOngoing(true) // Không cho phép swipe để xóa
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setShowWhen(true)
            .build()
        
        startForeground(NOTIFICATION_ID, notification)
        Log.d(TAG, "Foreground service started with notification")
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Dịch vụ đọc thông báo",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Service chạy ngầm để đọc thông báo ngân hàng"
                setShowBadge(false)
                enableVibration(false)
                enableLights(false)
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
            Log.d(TAG, "Notification channel created")
        }
    }
    
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        Log.d(TAG, "Notification received from: ${sbn.packageName}")
        
        val packageName = sbn.packageName
        val notification = sbn.notification
        
        // Validate package name để chống injection
        if (!isValidPackageName(packageName)) {
            Log.w(TAG, "Invalid package name detected: $packageName")
            return
        }
        
        val extras = notification.extras
        val title = extras.getCharSequence("android.title")?.toString() ?: ""
        val content = extras.getCharSequence("android.text")?.toString() ?: ""
        
        // Sanitize data
        val sanitizedTitle = sanitizeString(title)
        val sanitizedContent = sanitizeString(content)
        
        Log.d(TAG, "Title: $sanitizedTitle, Content: $sanitizedContent")
        
        val notificationData = hashMapOf(
            "packageName" to packageName,
            "title" to sanitizedTitle,
            "content" to sanitizedContent,
            "time" to System.currentTimeMillis()
        )
        
        if (eventSink != null) {
            Log.d(TAG, "Sending to Flutter")
            eventSink?.success(notificationData)
        } else {
            Log.w(TAG, "EventSink is null, cannot send notification")
        }
    }
    
    private fun isValidPackageName(packageName: String): Boolean {
        // Kiểm tra format package name hợp lệ
        val regex = Regex("^[a-zA-Z][a-zA-Z0-9_]*(\\.[a-zA-Z][a-zA-Z0-9_]*)*$")
        return regex.matches(packageName) && packageName.length < 255
    }
    
    private fun sanitizeString(input: String): String {
        // Loại bỏ các ký tự nguy hiểm
        return input
            .replace(Regex("[<>\"']"), "")
            .take(1000) // Giới hạn độ dài
    }
    
    override fun onNotificationRemoved(sbn: StatusBarNotification) {
        Log.d(TAG, "Notification removed from: ${sbn.packageName}")
    }
    
    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        Log.d(TAG, "NotificationListener disconnected - Service will reconnect automatically")
        // KHÔNG xóa notification khi disconnect
        // Service sẽ tự động reconnect và notification vẫn hiển thị
    }
    
    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        Log.d(TAG, "Task removed - Service continues running in background")
        // Service vẫn tiếp tục chạy khi user clear app từ recent apps
        // Notification vẫn hiển thị
    }
    
    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "NotificationListener service destroyed")
        // Chỉ xóa notification khi service thực sự bị destroy
        stopForegroundService()
    }
    
    private fun stopForegroundService() {
        try {
            stopForeground(true) // true = remove notification
            Log.d(TAG, "Foreground service stopped and notification removed")
        } catch (e: Exception) {
            Log.e(TAG, "Error stopping foreground service: ${e.message}")
        }
    }
}
