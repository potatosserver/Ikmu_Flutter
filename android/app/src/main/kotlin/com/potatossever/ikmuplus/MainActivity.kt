package com.potatossever.ikmuplus

import android.annotation.TargetApi
import android.content.ContentValues
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.content.res.Configuration
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.Locale

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "com.potatossever.ikmuplus/irs_monitor"
        const val EXTRA_TARGET_ROUTE = "target_route"
        private const val MAIL_SHORTCUT_ID = "mail_shortcut"
        private const val MAIL_SHORTCUT_ROUTE = "/mail"
    }

    private var methodChannel: MethodChannel? = null
    private var webViewDownloadBridge: WebViewDownloadBridge? = null
    private var pendingNotificationPayload: String? = null
    private var pendingTargetRoute: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        extractLaunchExtras(intent)
        super.onCreate(savedInstanceState)
        refreshPinnedMailShortcutIfPresent()
    }

    override fun onResume() {
        super.onResume()
        // Android 15 dataSync 前景服務達到 6 小時配額上限而暫停時，
        // App 回到前景會重設系統配額，此處自動重新評估並恢復背景 IRS 監控／上課倒數。
        if (IrsMonitorForegroundService.stoppedByQuotaTimeout) {
            IrsMonitorForegroundService.clearQuotaTimeoutFlagAndCancelNotice(applicationContext)
            try {
                IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
            } catch (_: Throwable) {
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val (payload, route) = extractLaunchExtras(intent)
        val channel = methodChannel
        if (!payload.isNullOrEmpty()) {
            pendingTargetRoute = null
            if (channel != null) {
                channel.invokeMethod(
                    "onNotificationTap",
                    payload,
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {
                            if (pendingNotificationPayload == payload) {
                                pendingNotificationPayload = null
                            }
                        }

                        override fun error(
                            errorCode: String,
                            errorMessage: String?,
                            errorDetails: Any?,
                        ) {
                            // 保留待處理資料，待 Flutter 端初始化完成後由 consumePending 讀取
                        }

                        override fun notImplemented() {
                            // Dart 端尚未註冊 handler，保留待處理資料供冷啟動消費
                        }
                    },
                )
            }
        } else if (!route.isNullOrEmpty()) {
            pendingNotificationPayload = null
            if (channel != null) {
                channel.invokeMethod(
                    "onTargetRoute",
                    route,
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {
                            if (pendingTargetRoute == route) {
                                pendingTargetRoute = null
                            }
                        }

                        override fun error(
                            errorCode: String,
                            errorMessage: String?,
                            errorDetails: Any?,
                        ) {
                            // 保留待處理資料，待 Flutter 端初始化完成後由 consumePending 讀取
                        }

                        override fun notImplemented() {
                            // Dart 端尚未註冊 handler，保留待處理資料供冷啟動消費
                        }
                    },
                )
            }
        }
    }

    private fun extractLaunchExtras(intent: Intent?): Pair<String?, String?> {
        // 從系統最近使用清單（Recents）重開 App 時，Android 會重送舊啟動 Intent，應忽略其歷史 extras
        if (intent == null || (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) {
            return null to null
        }
        val payload = intent.getStringExtra(
            IrsMonitorForegroundService.EXTRA_IRS_NOTIFICATION_PAYLOAD,
        )?.trim()?.takeIf { it.isNotEmpty() }
        val route = intent.getStringExtra(EXTRA_TARGET_ROUTE)
            ?.trim()?.takeIf { it.isNotEmpty() }
            ?: when (intent.action) {
                "com.potatossever.ikmuplus.OPEN_SCHEDULE_WIDGET" -> "/schedule"
                "com.potatossever.ikmuplus.OPEN_CLASS_REMINDER" -> "/schedule"
                "com.potatossever.ikmuplus.OPEN_IRS_ALERT" -> "/irs"
                else -> null
            }
        if (payload != null) {
            pendingNotificationPayload = payload
            pendingTargetRoute = null
            Log.d(TAG, "Extracted launch IRS payload (action=${intent.action})")
        } else if (route != null) {
            pendingTargetRoute = route
            pendingNotificationPayload = null
            Log.d(TAG, "Extracted launch target route=$route (action=${intent.action})")
        }
        return payload to route
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        webViewDownloadBridge?.dispose()
        webViewDownloadBridge = WebViewDownloadBridge(this, flutterEngine)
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
                "pinMailShortcut" -> {
                    result.success(pinMailShortcut())
                }
                "getBackgroundMonitorStatus" -> {
                    result.success(
                        mapOf(
                            "isRunning" to IrsMonitorForegroundService.isRunning,
                            "isConnected" to IrsMonitorForegroundService.isMqttConnected,
                            "scheduledActive" to IrsMonitorForegroundService.hasScheduledIrsActive,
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
                        active = false,
                        courseName = "",
                        classId = "",
                        teacherNo = "",
                    )
                    // 改由排程器統一評估，若上課提醒仍啟用則保留鬧鐘與前景服務，不無條件 stopService
                    IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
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
                    val teacherName = call.argument<String>("teacherName") ?: ""
                    val seqno = call.argument<String>("seqno") ?: ""
                    val userId = call.argument<String>("userId") ?: ""
                    val disconnectAtMillis = call.argument<Number>("disconnectAtMillis")?.toLong() ?: 0L
                    IrsMonitorForegroundService.updateManualIrsSession(
                        context = applicationContext,
                        active = active,
                        courseName = courseName,
                        classId = classId,
                        teacherNo = teacherNo,
                        teacherName = teacherName,
                        seqno = seqno,
                        userId = userId,
                        expireAtMillis = disconnectAtMillis,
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
                        refreshPinnedMailShortcutIfPresent()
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

    override fun onDestroy() {
        webViewDownloadBridge?.dispose()
        webViewDownloadBridge = null
        super.onDestroy()
    }

    @TargetApi(Build.VERSION_CODES.O)
    private fun buildMailShortcutInfo(): ShortcutInfo {
        val isEnglish = ScheduleWidgetRenderer.resolveIsEnglish(this)
        val localizedConfig = Configuration(resources.configuration).apply {
            setLocale(if (isEnglish) Locale.ENGLISH else Locale.TRADITIONAL_CHINESE)
        }
        val localizedContext = createConfigurationContext(localizedConfig)
        val shortLabel = localizedContext.getString(R.string.mail_shortcut_short_label)
        val longLabel = localizedContext.getString(R.string.mail_shortcut_long_label)

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_TARGET_ROUTE, MAIL_SHORTCUT_ROUTE)
        }

        return ShortcutInfo.Builder(this, MAIL_SHORTCUT_ID)
            .setShortLabel(shortLabel)
            .setLongLabel(longLabel)
            .setIcon(Icon.createWithResource(this, R.mipmap.ic_mail_shortcut))
            .setIntent(launchIntent)
            .build()
    }

    private fun refreshPinnedMailShortcutIfPresent() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return
        }
        try {
            val shortcutManager = getSystemService(ShortcutManager::class.java) ?: return
            val existingPinned = shortcutManager.pinnedShortcuts
                .firstOrNull { it.id == MAIL_SHORTCUT_ID } ?: return
            if (existingPinned.isEnabled) {
                shortcutManager.updateShortcuts(listOf(buildMailShortcutInfo()))
            }
        } catch (t: Throwable) {
            Log.w(TAG, "Failed to refresh pinned mail shortcut: ${t.message}", t)
        }
    }

    private fun pinMailShortcut(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return false
        }
        return try {
            val shortcutManager = getSystemService(ShortcutManager::class.java)
                ?: return false
            if (!shortcutManager.isRequestPinShortcutSupported) {
                return false
            }

            val shortcutInfo = buildMailShortcutInfo()

            val existingPinned = shortcutManager.pinnedShortcuts
                .firstOrNull { it.id == MAIL_SHORTCUT_ID }
            if (existingPinned != null) {
                if (!existingPinned.isEnabled) {
                    shortcutManager.enableShortcuts(listOf(MAIL_SHORTCUT_ID))
                }
                shortcutManager.updateShortcuts(listOf(shortcutInfo))
                shortcutManager.requestPinShortcut(
                    ShortcutInfo.Builder(this, MAIL_SHORTCUT_ID).build(),
                    null,
                )
            } else {
                shortcutManager.requestPinShortcut(shortcutInfo, null)
            }
        } catch (t: Throwable) {
            Log.w(TAG, "Failed to pin mail shortcut: ${t.message}", t)
            false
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
