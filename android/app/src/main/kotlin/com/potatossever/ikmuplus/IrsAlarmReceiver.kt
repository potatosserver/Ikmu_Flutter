package com.potatossever.ikmuplus

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * 接收系統開機完成 (BOOT_COMPLETED)、App 更新 (MY_PACKAGE_REPLACED) 與課表鬧鐘觸發，
 * 自動重新排程並在「上課前 5 分鐘」喚醒原生 IRS 前景服務。
 */
class IrsAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        Log.i("IrsAlarmReceiver", "Received action: $action")
        try {
            when (action) {
                IrsAlarmScheduler.ACTION_ALARM_TRIGGER,
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                -> {
                    IrsAlarmScheduler.rescheduleAndEvaluate(context)
                }
            }
        } catch (t: Throwable) {
            Log.e("IrsAlarmReceiver", "Unhandled error handling $action: ${t.message}", t)
        }
    }
}
