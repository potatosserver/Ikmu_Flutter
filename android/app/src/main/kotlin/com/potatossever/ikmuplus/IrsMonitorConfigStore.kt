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

    fun toJson(): JSONObject = JSONObject().apply {
        put("classId", classId)
        put("className", className)
        put("teacherNo", teacherNo)
        put("teacherName", teacherName)
        put("seqno", seqno)
        put("weekday", weekday)
        put("startMin", startMin)
        put("endMin", endMin)
    }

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

data class IrsNativeMonitorConfig(
    val enabled: Boolean,
    val userId: String,
    val windows: List<ScheduledIrsWindow>,
)

/**
 * 原生 SharedPreferences 設定儲存庫：
 * 即使 App 被滑掉或手機重開機，AlarmReceiver 與 ForegroundService 仍可讀取最新排程。
 */
object IrsMonitorConfigStore {
    private const val PREF_NAME = "irs_native_monitor_prefs"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_USER_ID = "user_id"
    private const val KEY_WINDOWS_JSON = "windows_json"

    const val BUFFER_MINUTES = 5

    fun save(context: Context, enabled: Boolean, userId: String, windowsJson: String) {
        context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_USER_ID, userId.trim())
            .putString(KEY_WINDOWS_JSON, windowsJson)
            .apply()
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

        return IrsNativeMonitorConfig(
            enabled = enabled,
            userId = userId,
            windows = windows,
        )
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

    /** 找出目前正處於 [startMin - 5, endMin + 5] 的所有課程（依 classId_teacherNo 去重） */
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

    /**
     * 計算下一個需要 AlarmManager 喚醒的時間點（毫秒）：
     * - 任何課程的「上課前 5 分鐘」開始點，或
     * - 任何課程的「下課後 5 分鐘 + 1 分鐘」結束點。
     * 會往後搜尋 0..7 天，取最早且嚴格大於 nowMillis 的時間點。
     */
    fun computeNextBoundaryMillis(
        config: IrsNativeMonitorConfig,
        nowMillis: Long = System.currentTimeMillis(),
    ): Long? {
        if (!config.enabled || config.userId.isEmpty() || config.windows.isEmpty()) {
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

        for (dayOffset in 0..7) {
            val dayCal = (baseDay.clone() as Calendar).apply {
                add(Calendar.DAY_OF_YEAR, dayOffset)
            }
            val isoWeekday = toIsoWeekday(dayCal)
            for (w in config.windows) {
                if (w.weekday != isoWeekday) continue

                val startTriggerMin = (w.startMin - BUFFER_MINUTES).coerceAtLeast(0)
                val endTriggerMin = (w.endMin + BUFFER_MINUTES + 1).coerceAtMost(24 * 60 - 1)

                for (triggerMin in listOf(startTriggerMin, endTriggerMin)) {
                    val triggerCal = (dayCal.clone() as Calendar).apply {
                        set(Calendar.HOUR_OF_DAY, triggerMin / 60)
                        set(Calendar.MINUTE, triggerMin % 60)
                        set(Calendar.SECOND, 5) // 略晚 5 秒確保落入目標分鐘內
                        set(Calendar.MILLISECOND, 0)
                    }
                    val ts = triggerCal.timeInMillis
                    if (ts > nowMillis + 1_000L) {
                        if (earliest == null || ts < earliest) {
                            earliest = ts
                        }
                    }
                }
            }
        }
        return earliest
    }
}
