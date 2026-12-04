package com.potatossever.ikmuplus

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

data class ScheduledIrsWindow(
    val classId: String,
    val className: String,
    val teacherNo: String,
    val teacherName: String,
    val seqno: String,
    val weekday: Int, // 1=Mon .. 7=Sun (matches Dart DateTime.weekday)
    val startMin: Int,
    val endMin: Int,
) {
    val key: String get() = "${classId}_$teacherNo"
    val quickTopic: String get() = "xnow_quick_${classId}_$teacherNo"
    val normalTopic: String get() = "xnow_normal_${classId}_$teacherNo"

    companion object {
        fun fromJson(obj: JSONObject): ScheduledIrsWindow? {
            val classId = obj.optString("classId", "").trim()
            val teacherNo = obj.optString("teacherNo", "").trim()
            val weekday = obj.optInt("weekday", 0)
            val startMin = obj.optInt("startMin", -1)
            val endMin = obj.optInt("endMin", -1)
            if (classId.isEmpty() || teacherNo.isEmpty() || weekday !in 1..7 || startMin < 0 || endMin < 0) {
                return null
            }
            return ScheduledIrsWindow(
                classId = classId,
                className = obj.optString("className", classId),
                teacherNo = teacherNo,
                teacherName = obj.optString("teacherName", ""),
                seqno = obj.optString("seqno", ""),
                weekday = weekday,
                startMin = startMin,
                endMin = endMin,
            )
        }
    }
}

data class ScheduledClassSlot(
    val className: String,
    val classroom: String,
    val weekday: Int, // 1=Mon .. 7=Sun
    val startMin: Int,
    val endMin: Int,
) {
    val slotKey: String get() = "${className}_${weekday}_${startMin}_$endMin"

    companion object {
        fun fromJson(obj: JSONObject): ScheduledClassSlot? {
            val className = obj.optString("className", "").trim()
            val weekday = obj.optInt("weekday", 0)
            val startMin = obj.optInt("startMin", -1)
            val endMin = obj.optInt("endMin", -1)
            if (className.isEmpty() || weekday !in 1..7 || startMin < 0 || endMin < 0) {
                return null
            }
            return ScheduledClassSlot(
                className = className,
                classroom = obj.optString("classroom", "").trim(),
                weekday = weekday,
                startMin = startMin,
                endMin = endMin,
            )
        }
    }
}

data class IrsNativeMonitorConfig(
    val enabled: Boolean,
    val userId: String,
    val windows: List<ScheduledIrsWindow>,
    val showPreClassCountdown: Boolean = false,
    val enableTenMinAlert: Boolean = false,
    val showInClassStatus: Boolean = false,
    val classSlots: List<ScheduledClassSlot> = emptyList(),
)

/**
 * 原生 SharedPreferences 設定儲存庫：
 * 統一管理 IRS 背景監控與上課提醒（課前倒數、課前 10 分鐘提醒、上課中狀態），
 * 即使 App 被滑掉或手機重開機，AlarmReceiver 與 ForegroundService 仍可讀取最新排程。
 */
object IrsMonitorConfigStore {
    private const val PREF_NAME = "irs_native_monitor_prefs"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_USER_ID = "user_id"
    private const val KEY_WINDOWS_JSON = "windows_json"

    private const val KEY_PRE_CLASS_COUNTDOWN = "pre_class_countdown"
    private const val KEY_TEN_MIN_ALERT = "ten_min_alert"
    private const val KEY_IN_CLASS_STATUS = "in_class_status"
    private const val KEY_CLASS_SLOTS_JSON = "class_slots_json"
    private const val KEY_SENT_TEN_MIN_ALERTS = "sent_ten_min_alerts"

    const val BUFFER_MINUTES = 5
    const val PRE_CLASS_COUNTDOWN_MINUTES = 30
    const val TEN_MIN_ALERT_MINUTES = 10

