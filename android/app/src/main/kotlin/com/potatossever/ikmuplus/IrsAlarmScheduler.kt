package com.potatossever.ikmuplus

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

/**
 * 原生課表鬧鐘排程器：
 * 負責在「上課前 5 分鐘」自動喚醒前景服務，並在「下課後 5 分鐘」自動關閉，
 * 即使 App 被滑掉或手機重開機後未開啟過 App 也能準時觸發。
 */
object IrsAlarmScheduler {
    private const val TAG = "IrsAlarmScheduler"
    const val ACTION_ALARM_TRIGGER = "com.potatossever.ikmuplus.ACTION_IRS_ALARM_TRIGGER"
    private const val ALARM_REQUEST_CODE = 94211

    fun rescheduleAndEvaluate(context: Context) {
        val appContext = context.applicationContext
        val config = IrsMonitorConfigStore.load(appContext)

        val now = System.currentTimeMillis()
        val hasManualSession = IrsMonitorForegroundService.hasActiveManualSession(now)

        if (!IrsMonitorConfigStore.hasAnyScheduledWork(config)) {
            cancelAlarm(appContext)
            if (!hasManualSession) {
                IrsMonitorForegroundService.stop(appContext)
            }
            Log.i(TAG, "Background IRS monitor & class reminders disabled or empty; cancelled alarm (manualActive=$hasManualSession).")
            return
        }

        // 若正好觸發「課前 10 分鐘上課提醒」，立即發送高優先級提醒通知（即使未開課前倒數也能獨立運作）
        val tenMinAlerts = IrsMonitorConfigStore.getTenMinAlertSlots(config, now)
        for (slot in tenMinAlerts) {
            try {
                IrsMonitorForegroundService.showTenMinClassAlert(appContext, slot)
            } catch (t: Throwable) {
                Log.e(TAG, "Failed to show 10-min class alert: ${t.message}", t)
            }
        }

        if (IrsMonitorForegroundService.shouldKeepServiceRunning(config, now)) {
            // 若剛發出 10 分鐘提醒且前景服務已在執行，避免同一毫秒連發兩則通知觸發穿戴裝置防抖；交由整分排程自然更新
            if (tenMinAlerts.isEmpty() || !IrsMonitorForegroundService.isRunning) {
                val spec = IrsMonitorForegroundService.buildUnifiedNotificationSpec(
                    context = appContext,
                    config = config,
                    nowMillis = now,
                    isMqttConnected = IrsMonitorForegroundService.isMqttConnected,
                )
                try {
                    IrsMonitorForegroundService.start(
                        appContext,
                        spec.title,
                        spec.content,
                        spec.progressMax,
                        spec.progressCurrent,
                    )
                } catch (t: Throwable) {
                    // Android 12–15 / Samsung One UI 背景省電限制可能拒絕啟動前景服務，優雅略過不閃退
                    Log.e(TAG, "Failed to start foreground service: ${t.message}", t)
                }
            }
        } else {
            IrsMonitorForegroundService.stop(appContext)
        }

        val nextBoundary = IrsMonitorConfigStore.computeNextBoundaryMillis(config, now)
        if (nextBoundary != null) {
            scheduleExactAlarm(appContext, nextBoundary)
        } else {
            cancelAlarm(appContext)
        }
    }

    /** 僅重新排程下一次課表鬧鐘，不嘗試啟動前景服務（供 onTaskRemoved / onTimeout 安全呼叫） */
    fun scheduleNextAlarmOnly(context: Context) {
        try {
            val appContext = context.applicationContext
            val config = IrsMonitorConfigStore.load(appContext)
            if (!IrsMonitorConfigStore.hasAnyScheduledWork(config)) {
                cancelAlarm(appContext)
                return
            }
            val nextBoundary = IrsMonitorConfigStore.computeNextBoundaryMillis(config)
            if (nextBoundary != null) {
                scheduleExactAlarm(appContext, nextBoundary)
            } else {
                cancelAlarm(appContext)
            }
        } catch (t: Throwable) {
            Log.e(TAG, "Failed to schedule next alarm only: ${t.message}", t)
        }
    }

    private fun buildAlarmPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, IrsAlarmReceiver::class.java).apply {
            action = ACTION_ALARM_TRIGGER
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        return PendingIntent.getBroadcast(context, ALARM_REQUEST_CODE, intent, flags)
    }

    private fun scheduleExactAlarm(context: Context, triggerAtMillis: Long) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val pendingIntent = buildAlarmPendingIntent(context)

        try {
            val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                alarmManager.canScheduleExactAlarms()
            } else {
                true
            }
            if (canExact) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent,
                    )
                } else {
                    alarmManager.setExact(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent,
                    )
                }
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtMillis,
                    pendingIntent,
                )
            } else {
                alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
            }
            Log.i(TAG, "Scheduled next IRS alarm at $triggerAtMillis (exact=$canExact)")
        } catch (e: SecurityException) {
            Log.w(TAG, "Exact alarm denied, falling back to setAndAllowWhileIdle: ${e.message}")
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent,
                    )
                }
            } catch (t: Throwable) {
                Log.e(TAG, "Fallback alarm failed: ${t.message}", t)
            }
        } catch (t: Throwable) {
            Log.e(TAG, "Failed to schedule alarm: ${t.message}", t)
        }
    }

    fun cancelAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        alarmManager.cancel(buildAlarmPendingIntent(context))
    }
}
