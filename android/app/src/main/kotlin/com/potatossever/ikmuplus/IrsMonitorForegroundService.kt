package com.potatossever.ikmuplus

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import org.eclipse.paho.client.mqttv3.IMqttDeliveryToken
import org.eclipse.paho.client.mqttv3.MqttCallbackExtended
import org.eclipse.paho.client.mqttv3.MqttClient
import org.eclipse.paho.client.mqttv3.MqttConnectOptions
import org.eclipse.paho.client.mqttv3.MqttMessage
import org.eclipse.paho.client.mqttv3.persist.MemoryPersistence
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Collections
import java.util.Date
import java.util.LinkedHashSet
import java.util.Locale
import java.util.concurrent.Executors
import kotlin.math.abs

/**
 * 原生 Android IRS 背景監控前景服務：
 * 直接於原生層建立 MQTT 3.1.1 長連線並監聽目前上課中課程（上課前 5 分鐘～下課後 5 分鐘），
 * 不依賴 Flutter UI 存活 — 即使 App 被滑掉關閉或重開機後未開啟 App，仍可接收題目並跳出高優先級通知。
 */
class IrsMonitorForegroundService : Service() {
    companion object {
        private const val TAG = "IrsNativeMonitor"
        private const val BROKER_URI = "tcp://mbms.kmu.edu.tw:1883"

        const val SERVICE_CHANNEL_ID = "irs_bg_monitor_channel"
        const val ALERT_CHANNEL_ID = "irs_question_alerts"
        const val CLASS_ALERT_CHANNEL_ID = "class_reminder_alerts"
        const val SERVICE_NOTIFICATION_ID = 94210
        const val QUOTA_TIMEOUT_NOTIFICATION_ID = 91002

        const val EXTRA_TITLE = "title"
        const val EXTRA_CONTENT = "content"
        const val EXTRA_PROGRESS_MAX = "progress_max"
        const val EXTRA_PROGRESS_CURRENT = "progress_current"
        const val EXTRA_IRS_NOTIFICATION_PAYLOAD = "irs_notification_payload"

        @Volatile
        var activeConnectedClassId: String? = null

        @Volatile
        var activeConnectedTeacherNo: String? = null

        data class OngoingNotificationSpec(
            val title: String,
            val content: String,
            val progressMax: Int = 0,
            val progressCurrent: Int = 0,
        )

        @Volatile
        var isRunning: Boolean = false
            private set

        @Volatile
        var isMqttConnected: Boolean = false
            private set

        @Volatile
        var stoppedByQuotaTimeout: Boolean = false
            private set

        fun clearQuotaTimeoutFlagAndCancelNotice(context: Context) {
            stoppedByQuotaTimeout = false
            try {
                val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                manager?.cancel(QUOTA_TIMEOUT_NOTIFICATION_ID)
            } catch (_: Throwable) {
            }
        }

        @Volatile
        var lastDetectedLabel: String? = null
            private set

        @Volatile
        var hasScheduledIrsActive: Boolean = false
            private set

        @Volatile
        var manualIrsActive: Boolean = false
            private set

        @Volatile
        var manualIrsCourseName: String = ""
            private set

        @Volatile
        var manualIrsClassId: String? = null
            private set

        @Volatile
        var manualIrsTeacherNo: String? = null
            private set

        @Volatile
        var manualIrsTeacherName: String = ""
            private set

        @Volatile
        var manualIrsSeqno: String = ""
            private set

        @Volatile
        var manualIrsUserId: String = ""
            private set

        @Volatile
        var manualIrsExpireAtMillis: Long = 0L
            private set

        /** 手動連線未帶下課時間時的防呆上限（3 小時），避免滑掉 App 後前景服務無限常駐 */
        private const val MANUAL_SESSION_FALLBACK_TTL_MS = 3L * 60L * 60L * 1000L

        fun buildManualWindow(nowMillis: Long = System.currentTimeMillis()): ScheduledIrsWindow? {
            if (!manualIrsActive) return null
            if (manualIrsExpireAtMillis > 0L && nowMillis >= manualIrsExpireAtMillis) {
                return null
            }
            val cid = manualIrsClassId?.trim().orEmpty()
            val tno = manualIrsTeacherNo?.trim().orEmpty()
            if (cid.isEmpty() || tno.isEmpty()) return null
            val cal = java.util.Calendar.getInstance().apply { timeInMillis = nowMillis }
            return ScheduledIrsWindow(
                classId = cid,
                className = manualIrsCourseName.ifEmpty { cid },
                teacherNo = tno,
                teacherName = manualIrsTeacherName,
                seqno = manualIrsSeqno,
                weekday = IrsMonitorConfigStore.toIsoWeekday(cal),
                startMin = 0,
                endMin = 24 * 60 - 1,
            )
        }

        fun hasActiveManualSession(nowMillis: Long = System.currentTimeMillis()): Boolean {
            return buildManualWindow(nowMillis) != null
        }

        fun getEffectiveActiveWindows(
            config: IrsNativeMonitorConfig,
            nowMillis: Long = System.currentTimeMillis(),
        ): List<ScheduledIrsWindow> {
            val scheduled = IrsMonitorConfigStore.getActiveWindows(config, nowMillis)
            val manual = buildManualWindow(nowMillis) ?: return scheduled
            if (scheduled.any { it.key == manual.key }) return scheduled
            return scheduled + manual
        }

        fun shouldKeepServiceRunning(
            config: IrsNativeMonitorConfig,
            nowMillis: Long = System.currentTimeMillis(),
        ): Boolean {
            return IrsMonitorConfigStore.shouldRunForegroundService(config, nowMillis) ||
                hasActiveManualSession(nowMillis)
        }

        private fun resolveEffectiveUserId(config: IrsNativeMonitorConfig): String {
            return config.userId.ifEmpty { manualIrsUserId }
        }

        fun updateManualIrsSession(
            context: Context,
            active: Boolean,
            courseName: String,
            classId: String = "",
            teacherNo: String = "",
            teacherName: String = "",
            seqno: String = "",
            userId: String = "",
            expireAtMillis: Long = 0L,
        ) {
            val now = System.currentTimeMillis()
            val cleanClassId = classId.trim()
            val cleanTeacherNo = teacherNo.trim()
            val hasValidTarget = active && cleanClassId.isNotEmpty() && cleanTeacherNo.isNotEmpty()

            manualIrsActive = hasValidTarget
            manualIrsCourseName = if (hasValidTarget) courseName else ""
            manualIrsClassId = if (hasValidTarget) cleanClassId else null
            manualIrsTeacherNo = if (hasValidTarget) cleanTeacherNo else null
            manualIrsTeacherName = if (hasValidTarget) teacherName.trim() else ""
            manualIrsSeqno = if (hasValidTarget) seqno.trim() else ""
            manualIrsUserId = if (hasValidTarget) userId.trim() else ""
            manualIrsExpireAtMillis = if (hasValidTarget) {
                if (expireAtMillis > now) expireAtMillis else now + MANUAL_SESSION_FALLBACK_TTL_MS
            } else {
                0L
            }

            val config = IrsMonitorConfigStore.load(context)
            val spec = buildUnifiedNotificationSpec(
                context,
                config,
                now,
                isMqttConnected,
            )
            if (isRunning) {
                val intent = Intent(context, IrsMonitorForegroundService::class.java).apply {
                    putExtra(EXTRA_TITLE, spec.title)
                    putExtra(EXTRA_CONTENT, spec.content)
                    putExtra(EXTRA_PROGRESS_MAX, spec.progressMax)
                    putExtra(EXTRA_PROGRESS_CURRENT, spec.progressCurrent)
                }
                try {
                    context.startService(intent)
                } catch (_: Throwable) {
                }
            } else if (hasValidTarget) {
                // 手動連線尚未啟動前景服務時主動啟動，讓手動連線也能透過原生 MQTT 接收並彈出「IRS 新題目」通知
                try {
                    start(
                        context,
                        spec.title,
                        spec.content,
                        spec.progressMax,
                        spec.progressCurrent,
                    )
                } catch (t: Throwable) {
                    Log.w(TAG, "Unable to start foreground service for manual IRS session: ${t.message}")
                }
            }
        }

        fun isEnglishLocale(context: Context): Boolean {
            val saved = context.getSharedPreferences("ikmu_schedule_widget_prefs", Context.MODE_PRIVATE)
                .getString("lang", "")
                .orEmpty()
                .trim()
                .lowercase(Locale.US)
            if (saved == "en") return true
            if (saved == "zh") return false
            return Locale.getDefault().language.lowercase(Locale.US) == "en"
        }

        fun formatMinutesAsTime(totalMinutes: Int): String {
            val hh = (totalMinutes / 60).coerceIn(0, 23)
            val mm = (totalMinutes % 60).coerceIn(0, 59)
            return String.format(Locale.US, "%02d:%02d", hh, mm)
        }

        /**
         * 統一產生極簡純文字兩行＋原生進度條常駐通知規格：
         * - 第一行（粗體標題）：課程名稱（無 Emoji、無多餘 App 名稱前綴）
         * - 第二行（副標一行）：狀態／倒數 · 教室（· IRS 狀態）
         * - 進度條：課前 30 分鐘倒數進度 或 本堂課已上課進度
         */
        fun buildUnifiedNotificationSpec(
            context: Context,
            config: IrsNativeMonitorConfig,
            nowMillis: Long,
            isMqttConnected: Boolean,
        ): OngoingNotificationSpec {
            val isEn = isEnglishLocale(context)
            val activeIrs = IrsMonitorConfigStore.getActiveWindows(config, nowMillis)
            val inClassSlots = IrsMonitorConfigStore.getCurrentInClassSlots(config, nowMillis)
            val upcomingSlots = IrsMonitorConfigStore.getUpcomingPreClassSlots(config, nowMillis)
            val cal = java.util.Calendar.getInstance().apply { timeInMillis = nowMillis }
            val nowMinutes = cal.get(java.util.Calendar.HOUR_OF_DAY) * 60 + cal.get(java.util.Calendar.MINUTE)
            val connLabel = if (isEn) {
                if (isMqttConnected) "connected" else "connecting"
            } else {
                if (isMqttConnected) "已連線" else "連線中"
            }

            // 狀態 4 & 5：目前正在上課中
            if (inClassSlots.isNotEmpty()) {
                val cur = inClassSlots.first()
                val roomPart = if (cur.classroom.isNotEmpty()) " · ${cur.classroom}" else ""
                val totalMin = (cur.endMin - cur.startMin).coerceAtLeast(1)
                val elapsedMin = (nowMinutes - cur.startMin).coerceIn(0, totalMin)
                val remainMin = (cur.endMin - nowMinutes).coerceAtLeast(0)

                val hasIrsActive = activeIrs.isNotEmpty() || hasActiveManualSession(nowMillis)
                val effectiveConnLabel = connLabel

                val content = if (hasIrsActive) {
                    if (isEn) {
                        "In class$roomPart · IRS $effectiveConnLabel"
                    } else {
                        "上課中$roomPart · IRS $effectiveConnLabel"
                    }
                } else {
                    if (isEn) {
                        if (remainMin > 0) "In class$roomPart · $remainMin min left" else "In class$roomPart"
                    } else {
                        if (remainMin > 0) "上課中$roomPart · 剩 $remainMin 分鐘" else "上課中$roomPart"
                    }
                }
                return OngoingNotificationSpec(
                    title = CourseNameFormatter.formatDisplayName(cur.className),
                    content = content,
                    progressMax = totalMin,
                    progressCurrent = elapsedMin,
                )
            }

            // 狀態 1 & 3：距離上課 1..30 分鐘（課前倒數）
            if (upcomingSlots.isNotEmpty()) {
                val next = upcomingSlots.first()
                val minsLeft = (next.startMin - nowMinutes).coerceIn(1, IrsMonitorConfigStore.PRE_CLASS_COUNTDOWN_MINUTES)
                val roomPart = if (next.classroom.isNotEmpty()) " · ${next.classroom}" else ""
                val countdownMax = IrsMonitorConfigStore.PRE_CLASS_COUNTDOWN_MINUTES
                val countdownProgress = (countdownMax - minsLeft).coerceIn(0, countdownMax)

                val hasIrsActive = activeIrs.isNotEmpty() || hasActiveManualSession(nowMillis)
                val effectiveConnLabel = connLabel

                val content = if (hasIrsActive) {
                    if (isEn) {
                        "Starts in $minsLeft min$roomPart · IRS $effectiveConnLabel"
                    } else {
                        "$minsLeft 分鐘後開始$roomPart · IRS $effectiveConnLabel"
                    }
                } else {
                    if (isEn) {
                        "Starts in $minsLeft min$roomPart"
                    } else {
                        "$minsLeft 分鐘後開始$roomPart"
                    }
                }
                return OngoingNotificationSpec(
                    title = CourseNameFormatter.formatDisplayName(next.className),
                    content = content,
                    progressMax = countdownMax,
                    progressCurrent = countdownProgress,
                )
            }

            // 狀態 6：僅 IRS 背景監控（關閉上課中顯示時）
            if (activeIrs.isNotEmpty()) {
                val first = activeIrs.first()
                val firstDisplayName = CourseNameFormatter.formatDisplayName(first.className).ifEmpty { first.classId }
                val title = if (activeIrs.size > 1) {
                    if (isEn) "$firstDisplayName +${activeIrs.size - 1}" else "$firstDisplayName 等 ${activeIrs.size} 門"
                } else {
                    firstDisplayName
                }
                val content = if (isEn) {
                    "IRS monitoring · $connLabel"
                } else {
                    "IRS 監控中 · $connLabel"
                }
                val totalMin = (first.endMin - first.startMin).coerceAtLeast(1)
                val inRange = nowMinutes in first.startMin..first.endMin
                return OngoingNotificationSpec(
                    title = title,
                    content = content,
                    progressMax = if (inRange) totalMin else 0,
                    progressCurrent = if (inRange) (nowMinutes - first.startMin).coerceIn(0, totalMin) else 0,
                )
            }

            // 狀態 7：僅手動連線 IRS（未開背景自動偵測或不在排程課表時段內）
            val manualWin = buildManualWindow(nowMillis)
            if (manualWin != null) {
                val title = CourseNameFormatter.formatDisplayName(manualWin.className).ifEmpty { manualWin.classId }
                val content = if (isEn) {
                    "IRS live · $connLabel"
                } else {
                    "IRS 即時連線 · $connLabel"
                }
                return OngoingNotificationSpec(
                    title = title,
                    content = content,
                )
            }

            return OngoingNotificationSpec(
                title = "Ikmu Plus",
                content = if (isEn) "Monitoring active" else "背景監控中",
            )
        }

        /** 狀態 2：發送「課前 10 分鐘上課提醒」高優先級通知（每天每堂課自動去重僅提醒一次） */
        fun showTenMinClassAlert(context: Context, slot: ScheduledClassSlot) {
            val today = SimpleDateFormat("yyyyMMdd", Locale.US).format(Date())
            val dedupeKey = "${today}_${slot.slotKey}"
            if (!IrsMonitorConfigStore.markTenMinAlertSentIfNew(context, dedupeKey)) {
                return
            }

            val isEn = isEnglishLocale(context)
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if (manager.getNotificationChannel(CLASS_ALERT_CHANNEL_ID) == null) {
                    val channel = NotificationChannel(
                        CLASS_ALERT_CHANNEL_ID,
                        "上課提醒通知",
                        NotificationManager.IMPORTANCE_HIGH,
                    ).apply {
                        description = "上課前 10 分鐘發送提醒通知"
                        enableVibration(true)
                        setSound(
                            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build(),
                        )
                    }
                    manager.createNotificationChannel(channel)
                }
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                action = "com.potatossever.ikmuplus.OPEN_CLASS_REMINDER"
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(MainActivity.EXTRA_TARGET_ROUTE, "/schedule")
            }
            val notifId = abs(dedupeKey.hashCode()) % 50000 + 200000
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val pendingIntent = PendingIntent.getActivity(context, notifId, launchIntent, pendingFlags)

            val startStr = formatMinutesAsTime(slot.startMin)
            val roomPart = if (slot.classroom.isNotEmpty()) " · ${slot.classroom}" else ""
            val title = CourseNameFormatter.formatDisplayName(slot.className)
            val body = if (isEn) {
                "Starts in 10 min$roomPart · $startStr"
            } else {
                "10 分鐘後上課$roomPart · $startStr"
            }

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CLASS_ALERT_CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
                    .setPriority(Notification.PRIORITY_HIGH)
                    .setDefaults(Notification.DEFAULT_ALL)
            }

