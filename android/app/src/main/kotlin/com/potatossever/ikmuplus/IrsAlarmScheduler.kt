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

        if (!config.enabled || config.userId.isEmpty() || config.windows.isEmpty()) {
            cancelAlarm(appContext)
            IrsMonitorForegroundService.stop(appContext)
            Log.i(TAG, "Background IRS monitor disabled or empty; stopped service & alarm.")
            return
        }

        val now = System.currentTimeMillis()
        val active = IrsMonitorConfigStore.getActiveWindows(config, now)
        if (active.isNotEmpty()) {
            val names = active.take(2).joinToString("、") { it.className }
            val suffix = if (active.size > 2) " 等 ${active.size} 門課程" else ""
            try {
                IrsMonitorForegroundService.start(
                    appContext,
                    "Ikmu Plus IRS 上課偵測中",
                    "監控中：$names$suffix",
                )
            } catch (e: Exception) {
                Log.e(TAG, "Failed to start foreground service: ${e.message}", e)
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
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtMillis,
                    pendingIntent,
                )
            }
        }
    }

    fun cancelAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        alarmManager.cancel(buildAlarmPendingIntent(context))
    }
}
