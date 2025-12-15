package com.phamlong.notireader

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import android.os.Build

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED || 
            intent.action == "android.intent.action.QUICKBOOT_POWERON") {
            
            Log.d("BootReceiver", "Device booted, starting services...")
            
            // Start KeepAlive Service
            try {
                val keepAliveIntent = Intent(context, KeepAliveService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(keepAliveIntent)
                } else {
                    context.startService(keepAliveIntent)
                }
                Log.d("BootReceiver", "KeepAliveService started")
            } catch (e: Exception) {
                Log.e("BootReceiver", "Failed to start KeepAliveService: ${e.message}")
            }
            
            // Khởi động MainActivity để initialize notification listener
            val startIntent = Intent(context, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            
            try {
                context.startActivity(startIntent)
                Log.d("BootReceiver", "MainActivity started successfully")
            } catch (e: Exception) {
                Log.e("BootReceiver", "Failed to start MainActivity: ${e.message}")
            }
        }
    }
}
