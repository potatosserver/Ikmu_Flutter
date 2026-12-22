package com.potatossever.ikmuplus

import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.potatossever.ikmuplus/irs_monitor"
        const val EXTRA_TARGET_ROUTE = "target_route"
    }

    private var methodChannel: MethodChannel? = null
    private var pendingNotificationPayload: String? = null
    private var pendingTargetRoute: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractLaunchExtras(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val (payload, route) = extractLaunchExtras(intent)
        if (!payload.isNullOrEmpty()) {
            methodChannel?.invokeMethod("onNotificationTap", payload)
            pendingNotificationPayload = null
            pendingTargetRoute = null
        } else if (!route.isNullOrEmpty()) {
            methodChannel?.invokeMethod("onTargetRoute", route)
            pendingTargetRoute = null
        }
    }

    private fun extractLaunchExtras(intent: Intent?): Pair<String?, String?> {
        val payload = intent?.getStringExtra(
            IrsMonitorForegroundService.EXTRA_IRS_NOTIFICATION_PAYLOAD,
        )
        val route = intent?.getStringExtra(EXTRA_TARGET_ROUTE)
        if (!payload.isNullOrEmpty()) {
            pendingNotificationPayload = payload
        }
        if (!route.isNullOrEmpty()) {
            pendingTargetRoute = route
        }
        return payload to route
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "pinScheduleWidget" -> {
                    val mode = call.argument<String>("mode") ?: "5day"
                    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                        val manager = android.appwidget.AppWidgetManager.getInstance(this)
                        if (manager.isRequestPinAppWidgetSupported) {
                            val providerClass = when (mode) {
                                "1day" -> ScheduleWidget1DayProvider::class.java
                                "3day" -> ScheduleWidget3DayProvider::class.java
                                else -> ScheduleWidget5DayProvider::class.java
                            }
                            val provider = android.content.ComponentName(this, providerClass)
                            val ok = manager.requestPinAppWidget(provider, null, null)
                            result.success(ok)
                        } else {
                            result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "setScreenBrightness" -> {
                    val value = call.argument<Double>("brightness") ?: -1.0
                    runOnUiThread {
                        val lp = window.attributes
                        lp.screenBrightness = value.toFloat()
                        window.attributes = lp
                    }
                    result.success(true)
                }
                "getBackgroundMonitorStatus" -> {
                    result.success(
                        mapOf(
                            "isRunning" to IrsMonitorForegroundService.isRunning,
                            "isConnected" to IrsMonitorForegroundService.isMqttConnected,
                            "manualActive" to IrsMonitorForegroundService.manualIrsActive,
                            "activeClassId" to (IrsMonitorForegroundService.activeConnectedClassId ?: IrsMonitorForegroundService.manualIrsClassId),
                            "activeTeacherNo" to (IrsMonitorForegroundService.activeConnectedTeacherNo ?: IrsMonitorForegroundService.manualIrsTeacherNo),
                            "lastDetectedLabel" to IrsMonitorForegroundService.lastDetectedLabel,
                        ),
                    )
                }
                "stopBackgroundMonitorForDisconnect" -> {
                    IrsMonitorForegroundService.activeConnectedClassId = null
                    IrsMonitorForegroundService.activeConnectedTeacherNo = null
                    IrsMonitorForegroundService.updateManualIrsSession(
                        applicationContext,
                        false,
                        "",
                        "",
                        "",
                    )
                    stopService(Intent(this, IrsMonitorForegroundService::class.java))
                    result.success(true)
                }
                "getDynamicSeedColor" -> {
                    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.S) {
                        result.success(getColor(android.R.color.system_accent1_500))
                    } else {
                        result.success(null)
                    }
                }
                "setScreenBrightness" -> {
                    val brightness = (call.argument<Double>("brightness") ?: 1.0).toFloat().coerceIn(0.01f, 1.0f)
                    runOnUiThread {
                        val lp = window.attributes
                        lp.screenBrightness = brightness
                        window.attributes = lp
                    }
                    result.success(true)
                }
                "resetScreenBrightness" -> {
                    runOnUiThread {
                        val lp = window.attributes
                        lp.screenBrightness = android.view.WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                        window.attributes = lp
                    }
                    result.success(true)
                }
                "setManualIrsSession" -> {
                    val active = call.argument<Boolean>("active") ?: false
                    val courseName = call.argument<String>("courseName") ?: ""
                    val classId = call.argument<String>("classId") ?: ""
                    val teacherNo = call.argument<String>("teacherNo") ?: ""
                    val disconnectAtMillis = call.argument<Number>("disconnectAtMillis")?.toLong() ?: 0L
                    IrsMonitorForegroundService.updateManualIrsSession(
                        applicationContext,
                        active,
                        courseName,
                        classId,
                        teacherNo,
                        disconnectAtMillis,
                    )
                    result.success(true)
                }
                "syncConfig" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val userId = call.argument<String>("userId") ?: ""
                    val windowsJson = call.argument<String>("windowsJson") ?: "[]"
                    try {
                        IrsMonitorConfigStore.save(applicationContext, enabled, userId, windowsJson)
                        IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
                        result.success(
                            mapOf(
                                "isRunning" to IrsMonitorForegroundService.isRunning,
                                "isConnected" to IrsMonitorForegroundService.isMqttConnected,
                                "lastDetectedLabel" to IrsMonitorForegroundService.lastDetectedLabel,
                            ),
                        )
                    } catch (e: Exception) {
                        result.error("SYNC_FAILED", e.message, null)
                    }
                }
                "syncClassReminders" -> {
                    val showPreClassCountdown = call.argument<Boolean>("showPreClassCountdown") ?: false
                    val enableTenMinAlert = call.argument<Boolean>("enableTenMinAlert") ?: false
                    val showInClassStatus = call.argument<Boolean>("showInClassStatus") ?: false
                    val classSlotsJson = call.argument<String>("classSlotsJson") ?: "[]"
                    try {
                        IrsMonitorConfigStore.saveClassReminders(
                            applicationContext,
                            showPreClassCountdown,
                            enableTenMinAlert,
                            showInClassStatus,
                            classSlotsJson,
                        )
                        IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SYNC_CLASS_REMINDERS_FAILED", e.message, null)
                    }
                }
                "getStatus" -> {
                    result.success(
                        mapOf(
                            "isRunning" to IrsMonitorForegroundService.isRunning,
                            "isConnected" to IrsMonitorForegroundService.isMqttConnected,
                            "lastDetectedLabel" to IrsMonitorForegroundService.lastDetectedLabel,
                        ),
                    )
                }
                "consumePendingNotificationPayload" -> {
                    val payload = pendingNotificationPayload
                    pendingNotificationPayload = null
                    result.success(payload)
                }
                "consumePendingTargetRoute" -> {
                    val route = pendingTargetRoute
                    pendingTargetRoute = null
                    result.success(route)
                }
                "startService" -> {
                    val title = call.argument<String>("title") ?: "i高醫 IRS 上課偵測中"
                    val content = call.argument<String>("content") ?: "正在監聽已選擇課程的即時題目"
                    try {
                        IrsMonitorForegroundService.start(applicationContext, title, content)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("START_FAILED", e.message, null)
                    }
                }
                "stopService" -> {
                    try {
                        IrsAlarmScheduler.cancelAlarm(applicationContext)
                        IrsMonitorForegroundService.stop(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("STOP_FAILED", e.message, null)
                    }
                }
                "isRunning" -> {
                    result.success(IrsMonitorForegroundService.isRunning)
                }
                "syncScheduleWidget" -> {
                    val semester = call.argument<String>("semester") ?: ""
                    val coursesJson = call.argument<String>("coursesJson") ?: "[]"
                    val lang = call.argument<String>("lang")
                    try {
                        ScheduleWidgetRenderer.saveSchedule(applicationContext, semester, coursesJson, lang)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_SYNC_FAILED", e.message, null)
                    }
                }
                "setWidgetLocale" -> {
                    val lang = call.argument<String>("lang") ?: ""
                    try {
                        ScheduleWidgetRenderer.setLanguage(applicationContext, lang)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_LOCALE_FAILED", e.message, null)
                    }
                }
                "saveImageToGallery" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName")
                        ?: "IkmuPlus_Schedule_${System.currentTimeMillis()}.png"
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("INVALID_BYTES", "Image bytes are empty", null)
                    } else {
                        try {
                            val saved = savePngToGallery(bytes, fileName)
                            result.success(saved)
                        } catch (e: Exception) {
                            result.error("SAVE_FAILED", e.message, null)
                        }
                    }
                }
                "decodeCharset" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val charsetName = call.argument<String>("charset") ?: "MS950"
                    if (bytes == null || bytes.isEmpty()) {
                        result.success("")
                    } else {
                        try {
                            val cs = java.nio.charset.Charset.forName(charsetName)
                            result.success(String(bytes, cs))
                        } catch (e: Exception) {
                            try {
                                val fallbackCs = java.nio.charset.Charset.forName("Big5")
                                result.success(String(bytes, fallbackCs))
                            } catch (e2: Exception) {
                                result.error("CHARSET_FAILED", e.message, null)
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun savePngToGallery(bytes: ByteArray, fileName: String): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Ikmu Plus")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("MediaStore insert returned null")
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            } ?: throw IllegalStateException("Unable to open MediaStore output stream")
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return "Pictures/Ikmu Plus/$fileName"
        } else {
            val dir = File(
                applicationContext.getExternalFilesDir(Environment.DIRECTORY_PICTURES)
                    ?: applicationContext.filesDir,
                "Ikmu Plus",
            )
            if (!dir.exists()) dir.mkdirs()
            val outFile = File(dir, fileName)
            FileOutputStream(outFile).use { it.write(bytes) }
            return outFile.absolutePath
        }
    }
}
