package com.potatossever.ikmuplus

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle

abstract class BaseScheduleWidgetProvider(
    private val mode: ScheduleWidgetMode,
) : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            try {
                ScheduleWidgetRenderer.updateSingleWidget(
                    context,
                    appWidgetManager,
                    id,
                    mode,
                    appWidgetManager.getAppWidgetOptions(id),
                )
            } catch (t: Throwable) {
                android.util.Log.w("ScheduleWidget", "Widget update failed (id=$id, mode=$mode)", t)
            }
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        try {
            ScheduleWidgetRenderer.updateSingleWidget(
                context,
                appWidgetManager,
                appWidgetId,
                mode,
                newOptions,
            )
        } catch (t: Throwable) {
            android.util.Log.w("ScheduleWidget", "Widget options update failed (id=$appWidgetId, mode=$mode)", t)
        }
    }
}

/** 大：5 天週課表小工具 */
class ScheduleWidget5DayProvider : BaseScheduleWidgetProvider(ScheduleWidgetMode.FIVE_DAY)

/** 中：3 天課表小工具（今天、明天、後天） */
class ScheduleWidget3DayProvider : BaseScheduleWidgetProvider(ScheduleWidgetMode.THREE_DAY)

/** 小：當天課表小工具 */
class ScheduleWidget1DayProvider : BaseScheduleWidgetProvider(ScheduleWidgetMode.ONE_DAY)
