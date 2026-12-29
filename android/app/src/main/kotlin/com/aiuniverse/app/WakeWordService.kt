package com.aiuniverse.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class WakeWordService : Service() {

    companion object {
        const val CHANNEL_ID = "wake_word_channel"
        const val NOTIFICATION_ID = 2026
        const val ACTION_START = "com.aiuniverse.app.ACTION_START_WAKE_WORD"
        const val ACTION_STOP = "com.aiuniverse.app.ACTION_STOP_WAKE_WORD"
        const val EXTRA_ACCESS_KEY = "extra_access_key"
        const val EXTRA_ENABLED_KEYWORDS = "extra_enabled_keywords"

        var eventSink: ((String) -> Unit)? = null
        var isRunning: Boolean = false
            private set
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopWakeWordEngine()
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                return START_NOT_STICKY
            }
            else -> {
                val notification = buildNotification()
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                    startForeground(
                        NOTIFICATION_ID,
                        notification,
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
                    )
                } else {
                    startForeground(NOTIFICATION_ID, notification)
                }

                val accessKey = intent?.getStringExtra(EXTRA_ACCESS_KEY).orEmpty()
                val enabledKeywords = intent?.getStringArrayListExtra(EXTRA_ENABLED_KEYWORDS)
                    ?: arrayListOf("JARVIS", "SPIDEY", "ULTRON", "NOVA")

                startWakeWordEngine(accessKey, enabledKeywords)
                return START_STICKY
            }
        }
    }

    private fun startWakeWordEngine(accessKey: String, enabledKeywords: List<String>) {
        // Picovoice Porcupine Android SDK integration point:
        // Validate accessKey and verify .ppn keyword models in assets before initializing PorcupineManager.
        // Do not hardcode AccessKey in source code.
        if (accessKey.isBlank()) {
            eventSink?.invoke("ERROR:MISSING_ACCESS_KEY")
            isRunning = false
            return
        }
        if (enabledKeywords.isEmpty()) {
            eventSink?.invoke("ERROR:NO_KEYWORDS_ENABLED")
            isRunning = false
            return
        }
        isRunning = true
        eventSink?.invoke("STATUS:LISTENING_READY:${enabledKeywords.joinToString(",")}")
    }

    private fun stopWakeWordEngine() {
        isRunning = false
        eventSink?.invoke("STATUS:STOPPED")
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Wake Word Listening",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Foreground microphone service for wake-word detection"
            }
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPending = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val stopIntent = Intent(this, WakeWordService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            1,
            stopIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("AI Assistant Universe")
            .setContentText("Wake-word listening active (JARVIS, SPIDEY, ULTRON, NOVA)")
            .setSmallIcon(android.R.drawable.ic_btn_speak_now)
            .setContentIntent(openPending)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Stop Listening", stopPending)
            .setOngoing(true)
            .build()
    }

    override fun onDestroy() {
        stopWakeWordEngine()
        super.onDestroy()
    }
}
