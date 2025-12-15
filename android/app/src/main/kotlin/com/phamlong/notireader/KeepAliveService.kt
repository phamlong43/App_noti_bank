package com.phamlong.notireader

import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.os.Build
import androidx.core.app.NotificationCompat
import android.util.Log

class KeepAliveService : Service() {
    
    companion object {
        private const val TAG = "KeepAliveService"
        private const val CHANNEL_ID = "keep_alive_channel"
        private const val NOTIFICATION_ID = 2001
    }
    
    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "KeepAliveService created")
        startForegroundService()
    }
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "KeepAliveService started")
        startForegroundService()
        
        // START_STICKY: Service sẽ tự động restart nếu bị kill
        return START_STICKY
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
        
        // Notification ẩn, priority thấp nhất
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("App chạy ngầm")
            .setContentText("Dịch vụ hệ thống")
            .setSmallIcon(android.R.drawable.stat_notify_sync)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setSilent(true)
            .setVisibility(NotificationCompat.VISIBILITY_SECRET) // Ẩn trên lock screen
            .build()
        
        startForeground(NOTIFICATION_ID, notification)
        Log.d(TAG, "KeepAlive foreground service started")
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Dịch vụ giữ app chạy ngầm",
                NotificationManager.IMPORTANCE_MIN
            ).apply {
                description = "Giữ app chạy ngầm liên tục"
                setShowBadge(false)
                enableVibration(false)
                enableLights(false)
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }
    
    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        Log.d(TAG, "Task removed - Restarting service")
        
        // Restart service khi app bị clear
        val restartServiceIntent = Intent(applicationContext, KeepAliveService::class.java).also {
            it.setPackage(packageName)
        }
        applicationContext.startForegroundService(restartServiceIntent)
    }
    
    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "KeepAliveService destroyed - Attempting restart")
        
        // Tự động restart service
        val restartServiceIntent = Intent(applicationContext, KeepAliveService::class.java)
        applicationContext.startForegroundService(restartServiceIntent)
    }
    
    override fun onBind(intent: Intent?): IBinder? {
        return null
    }
}
