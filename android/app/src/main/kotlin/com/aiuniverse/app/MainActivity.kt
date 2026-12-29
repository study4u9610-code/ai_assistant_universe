package com.aiuniverse.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val methodChannelName = "com.aiuniverse.app/wake_word_methods"
    private val eventChannelName = "com.aiuniverse.app/wake_word_events"
    private val micPermissionRequestCode = 1001

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    WakeWordService.eventSink = { payload ->
                        runOnUiThread { events?.success(payload) }
                    }
                    if (WakeWordService.isRunning) {
                        events?.success("STATUS:RUNNING")
                    }
                }

                override fun onCancel(arguments: Any?) {
                    WakeWordService.eventSink = null
                }
            }
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasMicPermission" -> {
                        result.success(hasMicPermission())
                    }
                    "requestMicPermission" -> {
                        requestMicPermission()
                        result.success(true)
                    }
                    "startWakeWordService" -> {
                        if (!hasMicPermission()) {
                            requestMicPermission()
                            result.error("PERMISSION_DENIED", "Microphone permission required", null)
                            return@setMethodCallHandler
                        }
                        val accessKey = call.argument<String>("accessKey").orEmpty()
                        val keywords = call.argument<List<String>>("enabledKeywords")
                            ?: listOf("JARVIS", "SPIDEY", "ULTRON", "NOVA")

                        val intent = Intent(this, WakeWordService::class.java).apply {
                            action = WakeWordService.ACTION_START
                            putExtra(WakeWordService.EXTRA_ACCESS_KEY, accessKey)
                            putStringArrayListExtra(
                                WakeWordService.EXTRA_ENABLED_KEYWORDS,
                                ArrayList(keywords)
                            )
                        }
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "stopWakeWordService" -> {
                        val intent = Intent(this, WakeWordService::class.java).apply {
                            action = WakeWordService.ACTION_STOP
                        }
                        startService(intent)
                        result.success(true)
                    }
                    "isServiceRunning" -> {
                        result.success(WakeWordService.isRunning)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasMicPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestMicPermission() {
        val permissions = mutableListOf(Manifest.permission.RECORD_AUDIO)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            permissions.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        ActivityCompat.requestPermissions(this, permissions.toTypedArray(), micPermissionRequestCode)
    }
}