    fun save(context: Context, enabled: Boolean, userId: String, windowsJson: String) {
        context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_USER_ID, userId.trim())
            .putString(KEY_WINDOWS_JSON, windowsJson)
            .apply()
    }

    fun saveClassReminders(
        context: Context,
        showPreClassCountdown: Boolean,
        enableTenMinAlert: Boolean,
        showInClassStatus: Boolean,
        classSlotsJson: String,
    ) {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        val wasTenMinEnabled = prefs.getBoolean(KEY_TEN_MIN_ALERT, false)
        val editor = prefs.edit()
            .putBoolean(KEY_PRE_CLASS_COUNTDOWN, showPreClassCountdown)
            .putBoolean(KEY_TEN_MIN_ALERT, enableTenMinAlert)
            .putBoolean(KEY_IN_CLASS_STATUS, showInClassStatus)
            .putString(KEY_CLASS_SLOTS_JSON, classSlotsJson)
        // 若使用者關閉或重新開啟「課前 10 分鐘提醒」，清除當日去重紀錄以便立即生效／測試
        if (!enableTenMinAlert || !wasTenMinEnabled) {
            editor.remove(KEY_SENT_TEN_MIN_ALERTS)
        }
        editor.apply()
    }

    fun load(context: Context): IrsNativeMonitorConfig {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean(KEY_ENABLED, false)
        val userId = prefs.getString(KEY_USER_ID, "")?.trim().orEmpty()
        val rawJson = prefs.getString(KEY_WINDOWS_JSON, "[]").orEmpty()

        val windows = mutableListOf<ScheduledIrsWindow>()
        try {
            val arr = JSONArray(rawJson)
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                ScheduledIrsWindow.fromJson(obj)?.let { windows.add(it) }
            }
        } catch (_: Exception) {
        }

        val showPreClassCountdown = prefs.getBoolean(KEY_PRE_CLASS_COUNTDOWN, false)
        val enableTenMinAlert = prefs.getBoolean(KEY_TEN_MIN_ALERT, false)
        val showInClassStatus = prefs.getBoolean(KEY_IN_CLASS_STATUS, false)
        val rawSlots = prefs.getString(KEY_CLASS_SLOTS_JSON, "[]").orEmpty()

        val classSlots = mutableListOf<ScheduledClassSlot>()
        try {
            val arr = JSONArray(rawSlots)
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                ScheduledClassSlot.fromJson(obj)?.let { classSlots.add(it) }
            }
        } catch (_: Exception) {
        }

        return IrsNativeMonitorConfig(
            enabled = enabled,
            userId = userId,
            windows = windows,
            showPreClassCountdown = showPreClassCountdown,
            enableTenMinAlert = enableTenMinAlert,
            showInClassStatus = showInClassStatus,
            classSlots = classSlots,
        )
    }

    /** 檢查今天是否已針對某堂課發送過「課前 10 分鐘提醒」，並標記已發送 */
    fun markTenMinAlertSentIfNew(context: Context, alertKey: String): Boolean {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        val existing = prefs.getStringSet(KEY_SENT_TEN_MIN_ALERTS, emptySet())?.toMutableSet()
            ?: mutableSetOf()
        if (existing.contains(alertKey)) return false
        if (existing.size > 40) {
            existing.clear()
        }
        existing.add(alertKey)
        prefs.edit().putStringSet(KEY_SENT_TEN_MIN_ALERTS, existing).apply()
        return true
    }

    /** 將 Calendar.DAY_OF_WEEK (1=Sun..7=Sat) 轉為 Dart DateTime.weekday (1=Mon..7=Sun) */
    fun toIsoWeekday(cal: Calendar): Int {
        return when (cal.get(Calendar.DAY_OF_WEEK)) {
            Calendar.MONDAY -> 1
            Calendar.TUESDAY -> 2
            Calendar.WEDNESDAY -> 3
            Calendar.THURSDAY -> 4
            Calendar.FRIDAY -> 5
            Calendar.SATURDAY -> 6
            Calendar.SUNDAY -> 7
            else -> 1
        }
    }

    /** 找出目前正處於 [startMin - 5, endMin + 5] 的所有 IRS 監控課程 */
    fun getActiveWindows(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): List<ScheduledIrsWindow> {
        if (!config.enabled || config.userId.isEmpty() || config.windows.isEmpty()) {
            return emptyList()
        }
        val cal = Calendar.getInstance().apply { timeInMillis = nowMillis }
        val todayWeekday = toIsoWeekday(cal)
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)

        val seen = LinkedHashSet<String>()
        val active = mutableListOf<ScheduledIrsWindow>()
        for (w in config.windows) {
            if (w.weekday != todayWeekday) continue
            val windowStart = (w.startMin - BUFFER_MINUTES).coerceAtLeast(0)
            val windowEnd = (w.endMin + BUFFER_MINUTES).coerceAtMost(24 * 60 - 1)
            if (nowMinutes in windowStart..windowEnd && seen.add(w.key)) {
                active.add(w)
            }
        }
        return active
    }

    /** 找出距離上課剩下 1..30 分鐘的課程（供課前倒數常駐通知使用） */
    fun getUpcomingPreClassSlots(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): List<ScheduledClassSlot> {
        if (!config.showPreClassCountdown || config.classSlots.isEmpty()) {
            return emptyList()
        }
        val cal = Calendar.getInstance().apply { timeInMillis = nowMillis }
        val todayWeekday = toIsoWeekday(cal)
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)

        return config.classSlots
            .filter { slot ->
                slot.weekday == todayWeekday &&
                    (slot.startMin - nowMinutes) in 1..PRE_CLASS_COUNTDOWN_MINUTES
            }
            .sortedBy { it.startMin }
    }

    /** 找出正處於「上課前 5~10 分鐘」需要彈出提醒通知的課程（容許系統省電延遲，並依賴每日去重只彈一次） */
    fun getTenMinAlertSlots(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): List<ScheduledClassSlot> {
        if (!config.enableTenMinAlert || config.classSlots.isEmpty()) {
            return emptyList()
        }
        val cal = Calendar.getInstance().apply { timeInMillis = nowMillis }
        val todayWeekday = toIsoWeekday(cal)
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)

        return config.classSlots.filter { slot ->
            slot.weekday == todayWeekday &&
                (slot.startMin - nowMinutes) in 5..TEN_MIN_ALERT_MINUTES
        }
    }

    /** 找出目前正在上課中 [startMin, endMin] 的課程 */
    fun getCurrentInClassSlots(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): List<ScheduledClassSlot> {
        if (!config.showInClassStatus || config.classSlots.isEmpty()) {
            return emptyList()
        }
        val cal = Calendar.getInstance().apply { timeInMillis = nowMillis }
        val todayWeekday = toIsoWeekday(cal)
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)

        return config.classSlots
            .filter { slot ->
                slot.weekday == todayWeekday && nowMinutes in slot.startMin..slot.endMin
            }
            .sortedBy { it.startMin }
    }

    /** 目前是否需要啟動前景服務（任一條件成立即啟動，統一共用單一常駐通知） */
    fun shouldRunForegroundService(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): Boolean {
        return getActiveWindows(config, nowMillis).isNotEmpty() ||
            getUpcomingPreClassSlots(config, nowMillis).isNotEmpty() ||
            getCurrentInClassSlots(config, nowMillis).isNotEmpty()
    }

    /** 是否有任何排程功能處於啟用狀態 */
    fun hasAnyScheduledWork(config: IrsNativeMonitorConfig): Boolean {
        val hasIrs = config.enabled && config.userId.isNotEmpty() && config.windows.isNotEmpty()
        val hasClassReminder = config.classSlots.isNotEmpty() &&
            (config.showPreClassCountdown || config.enableTenMinAlert || config.showInClassStatus)
        return hasIrs || hasClassReminder
    }

    /**
     * 計算下一個需要 AlarmManager 喚醒的時間點（毫秒），同時涵蓋：
     * - IRS 監控開始（startMin - 5）與結束（endMin + 6）
     * - 課前倒數開始（startMin - 30）
     * - 課前 10 分鐘提醒（startMin - 10）
     * - 上課中開始（startMin）與下課結束（endMin + 1）
     */
    fun computeNextBoundaryMillis(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): Long? {
        if (!hasAnyScheduledWork(config)) {
            return null
        }

        var earliest: Long? = null
        val baseDay = Calendar.getInstance().apply {
            timeInMillis = nowMillis
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }

        fun consider(dayCal: Calendar, triggerMin: Int) {
            val clamped = triggerMin.coerceIn(0, 24 * 60 - 1)
            val triggerCal = (dayCal.clone() as Calendar).apply {
                set(Calendar.HOUR_OF_DAY, clamped / 60)
                set(Calendar.MINUTE, clamped % 60)
                set(Calendar.SECOND, 5)
                set(Calendar.MILLISECOND, 0)
            }
            val ts = triggerCal.timeInMillis
            if (ts > nowMillis + 1_000L) {
                if (earliest == null || ts < earliest!!) {
                    earliest = ts
                }
            }
        }

        for (dayOffset in 0..7) {
            val dayCal = (baseDay.clone() as Calendar).apply {
                add(Calendar.DAY_OF_YEAR, dayOffset)
            }
            val isoWeekday = toIsoWeekday(dayCal)

            if (config.enabled && config.userId.isNotEmpty()) {
                for (w in config.windows) {
                    if (w.weekday != isoWeekday) continue
                    consider(dayCal, w.startMin - BUFFER_MINUTES)
                    consider(dayCal, w.endMin + BUFFER_MINUTES + 1)
                }
            }

            if (config.showPreClassCountdown || config.enableTenMinAlert || config.showInClassStatus) {
                for (slot in config.classSlots) {
                    if (slot.weekday != isoWeekday) continue
                    if (config.showPreClassCountdown) {
                        consider(dayCal, slot.startMin - PRE_CLASS_COUNTDOWN_MINUTES)
                    }
                    if (config.enableTenMinAlert) {
                        consider(dayCal, slot.startMin - TEN_MIN_ALERT_MINUTES)
                    }
                    if (config.showInClassStatus) {
                        consider(dayCal, slot.startMin)
                        consider(dayCal, slot.endMin + 1)
                    } else if (config.showPreClassCountdown) {
                        consider(dayCal, slot.startMin)
                    }
                }
            }
        }
        return earliest
    }
}
