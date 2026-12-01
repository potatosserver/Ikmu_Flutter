package com.potatossever.ikmuplus

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.RingtoneManager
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
        const val SERVICE_NOTIFICATION_ID = 94210

        const val EXTRA_TITLE = "title"
        const val EXTRA_CONTENT = "content"
        const val EXTRA_IRS_NOTIFICATION_PAYLOAD = "irs_notification_payload"

        @Volatile
        var isRunning: Boolean = false
            private set

        @Volatile
        var isMqttConnected: Boolean = false
            private set

        @Volatile
        var lastDetectedLabel: String? = null
            private set

        fun start(context: Context, title: String, content: String) {
            val intent = Intent(context, IrsMonitorForegroundService::class.java).apply {
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_CONTENT, content)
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

    private var lastOngoingText: String? = null

    private val windowWatchdog = object : Runnable {
        override fun run() {
            if (isStopping) return
            evaluateAndSyncMqtt()
            mainHandler.postDelayed(this, 60_000L)
        }
    }

    private val reconnectRunnable = Runnable {
        if (!isStopping && activeWindows.isNotEmpty()) {
            val config = IrsMonitorConfigStore.load(applicationContext)
            if (config.enabled && config.userId.isNotEmpty()) {
                connectAndSubscribeAsync(config.userId, activeWindows)
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        isStopping = false
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "Ikmu Plus IRS 上課偵測中"
        val content = intent?.getStringExtra(EXTRA_CONTENT) ?: "正在監聽已選擇課程的即時題目"
        lastOngoingText = "$title|$content"

        ensureNotificationChannels()
        val notification = buildOngoingNotification(title, content)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                SERVICE_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
            )
        } else {
            startForeground(SERVICE_NOTIFICATION_ID, notification)
        }
        isRunning = true

        mainHandler.removeCallbacks(windowWatchdog)
        mainHandler.post(windowWatchdog)

        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // 使用者從多工清單滑掉 App 時不停止監控，並確保下次課表鬧鐘仍已排程
        super.onTaskRemoved(rootIntent)
        val config = IrsMonitorConfigStore.load(applicationContext)
        if (config.enabled && config.windows.isNotEmpty()) {
            val nextBoundary = IrsMonitorConfigStore.computeNextBoundaryMillis(config)
            if (nextBoundary != null) {
                IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
            }
        }
    }

    override fun onDestroy() {
        isStopping = true
        isRunning = false
        isMqttConnected = false
        mainHandler.removeCallbacks(windowWatchdog)
        mainHandler.removeCallbacks(reconnectRunnable)
        disconnectMqttAsync()
        mqttExecutor.shutdown()
        super.onDestroy()
    }

    private fun evaluateAndSyncMqtt() {
        val config = IrsMonitorConfigStore.load(applicationContext)
        val nowActive = IrsMonitorConfigStore.getActiveWindows(config)
        if (nowActive.isEmpty()) {
            Log.i(TAG, "No active class windows right now; stopping service & scheduling next alarm.")
            activeWindows = emptyList()
            currentSubscribedKeys = emptySet()
            disconnectMqttAsync()
            // 重新排程下一堂課的鬧鐘後自行結束
            val nextBoundary = IrsMonitorConfigStore.computeNextBoundaryMillis(config)
            if (nextBoundary != null) {
                IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)
            } else {
                IrsAlarmScheduler.cancelAlarm(applicationContext)
            }
            stopSelf()
            return
        }

        val names = nowActive.take(2).joinToString("、") { it.className }
        val suffix = if (nowActive.size > 2) " 等 ${nowActive.size} 門課程" else ""
        val nowTime = SimpleDateFormat("HH:mm", Locale.US).format(Date())
        val connLabel = if (isMqttConnected) "已連線" else "連線中"
        val ongoingTitle = "Ikmu Plus IRS 上課偵測中"
        val ongoingContent = "監控中：$names$suffix（$connLabel · $nowTime）"
        lastOngoingText = "$ongoingTitle|$ongoingContent"
        updateOngoingNotification(ongoingTitle, ongoingContent)

        val newKeys = nowActive.map { it.key }.toSet()
        activeWindows = nowActive

        val client = mqttClient
        if (client != null && client.isConnected && currentSubscribedKeys == newKeys) {
            return
        }
        connectAndSubscribeAsync(config.userId, nowActive)
    }

    private fun connectAndSubscribeAsync(userId: String, targets: List<ScheduledIrsWindow>) {
        mqttExecutor.execute {
            if (isStopping) return@execute
            try {
                disconnectClientInternal()
                // MQTT 3.1/3.1.1 clientId 上限 23 字元（避免舊版 Broker 拒絕連線）
                val ts = SimpleDateFormat("HHmmss", Locale.US).format(Date())
                val uidShort = userId.takeLast(10)
                val clientId = "bg${uidShort}_$ts"
                val client = MqttClient(BROKER_URI, clientId, MemoryPersistence())
                val options = MqttConnectOptions().apply {
                    isCleanSession = true
                    keepAliveInterval = 60
                    connectionTimeout = 10
                    isAutomaticReconnect = true
                }

                client.setCallback(object : MqttCallbackExtended {
                    override fun connectComplete(reconnect: Boolean, serverURI: String?) {
                        isMqttConnected = true
                        Log.i(TAG, "MQTT connected (reconnect=$reconnect, id=$clientId): $serverURI")
                        subscribeTargetsInternal(client, activeWindows)
                        refreshOngoingNotificationQuietly()
                    }

                    override fun connectionLost(cause: Throwable?) {
                        isMqttConnected = false
                        Log.w(TAG, "MQTT connection lost: ${cause?.message}")
                        refreshOngoingNotificationQuietly()
                        if (!isStopping && activeWindows.isNotEmpty()) {
                            mainHandler.removeCallbacks(reconnectRunnable)
                            mainHandler.postDelayed(reconnectRunnable, 15_000L)
                        }
                    }

                    override fun messageArrived(topic: String?, message: MqttMessage?) {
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
                    subscribeTargetsInternal(client, targets)
                }
            } catch (e: Exception) {
                isMqttConnected = false
                Log.e(TAG, "MQTT connect error: ${e.message}")
                if (!isStopping && activeWindows.isNotEmpty()) {
                    mainHandler.removeCallbacks(reconnectRunnable)
                    mainHandler.postDelayed(reconnectRunnable, 15_000L)
                }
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
            Log.i(TAG, "Subscribed to ${topics.size} topics: $topics")
        } catch (e: Exception) {
            Log.e(TAG, "MQTT subscribe failed: ${e.message}")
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
            lastDetectedLabel = "$nowText · ${course.className}"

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

        val courseLabel = course.className.ifEmpty { course.classId }
        val title = "IRS 新題目提醒 · $courseLabel"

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
            .setSmallIcon(R.mipmap.ic_launcher)
            .setAutoCancel(true)
            .setTicker(title)
            .setContentIntent(pendingIntent)
            .build()

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(notifId, notification)
    }

    private fun refreshOngoingNotificationQuietly() {
        val current = activeWindows
        if (isStopping || current.isEmpty()) return
        val names = current.take(2).joinToString("、") { it.className }
        val suffix = if (current.size > 2) " 等 ${current.size} 門課程" else ""
        val nowTime = SimpleDateFormat("HH:mm", Locale.US).format(Date())
        val connLabel = if (isMqttConnected) "已連線" else "連線中"
        mainHandler.post {
            if (!isStopping && isRunning) {
                updateOngoingNotification(
                    "Ikmu Plus IRS 上課偵測中",
                    "監控中：$names$suffix（$connLabel · $nowTime）",
                )
            }
        }
    }

    private fun updateOngoingNotification(title: String, content: String) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(SERVICE_NOTIFICATION_ID, buildOngoingNotification(title, content))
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

    private fun buildOngoingNotification(title: String, content: String): Notification {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, 0, launchIntent, pendingFlags)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, SERVICE_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        builder
            .setContentTitle(title)
            .setContentText(content)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(pendingIntent)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }
}