            val notification = builder
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setSmallIcon(R.drawable.ic_launcher_monochrome)
                .setShowWhen(true)
                .setWhen(System.currentTimeMillis())
                .setAutoCancel(true)
                .setLocalOnly(false)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setCategory(Notification.CATEGORY_REMINDER)
                .setTicker("$title：$body")
                .setContentIntent(pendingIntent)
                .build()

            try {
                manager.notify(notifId, notification)
                Log.i(TAG, "Sent 10-min pre-class alert: $title ($body)")
            } catch (t: Throwable) {
                Log.w(TAG, "Unable to post 10-min class alert (notification permission denied?): ${t.message}")
            }
        }

        fun start(
            context: Context,
            title: String,
            content: String,
            progressMax: Int = 0,
            progressCurrent: Int = 0,
        ) {
            val intent = Intent(context, IrsMonitorForegroundService::class.java).apply {
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_CONTENT, content)
                putExtra(EXTRA_PROGRESS_MAX, progressMax)
                putExtra(EXTRA_PROGRESS_CURRENT, progressCurrent)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            val intent = Intent(context, IrsMonitorForegroundService::class.java)
            context.stopService(intent)
            isRunning = false
            isMqttConnected = false
        }
    }

    private val mqttExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val notifiedQuids = LinkedHashSet<String>()

    @Volatile
    private var mqttClient: MqttClient? = null

    @Volatile
    private var activeWindows: List<ScheduledIrsWindow> = emptyList()

    @Volatile
    private var currentSubscribedKeys: Set<String> = emptySet()

    @Volatile
    private var isStopping: Boolean = false

    @Volatile
    private var lastSubscribedAtMillis: Long = 0L

    @Volatile
    private var isConnecting: Boolean = false

    @Volatile
    private var isReconnectScheduled: Boolean = false

    @Volatile
    private var lastTargetKeys: Set<String> = emptySet()

    private var lastOngoingText: String? = null
    private var timeTickRegistered: Boolean = false

    private fun millisUntilNextMinuteBoundary(): Long {
        val now = System.currentTimeMillis()
        val remainder = now % 60_000L
        // 對齊至下一個整分 :00.050 秒，確保倒數與系統時鐘同步跳分不偏移
        return ((60_000L - remainder) + 50L).coerceIn(250L, 60_100L)
    }

    private val timeTickReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_TIME_TICK && !isStopping) {
                mainHandler.removeCallbacks(windowWatchdog)
                evaluateAndSyncMqtt()
                mainHandler.postDelayed(windowWatchdog, millisUntilNextMinuteBoundary())
            }
        }
    }

    private val windowWatchdog = object : Runnable {
        override fun run() {
            if (isStopping) return
            evaluateAndSyncMqtt()
            mainHandler.postDelayed(this, millisUntilNextMinuteBoundary())
        }
    }

    override fun onCreate() {
        super.onCreate()
        try {
            val filter = IntentFilter(Intent.ACTION_TIME_TICK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(timeTickReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                registerReceiver(timeTickReceiver, filter)
            }
            timeTickRegistered = true
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to register ACTION_TIME_TICK receiver: ${t.message}")
        }
        registerNetworkMonitor()
    }

    @Volatile
    private var reconnectAttempt = 0

    private fun nextReconnectDelayMs(): Long {
        val exp = reconnectAttempt.coerceAtMost(4)
        val delay = (15_000L * (1L shl exp)).coerceAtMost(300_000L)
        if (reconnectAttempt < 4) reconnectAttempt++
        return delay
    }

    private fun scheduleReconnect(delayMs: Long) {
        if (isStopping || activeWindows.isEmpty()) return
        isReconnectScheduled = true
        mainHandler.removeCallbacks(reconnectRunnable)
        mainHandler.postDelayed(reconnectRunnable, delayMs)
    }

    private fun cancelScheduledReconnect() {
        isReconnectScheduled = false
        mainHandler.removeCallbacks(reconnectRunnable)
    }

    private val reconnectRunnable = Runnable {
        isReconnectScheduled = false
        if (!isStopping && activeWindows.isNotEmpty() && !isMqttConnected && !isConnecting) {
            val config = IrsMonitorConfigStore.load(applicationContext)
            val userId = resolveEffectiveUserId(config)
            if ((config.enabled || hasActiveManualSession()) && userId.isNotEmpty()) {
                connectAndSubscribeAsync(userId, activeWindows)
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // 若由系統異常重啟且無 intent（例如省電模式殺掉後重啟），直接安全結束，改由 AlarmScheduler 於下次上課視窗喚醒
        if (intent == null) {
            Log.w(TAG, "onStartCommand called with null intent; stopping cleanly.")
            stopSelf(startId)
            return START_NOT_STICKY
        }

        isStopping = false
        clearQuotaTimeoutFlagAndCancelNotice(applicationContext)
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "Ikmu Plus"
        val content = intent.getStringExtra(EXTRA_CONTENT) ?: "背景監控中"
        val progressMax = intent.getIntExtra(EXTRA_PROGRESS_MAX, 0)
        val progressCurrent = intent.getIntExtra(EXTRA_PROGRESS_CURRENT, 0)
        lastOngoingText = "$title|$content"

        try {
            ensureNotificationChannels()
            val notification = buildOngoingNotification(title, content, progressMax, progressCurrent)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    SERVICE_NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(SERVICE_NOTIFICATION_ID, notification)
            }
        } catch (t: Throwable) {
            // Android 12–15 / Samsung One UI 可能會在背景限制下拋出 ForegroundServiceStartNotAllowedException
            Log.e(TAG, "startForeground rejected by OS; stopping service safely: ${t.message}", t)
            isRunning = false
            isMqttConnected = false
            stopSelf(startId)
            return START_NOT_STICKY
        }
        isRunning = true

        mainHandler.removeCallbacks(windowWatchdog)
        mainHandler.post(windowWatchdog)

        // 使用 START_NOT_STICKY：避免三星 One UI 省電機制殺掉服務後由系統背景重啟觸發 ForegroundServiceStartNotAllowedException
        return START_NOT_STICKY
    }

    /** Android 15 (API 35+) dataSync 前景服務達到 6 小時時間上限時由系統回呼，必須主動呼叫 stopSelf() 否則系統會強制閃退 */
    override fun onTimeout(startId: Int, fgsType: Int) {
        Log.w(TAG, "Foreground service timeout reached (fgsType=$fgsType); stopping gracefully.")
        val config = IrsMonitorConfigStore.load(applicationContext)
        val hadActiveIrs = activeWindows.isNotEmpty() || manualIrsActive
        val hadScheduledWork = hadActiveIrs || IrsMonitorConfigStore.shouldRunForegroundService(config)

        isStopping = true
        isRunning = false
        isMqttConnected = false
        hasScheduledIrsActive = false
        stoppedByQuotaTimeout = true
        activeConnectedClassId = null
        activeConnectedTeacherNo = null
        activeWindows = emptyList()
        currentSubscribedKeys = emptySet()
        lastTargetKeys = emptySet()

        mainHandler.removeCallbacks(windowWatchdog)
        cancelScheduledReconnect()
        disconnectMqttAsync()
        // 保留課表鬧鐘排程（課前 10 分鐘提醒由 BroadcastReceiver 直接發送，不依賴前景服務配額）
        IrsAlarmScheduler.scheduleNextAlarmOnly(applicationContext)
        if (hadScheduledWork) {
            showQuotaTimeoutNotification(hadActiveIrs)
        }
        stopSelf(startId)
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // 使用者從多工清單滑掉 App 時僅確保下次課表鬧鐘已排程，不在此處呼叫 startForegroundService 避免背景啟動異常
        super.onTaskRemoved(rootIntent)
        IrsAlarmScheduler.scheduleNextAlarmOnly(applicationContext)
    }

    override fun onDestroy() {
        isStopping = true
        isRunning = false
        isMqttConnected = false
        hasScheduledIrsActive = false
        if (timeTickRegistered) {
            try {
                unregisterReceiver(timeTickReceiver)
            } catch (_: Throwable) {
            }
            timeTickRegistered = false
        }
        mainHandler.removeCallbacks(windowWatchdog)
        cancelScheduledReconnect()
        unregisterNetworkMonitor()
        disconnectMqttAsync()
        mqttExecutor.shutdown()
        super.onDestroy()
    }

    private fun evaluateAndSyncMqtt() {
        val now = System.currentTimeMillis()
        if (manualIrsActive && manualIrsExpireAtMillis > 0L && now >= manualIrsExpireAtMillis) {
            manualIrsActive = false
            manualIrsCourseName = ""
            manualIrsClassId = null
            manualIrsTeacherNo = null
            manualIrsTeacherName = ""
            manualIrsSeqno = ""
            manualIrsUserId = ""
            manualIrsExpireAtMillis = 0L
        }
        val config = IrsMonitorConfigStore.load(applicationContext)

        // 檢查是否到達「課前 10 分鐘上課提醒」時間點
        val tenMinAlerts = IrsMonitorConfigStore.getTenMinAlertSlots(config, now)
        for (slot in tenMinAlerts) {
            showTenMinClassAlert(applicationContext, slot)
        }

        if (!shouldKeepServiceRunning(config, now)) {
            Log.i(TAG, "No active IRS or class reminder windows right now; stopping service & scheduling next alarm.")
            hasScheduledIrsActive = false
            activeWindows = emptyList()
            currentSubscribedKeys = emptySet()
            lastTargetKeys = emptySet()
            reconnectAttempt = 0
            cancelScheduledReconnect()
            disconnectMqttAsync()
            val nextBoundary = IrsMonitorConfigStore.computeNextBoundaryMillis(config, now)
            if (nextBoundary != null) {
                IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
            } else {
                IrsAlarmScheduler.cancelAlarm(applicationContext)
            }
            stopSelf()
            return
        }

        val spec = buildUnifiedNotificationSpec(
            context = applicationContext,
            config = config,
            nowMillis = now,
            isMqttConnected = isMqttConnected,
        )
        lastOngoingText = "${spec.title}|${spec.content}"
        updateOngoingNotification(spec.title, spec.content, spec.progressMax, spec.progressCurrent)

        val scheduledActive = IrsMonitorConfigStore.getActiveWindows(config, now)
        hasScheduledIrsActive = scheduledActive.isNotEmpty()
        val nowActive = getEffectiveActiveWindows(config, now)
        val newKeys = nowActive.map { it.key }.toSet()
        activeWindows = nowActive

        if (nowActive.isEmpty()) {
            // 僅處於課前倒數／上課中提醒且無需 IRS 監控時，不佔用 MQTT 連線
            lastTargetKeys = emptySet()
            reconnectAttempt = 0
            cancelScheduledReconnect()
            if (mqttClient != null || isMqttConnected) {
                disconnectMqttAsync()
            }
            return
        }

        val effectiveUserId = resolveEffectiveUserId(config)
        if (effectiveUserId.isEmpty()) {
            return
        }

        val client = mqttClient
        if (client != null && client.isConnected && currentSubscribedKeys == newKeys) {
            return
        }
        // 目標課程未變動且正在連線或已排程指數退避重連時，不打斷既有退避排程
        if ((isConnecting || isReconnectScheduled) && lastTargetKeys == newKeys) {
            return
        }
        if (lastTargetKeys != newKeys) {
            reconnectAttempt = 0
            cancelScheduledReconnect()
        }
        lastTargetKeys = newKeys
        connectAndSubscribeAsync(effectiveUserId, nowActive)
    }

    private fun connectAndSubscribeAsync(userId: String, targets: List<ScheduledIrsWindow>) {
        mqttExecutor.execute {
            if (isStopping) return@execute
            isConnecting = true
            cancelScheduledReconnect()
            try {
                disconnectClientInternal()
                // MQTT 3.1/3.1.1 clientId 上限 23 字元（避免舊版 Broker 拒絕連線）
                val ts = SimpleDateFormat("HHmmss", Locale.US).format(Date())
                val uidShort = userId.takeLast(10)
                val clientId = "nbg${uidShort}_$ts"
                val client = MqttClient(BROKER_URI, clientId, MemoryPersistence())
                val options = MqttConnectOptions().apply {
                    isCleanSession = true
                    keepAliveInterval = 60
                    connectionTimeout = 10
                    // 關閉 Paho 內建自動重連，統一由指數退避 reconnectRunnable 控制，避免雙重重連互相搶佔 clientId
                    isAutomaticReconnect = false
                }

                client.setCallback(object : MqttCallbackExtended {
                    override fun connectComplete(reconnect: Boolean, serverURI: String?) {
                        if (client !== mqttClient) return
                        isMqttConnected = true
                        reconnectAttempt = 0
                        cancelScheduledReconnect()
                        Log.i(TAG, "MQTT connected (reconnect=$reconnect, id=$clientId): $serverURI")
                        cancelConnectionAlertNotification()
                        refreshOngoingNotificationQuietly()
                    }

                    override fun connectionLost(cause: Throwable?) {
                        if (client !== mqttClient) return
                        isMqttConnected = false
                        Log.w(TAG, "MQTT connection lost: ${cause?.message}")
                        refreshOngoingNotificationQuietly()
                        if (!isStopping && !isConnecting && activeWindows.isNotEmpty()) {
                            val delayMs = nextReconnectDelayMs()
                            val delaySec = delayMs / 1000L
                            val isEn = isEnglishLocale(applicationContext)
                            val detail = cause?.message?.takeIf { it.isNotBlank() }
                                ?: if (isEn) "Connection interrupted, retrying in ${delaySec}s." else "連線已中斷，將於 $delaySec 秒後自動重連。"
                            showConnectionAlertNotification(
                                title = if (isEn) "IRS Monitor Disconnected" else "IRS 背景監控斷線警告",
                                detail = detail,
                            )
                            scheduleReconnect(delayMs)
                        }
                    }

                    override fun messageArrived(topic: String?, message: MqttMessage?) {
                        if (client !== mqttClient) return
                        if (topic == null || message == null) return
                        val payload = String(message.payload, Charsets.UTF_8)
                        Log.i(TAG, "MQTT messageArrived topic=$topic retained=${message.isRetained} len=${payload.length}")
                        handleIncomingMessage(topic, payload, message.isRetained)
                    }

                    override fun deliveryComplete(token: IMqttDeliveryToken?) {}
                })

                mqttClient = client
                client.connect(options)
                isMqttConnected = client.isConnected
                if (client.isConnected) {
                    reconnectAttempt = 0
                    cancelConnectionAlertNotification()
                    subscribeTargetsInternal(client, targets)
                    refreshOngoingNotificationQuietly()
                }
            } catch (e: Exception) {
                isMqttConnected = false
                Log.e(TAG, "MQTT connect error: ${e.message}")
                if (!isStopping && activeWindows.isNotEmpty()) {
                    val delayMs = nextReconnectDelayMs()
                    val isEn = isEnglishLocale(applicationContext)
                    val reason = e.message?.takeIf { it.isNotBlank() }
                        ?: if (isEn) "Unable to reach IRS server." else "無法連線至 IRS 伺服器，請檢查網路狀態。"
                    showConnectionAlertNotification(
                        title = if (isEn) "IRS Monitor Connection Failed" else "IRS 背景監控無法連線",
                        detail = reason,
                    )
                    scheduleReconnect(delayMs)
                }
            } finally {
                isConnecting = false
            }
        }
    }

    private fun subscribeTargetsInternal(client: MqttClient, targets: List<ScheduledIrsWindow>) {
        if (!client.isConnected || targets.isEmpty()) return
        try {
            val topics = mutableListOf<String>()
            val qos = mutableListOf<Int>()
            for (w in targets) {
                topics.add(w.quickTopic)
                qos.add(1)
                topics.add(w.normalTopic)
                qos.add(1)
            }
            client.subscribe(topics.toTypedArray(), qos.toIntArray())
            currentSubscribedKeys = targets.map { it.key }.toSet()
            lastSubscribedAtMillis = System.currentTimeMillis()
            isMqttConnected = true
            activeConnectedClassId = targets.firstOrNull()?.classId
            activeConnectedTeacherNo = targets.firstOrNull()?.teacherNo
            Log.i(TAG, "Subscribed to ${topics.size} topics: $topics")
        } catch (e: Exception) {
            Log.e(TAG, "MQTT subscribe failed: ${e.message}")
            if (!isStopping) {
                val isEn = isEnglishLocale(applicationContext)
                showConnectionAlertNotification(
                    title = if (isEn) "IRS Subscription Error" else "IRS 監控訂閱異常",
                    detail = e.message?.takeIf { it.isNotBlank() }
                        ?: if (isEn) "Failed to subscribe to IRS topics." else "無法訂閱課程即時頻道，請確認網路連線。",
                )
            }
        }
    }

    private fun disconnectMqttAsync() {
        if (mqttExecutor.isShutdown) return
        mqttExecutor.execute { disconnectClientInternal() }
    }

    private fun disconnectClientInternal() {
        val old = mqttClient
        mqttClient = null
        isMqttConnected = false
        activeConnectedClassId = null
        activeConnectedTeacherNo = null
        currentSubscribedKeys = emptySet()
        if (old != null) {
            try {
                old.setCallback(null)
                if (old.isConnected) {
                    old.disconnectForcibly(1000, 1000)
                }
                old.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun handleIncomingMessage(topic: String, payload: String, isRetained: Boolean) {
        try {
            val rawJson = JSONObject(payload)
            val msgType = rawJson.optString("msgType", "").trim()
            if (msgType != "0" && msgType != "99") return

            val course = activeWindows.firstOrNull {
                topic == it.quickTopic || topic == it.normalTopic
            } ?: return

            val questionMap = rawJson.optJSONObject("question") ?: rawJson

            // 檢查是否為已過期舊題；高醫後端發題本身會帶 retain=true，
            // 因此僅在「已逾時」或「剛訂閱 2 秒內收到且完全沒有有效時間戳」時才略過，避免漏掉真正的即時題目。
            if (isStaleOrExpiredQuestion(rawJson, questionMap, isRetained)) {
                Log.d(TAG, "Ignored stale/expired question for ${course.className}")
                return
            }

            // 檢查 seqList（對齊官方 IRSActivity.java）
            if (course.seqno.isNotEmpty()) {
                val seqListVal = questionMap.opt("seqList") ?: rawJson.opt("seqList")
                when (seqListVal) {
                    is String -> {
                        val trimmed = seqListVal.trim()
                        if (trimmed.isNotEmpty() && trimmed != "null" && !trimmed.contains(course.seqno)) {
                            return
                        }
                    }
                    is JSONArray -> {
                        if (seqListVal.length() > 0) {
                            var matched = false
                            for (i in 0 until seqListVal.length()) {
                                if (seqListVal.optString(i) == course.seqno) {
                                    matched = true
                                    break
                                }
                            }
                            if (!matched) return
                        }
                    }
                }
            }

            val quid = sequenceOf(
                questionMap.optString("questionId", ""),
                questionMap.optString("quid", ""),
                rawJson.optString("quid", ""),
            ).firstOrNull { it.isNotEmpty() }.orEmpty()

            val dedupeKey = if (quid.isNotEmpty()) {
                "${course.key}_$quid"
            } else {
                "${course.key}_${payload.hashCode()}"
            }

            synchronized(notifiedQuids) {
                if (notifiedQuids.contains(dedupeKey)) return
                notifiedQuids.add(dedupeKey)
                if (notifiedQuids.size > 100) {
                    val first = notifiedQuids.first()
                    notifiedQuids.remove(first)
                }
            }

            val preview = extractQuestionPreview(questionMap, msgType)
            val nowText = SimpleDateFormat("HH:mm", Locale.US).format(Date())
            val displayCourseName = CourseNameFormatter.formatDisplayName(course.className).ifEmpty { course.classId }
            lastDetectedLabel = "$nowText · $displayCourseName"

            showQuestionAlertNotification(course, quid, preview)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to parse MQTT payload: ${e.message}")
        }
    }

    private fun isStaleOrExpiredQuestion(
        rawJson: JSONObject,
        questionMap: JSONObject,
        isRetained: Boolean,
    ): Boolean {
        val nowMillis = System.currentTimeMillis()
        var hasValidTimestamp = false

        val rawEndTime = questionMap.optString("endTime", "").ifEmpty { rawJson.optString("endTime", "") }
        if (rawEndTime.isNotBlank() && rawEndTime != "null") {
            val endAt = parseIrsDateTimeMillis(rawEndTime)
            if (endAt != null) {
                hasValidTimestamp = true
                if (endAt < nowMillis) {
                    return true
                }
            }
        }

        val rawTime = sequenceOf(
            questionMap.optString("sendTime", ""),
            rawJson.optString("sendTime", ""),
            questionMap.optString("createTime", ""),
            rawJson.optString("createTime", ""),
            rawJson.optString("serverTime", ""),
        ).firstOrNull { it.isNotBlank() && it != "null" }

        if (rawTime != null) {
            val sentAt = parseIrsDateTimeMillis(rawTime)
            if (sentAt != null) {
                hasValidTimestamp = true
                val diffSeconds = (nowMillis - sentAt) / 1000L
                val periodStr = questionMap.optString("period", rawJson.optString("period", "")).trim()
                val period = periodStr.toIntOrNull() ?: -1
                if (period > 0 && diffSeconds > period + 60) return true
                if (diffSeconds > 600) return true
            }
        }

        // 若剛訂閱 2 秒內收到 Broker 保留訊息且完全無法判斷時間，視為舊殘留略過；
        // 但若已訂閱超過 2 秒（老師剛按下發題）或帶有未過期 endTime，一律正常通知。
        if (isRetained && !hasValidTimestamp && (nowMillis - lastSubscribedAtMillis) < 2_500L) {
            return true
        }
        return false
    }

    private fun parseIrsDateTimeMillis(raw: String): Long? {
        val s = raw.trim()
        if (s.isEmpty()) return null
        val patterns = listOf(
            "yyyy/MM/dd HH:mm:ss",
            "yyyy-MM-dd HH:mm:ss",
            "yyyyMMddHHmmss",
            "yyyy/MM/dd HH:mm",
            "yyyy-MM-dd HH:mm",
        )
        for (p in patterns) {
            try {
                val sdf = SimpleDateFormat(p, Locale.US).apply { isLenient = false }
                val date = sdf.parse(s)
                if (date != null) return date.time
            } catch (_: Exception) {
            }
        }
        return null
    }

    private fun extractQuestionPreview(questionMap: JSONObject, msgType: String): String {
        val keys = listOf("description", "questionContent", "title", "quText", "question", "content")
        for (k in keys) {
            val v = questionMap.optString(k, "").trim()
            if (v.isNotEmpty() && v != "null") return v
        }
        return if (msgType == "99") {
            "老師已發佈隨堂測驗試卷，點擊立即前往作答"
        } else {
            "老師已推送新的 IRS 題目，點擊立即前往作答"
        }
    }

    private fun showQuestionAlertNotification(
        course: ScheduledIrsWindow,
        quid: String,
        preview: String,
    ) {
        ensureNotificationChannels()

        val payloadJson = JSONObject().apply {
            put("classId", course.classId)
            put("teacherNo", course.teacherNo)
            put("className", course.className)
            put("teacherName", course.teacherName)
            if (course.seqno.isNotEmpty()) put("seqno", course.seqno)
            if (quid.isNotEmpty()) put("quid", quid)
        }.toString()

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            action = "com.potatossever.ikmuplus.OPEN_IRS_QUESTION"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_IRS_NOTIFICATION_PAYLOAD, payloadJson)
        }

        val notifId = abs((quid.ifEmpty { System.currentTimeMillis().toString() }).hashCode()) % 100000 + 1000
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, notifId, launchIntent, pendingFlags)

        val isEn = isEnglishLocale(applicationContext)
        val courseLabel = CourseNameFormatter.formatDisplayName(course.className).ifEmpty { course.classId }
        val title = if (isEn) "New IRS Quiz · $courseLabel" else "IRS 新題目 · $courseLabel"

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, ALERT_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setPriority(Notification.PRIORITY_HIGH)
                .setDefaults(Notification.DEFAULT_ALL)
        }

        val notification = builder
            .setContentTitle(title)
            .setContentText(preview)
            .setStyle(Notification.BigTextStyle().bigText(preview))
            .setSmallIcon(R.drawable.ic_launcher_monochrome)
            .setShowWhen(true)
            .setWhen(System.currentTimeMillis())
            .setAutoCancel(true)
            .setLocalOnly(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_MESSAGE)
            .setTicker("$title：$preview")
            .setContentIntent(pendingIntent)
            .build()

        try {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(notifId, notification)
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to post IRS question alert: ${t.message}")
        }
    }

    private var lastConnectionAlertMillis: Long = 0L

    private fun showConnectionAlertNotification(title: String, detail: String) {
        val now = System.currentTimeMillis()
        if (now - lastConnectionAlertMillis < 30_000L) return
        lastConnectionAlertMillis = now

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            action = "com.potatossever.ikmuplus.OPEN_IRS_ALERT"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(MainActivity.EXTRA_TARGET_ROUTE, "/irs")
        }
        val piFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        val pendingIntent = PendingIntent.getActivity(this, 91001, launchIntent, piFlags)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, ALERT_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setPriority(Notification.PRIORITY_HIGH)
                .setDefaults(Notification.DEFAULT_ALL)
        }

        val notification = builder
            .setContentTitle(title)
            .setContentText(detail)
            .setStyle(Notification.BigTextStyle().bigText(detail))
            .setSmallIcon(R.drawable.ic_launcher_monochrome)
            .setShowWhen(true)
            .setWhen(now)
            .setAutoCancel(true)
            .setLocalOnly(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_MESSAGE)
            .setTicker("$title：$detail")
            .setContentIntent(pendingIntent)
            .build()

        try {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(91001, notification)
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to post IRS connection alert: ${t.message}")
        }
    }

    private fun cancelConnectionAlertNotification() {
        lastConnectionAlertMillis = 0L
        try {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.cancel(91001)
        } catch (_: Throwable) {
        }
    }

    /** Android 15 滿堂日達 dataSync 6 小時上限時提示使用者：點開 App 回前景即可重設配額並恢復監控 */
    private fun showQuotaTimeoutNotification(hadActiveIrs: Boolean) {
        try {
            ensureNotificationChannels()
            val isEn = isEnglishLocale(applicationContext)
            val title = if (isEn) {
                "Background Monitor Paused (6h Limit)"
            } else {
                "背景監控已達系統 6 小時上限"
            }
            val detail = if (isEn) {
                if (hadActiveIrs) {
                    "Android paused background IRS monitoring after 6 hours. Tap to open the app and resume (10-min class alerts remain active)."
                } else {
                    "Android paused the ongoing class countdown after 6 hours. Tap to open the app and resume (10-min class alerts remain active)."
                }
            } else {
                if (hadActiveIrs) {
                    "Android 系統已暫停背景 IRS 監控，點此開啟 App 即可重設配額並恢復監控（課前 10 分鐘提醒仍會正常運作）。"
                } else {
                    "Android 系統已暫停常駐上課倒數，點此開啟 App 即可重設配額並恢復顯示（課前 10 分鐘提醒仍會正常運作）。"
                }
            }

            val targetRoute = if (hadActiveIrs) "/irs" else "/schedule"
            val launchIntent = Intent(this, MainActivity::class.java).apply {
                action = "com.potatossever.ikmuplus.OPEN_QUOTA_RESUME"
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra(MainActivity.EXTRA_TARGET_ROUTE, targetRoute)
            }
            val piFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
            val pendingIntent = PendingIntent.getActivity(
                this,
                QUOTA_TIMEOUT_NOTIFICATION_ID,
                launchIntent,
                piFlags,
            )

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(this, ALERT_CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
                    .setPriority(Notification.PRIORITY_HIGH)
                    .setDefaults(Notification.DEFAULT_ALL)
            }

            val notification = builder
                .setContentTitle(title)
                .setContentText(detail)
                .setStyle(Notification.BigTextStyle().bigText(detail))
                .setSmallIcon(R.drawable.ic_launcher_monochrome)
                .setShowWhen(true)
                .setWhen(System.currentTimeMillis())
                .setAutoCancel(true)
                .setLocalOnly(false)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setCategory(Notification.CATEGORY_MESSAGE)
                .setTicker("$title：$detail")
                .setContentIntent(pendingIntent)
                .build()

            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(QUOTA_TIMEOUT_NOTIFICATION_ID, notification)
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to post quota timeout notification: ${t.message}")
        }
    }

    private var networkCallback: ConnectivityManager.NetworkCallback? = null
    private val activeNetworks = Collections.synchronizedSet(mutableSetOf<Network>())

    @Volatile
    private var currentDefaultNetwork: Network? = null

    /** 檢查目前是否有可用網際網路（包含 VPN 網路，避免 VPN 使用者被誤判離線） */
    private fun hasUsableInternet(cm: ConnectivityManager): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val active = cm.activeNetwork ?: return false
                val caps = cm.getNetworkCapabilities(active) ?: return false
                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            } else {
                activeNetworks.isNotEmpty()
            }
        } catch (_: Throwable) {
            true
        }
    }

    private fun triggerImmediateReconnectIfNeeded() {
        cancelConnectionAlertNotification()
        if (!isStopping && activeWindows.isNotEmpty() && !isMqttConnected && !isConnecting) {
            reconnectAttempt = 0
            cancelScheduledReconnect()
            isReconnectScheduled = true
            mainHandler.post(reconnectRunnable)
        }
    }

    private fun notifyNetworkLostIfOffline(cm: ConnectivityManager) {
        if (hasUsableInternet(cm)) return
        if (!isStopping && (activeWindows.isNotEmpty() || manualIrsActive)) {
            isMqttConnected = false
            refreshOngoingNotificationQuietly()
            val isEn = isEnglishLocale(applicationContext)
            showConnectionAlertNotification(
                title = if (isEn) "IRS Network Disconnected" else "IRS 網路中斷警告",
                detail = if (isEn) {
                    "Network connection lost. Waiting to reconnect."
                } else {
                    "偵測到網路已中斷，IRS 監控暫停中，網路恢復後將自動重連。"
                },
            )
        }
    }

    private fun registerNetworkMonitor() {
        try {
            val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                // API 24+ 使用 registerDefaultNetworkCallback：原生涵蓋 Wi-Fi、行動網路與 VPN，
                // 不再受 NET_CAPABILITY_NOT_VPN 限制而誤判 VPN 離線，也能在切換 VPN 時即時觸發重連。
                val cb = object : ConnectivityManager.NetworkCallback() {
                    override fun onAvailable(network: Network) {
                        currentDefaultNetwork = network
                        triggerImmediateReconnectIfNeeded()
                    }

                    override fun onCapabilitiesChanged(
                        network: Network,
                        networkCapabilities: NetworkCapabilities,
                    ) {
                        if (networkCapabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
                            (networkCapabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) ||
                                networkCapabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN))
                        ) {
                            currentDefaultNetwork = network
                            triggerImmediateReconnectIfNeeded()
                        }
                    }

                    override fun onLost(network: Network) {
                        if (currentDefaultNetwork == null || currentDefaultNetwork == network) {
                            currentDefaultNetwork = null
                            notifyNetworkLostIfOffline(cm)
                        }
                    }
                }
                cm.registerDefaultNetworkCallback(cb)
                networkCallback = cb
            } else {
                // API 21–23 移去預設的 NOT_VPN 限制，同樣允許 VPN 網路計入可用連線
                val request = NetworkRequest.Builder()
                    .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                    .removeCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
                    .build()
                val cb = object : ConnectivityManager.NetworkCallback() {
                    override fun onAvailable(network: Network) {
                        activeNetworks.add(network)
                        triggerImmediateReconnectIfNeeded()
                    }

                    override fun onLost(network: Network) {
                        activeNetworks.remove(network)
                        if (activeNetworks.isEmpty()) {
                            notifyNetworkLostIfOffline(cm)
                        }
                    }
                }
                cm.registerNetworkCallback(request, cb)
                networkCallback = cb
            }
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to register network monitor: ${t.message}")
        }
    }

    private fun unregisterNetworkMonitor() {
        activeNetworks.clear()
        currentDefaultNetwork = null
        val cb = networkCallback ?: return
        networkCallback = null
        try {
            val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return
            cm.unregisterNetworkCallback(cb)
        } catch (_: Throwable) {
        }
    }

    private fun refreshOngoingNotificationQuietly() {
        if (isStopping) return
        val now = System.currentTimeMillis()
        val config = IrsMonitorConfigStore.load(applicationContext)
        if (!shouldKeepServiceRunning(config, now)) return
        val spec = buildUnifiedNotificationSpec(
            context = applicationContext,
            config = config,
            nowMillis = now,
            isMqttConnected = isMqttConnected,
        )
        mainHandler.post {
            if (!isStopping && isRunning) {
                updateOngoingNotification(spec.title, spec.content, spec.progressMax, spec.progressCurrent)
            }
        }
    }

    private fun updateOngoingNotification(
        title: String,
        content: String,
        progressMax: Int = 0,
        progressCurrent: Int = 0,
    ) {
        try {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(
                SERVICE_NOTIFICATION_ID,
                buildOngoingNotification(title, content, progressMax, progressCurrent),
            )
        } catch (t: Throwable) {
            Log.w(TAG, "Unable to update ongoing notification: ${t.message}")
        }
    }

    private fun ensureNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (manager.getNotificationChannel(SERVICE_CHANNEL_ID) == null) {
                val serviceChannel = NotificationChannel(
                    SERVICE_CHANNEL_ID,
                    "IRS 背景偵測服務",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "在上課期間持續偵測已選擇課程的 IRS 即時題目"
                    setShowBadge(false)
                }
                manager.createNotificationChannel(serviceChannel)
            }

            if (manager.getNotificationChannel(ALERT_CHANNEL_ID) == null) {
                val alertChannel = NotificationChannel(
                    ALERT_CHANNEL_ID,
                    "IRS 即時題目提醒",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = "背景偵測到課程發佈新的 IRS 即時題目時發出提醒通知"
                    enableVibration(true)
                    setSound(
                        RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                }
                manager.createNotificationChannel(alertChannel)
            }
        }
    }

    private fun buildOngoingNotification(
        title: String,
        content: String,
        progressMax: Int = 0,
        progressCurrent: Int = 0,
    ): Notification {
        val targetRoute = if (activeWindows.isNotEmpty() || manualIrsActive || isMqttConnected) "/irs" else "/schedule"
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            action = "com.potatossever.ikmuplus.OPEN_ONGOING_MONITOR"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(MainActivity.EXTRA_TARGET_ROUTE, targetRoute)
        }
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, SERVICE_NOTIFICATION_ID, launchIntent, pendingFlags)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, SERVICE_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        builder
            .setContentTitle(title)
            .setContentText(content)
            .setSmallIcon(R.drawable.ic_launcher_monochrome)
            .setShowWhen(true)
            .setWhen(System.currentTimeMillis())
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setLocalOnly(true)
            .setCategory(Notification.CATEGORY_STATUS)
            .setGroup("ikmu_ongoing_service")
            .setContentIntent(pendingIntent)
        if (progressMax > 0) {
            builder.setProgress(progressMax, progressCurrent.coerceIn(0, progressMax), false)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }
}
