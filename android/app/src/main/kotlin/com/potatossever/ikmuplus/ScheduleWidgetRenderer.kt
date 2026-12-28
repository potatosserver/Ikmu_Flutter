package com.potatossever.ikmuplus

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.text.TextPaint
import android.text.TextUtils
import android.widget.RemoteViews
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.max
import kotlin.math.min

enum class ScheduleWidgetMode {
    FIVE_DAY,
    THREE_DAY,
    ONE_DAY,
}

data class WidgetCourseItem(
    val id: String,
    val name: String,
    val classroom: String,
    val teacher: String,
    val weekday: Int, // 1=Mon .. 7=Sun
    val startTime: String,
    val endTime: String,
    val periods: List<String>,
    val colorIndex: Int,
    val lightBg: Int?,
    val lightFg: Int?,
    val lightBorder: Int?,
    val darkBg: Int?,
    val darkFg: Int?,
    val darkBorder: Int?,
)

/**
 * 原生 Material 3 課表桌面小工具繪製引擎：
 * - 支援大（5天週課表）、中（3天課表）、小（當天課表）三種尺寸
 * - 完整同步 App 內 20 色馬卡龍配色（含淺色／深色自動切換）
 * - 支援繁體中文與英文（同步 App 語系設定或跟隨系統語系）
 */
object ScheduleWidgetRenderer {
    private const val PREF_NAME = "ikmu_schedule_widget_prefs"
    private const val KEY_SEMESTER = "semester"
    private const val KEY_COURSES_JSON = "courses_json"
    private const val KEY_LANG = "lang"

    private val periodOrder = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D")

    private val fallbackLightBgs = intArrayOf(
        Color.parseColor("#FFE2E8"), Color.parseColor("#DBF2FF"), Color.parseColor("#D9F5E3"),
        Color.parseColor("#FFF2CC"), Color.parseColor("#EAE2FF"), Color.parseColor("#FFE7D1"),
        Color.parseColor("#D6F5F3"), Color.parseColor("#FCE2F6"), Color.parseColor("#E9F7D4"),
        Color.parseColor("#E0E6FF"),
    )
    private val fallbackLightFgs = intArrayOf(
        Color.parseColor("#5C192A"), Color.parseColor("#0D3B5E"), Color.parseColor("#124528"),
        Color.parseColor("#573E00"), Color.parseColor("#351D6B"), Color.parseColor("#5C2D09"),
        Color.parseColor("#0B423F"), Color.parseColor("#59144A"), Color.parseColor("#284208"),
        Color.parseColor("#172766"),
    )
    private val fallbackDarkBgs = intArrayOf(
        Color.parseColor("#4A242D"), Color.parseColor("#1E384D"), Color.parseColor("#1D3D2A"),
        Color.parseColor("#473B1A"), Color.parseColor("#31274D"), Color.parseColor("#4A2E1A"),
        Color.parseColor("#1A3E3C"), Color.parseColor("#472440"), Color.parseColor("#2F3E1D"),
        Color.parseColor("#242D4F"),
    )
    private val fallbackDarkFgs = intArrayOf(
        Color.parseColor("#FFD6DF"), Color.parseColor("#CBEAFF"), Color.parseColor("#C7F0D6"),
        Color.parseColor("#FFE8A6"), Color.parseColor("#DFD4FF"), Color.parseColor("#FFDAB8"),
        Color.parseColor("#C4F2EE"), Color.parseColor("#FAD2F1"), Color.parseColor("#DEF2BF"),
        Color.parseColor("#D4DDFF"),
    )

    fun saveSchedule(context: Context, semester: String, coursesJson: String, lang: String? = null) {
        val editor = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE).edit()
            .putString(KEY_SEMESTER, semester)
            .putString(KEY_COURSES_JSON, coursesJson)
        if (lang != null) {
            editor.putString(KEY_LANG, lang)
        }
        editor.apply()
        updateAllWidgets(context)
    }

    fun setLanguage(context: Context, lang: String) {
        context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LANG, lang)
            .apply()
        updateAllWidgets(context)
    }

    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val pairs = listOf(
            ScheduleWidget5DayProvider::class.java to ScheduleWidgetMode.FIVE_DAY,
            ScheduleWidget3DayProvider::class.java to ScheduleWidgetMode.THREE_DAY,
            ScheduleWidget1DayProvider::class.java to ScheduleWidgetMode.ONE_DAY,
        )
        for ((clazz, mode) in pairs) {
            val ids = manager.getAppWidgetIds(ComponentName(context, clazz))
            for (id in ids) {
                updateSingleWidget(context, manager, id, mode, manager.getAppWidgetOptions(id))
            }
        }
    }

    fun updateSingleWidget(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
        mode: ScheduleWidgetMode,
        options: Bundle?,
    ) {
        val density = context.resources.displayMetrics.density.coerceIn(1.5f, 3.0f)
        val defaultW = when (mode) {
            ScheduleWidgetMode.FIVE_DAY -> 320
            ScheduleWidgetMode.THREE_DAY -> 320
            ScheduleWidgetMode.ONE_DAY -> 170
        }
        val defaultH = when (mode) {
            ScheduleWidgetMode.FIVE_DAY -> 260
            ScheduleWidgetMode.THREE_DAY -> 170
            ScheduleWidgetMode.ONE_DAY -> 170
        }

        val widthDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
            ?.takeIf { it > 0 } ?: defaultW
        val heightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
            ?.takeIf { it > 0 } ?: defaultH

        val widthPx = (widthDp * density).toInt().coerceIn(320, 1100)
        val heightPx = (heightDp * density).toInt().coerceIn(280, 1100)

        val (semester, courses) = loadSchedule(context)
        val isEn = resolveIsEnglish(context)
        val bitmap = renderBitmap(context, mode, semester, courses, isEn, widthPx, heightPx, density)

        val views = RemoteViews(context.packageName, R.layout.widget_schedule_canvas)
        views.setImageViewBitmap(R.id.widget_schedule_image, bitmap)

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            action = "com.potatossever.ikmuplus.OPEN_SCHEDULE_WIDGET"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(MainActivity.EXTRA_TARGET_ROUTE, "/schedule")
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(context, appWidgetId, launchIntent, flags)
        views.setOnClickPendingIntent(R.id.widget_schedule_root, pendingIntent)

        manager.updateAppWidget(appWidgetId, views)
    }

    internal fun resolveIsEnglish(context: Context): Boolean {
        val saved = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            .getString(KEY_LANG, "")
            .orEmpty()
            .trim()
            .lowercase(Locale.US)
        if (saved == "en") return true
        if (saved == "zh") return false
        return Locale.getDefault().language.lowercase(Locale.US) == "en"
    }

    private fun loadSchedule(context: Context): Pair<String, List<WidgetCourseItem>> {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        val semester = prefs.getString(KEY_SEMESTER, "").orEmpty()
        val raw = prefs.getString(KEY_COURSES_JSON, "[]").orEmpty()
        val list = mutableListOf<WidgetCourseItem>()
        val isEn = resolveIsEnglish(context)
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val periodsArr = obj.optJSONArray("periods")
                val periods = mutableListOf<String>()
                if (periodsArr != null) {
                    for (j in 0 until periodsArr.length()) {
                        val p = periodsArr.optString(j).trim()
                        if (p.isNotEmpty()) periods.add(p)
                    }
                }
                val zhName = obj.optString("name", "")
                val enName = obj.optString("englishName", "").trim()
                val zhTeacher = obj.optString("teacher", "")
                val enTeacher = obj.optString("englishTeacher", "").trim()
                list.add(
                    WidgetCourseItem(
                        id = obj.optString("id", "$i"),
                        name = if (isEn && enName.isNotEmpty()) enName else zhName,
                        classroom = obj.optString("classroom", ""),
                        teacher = if (isEn && enTeacher.isNotEmpty()) enTeacher else zhTeacher,
                        weekday = obj.optInt("weekday", 0),
                        startTime = obj.optString("startTime", ""),
                        endTime = obj.optString("endTime", ""),
                        periods = periods,
                        colorIndex = obj.optInt("colorIndex", i),
                        lightBg = if (obj.has("lightBg")) obj.optInt("lightBg") else null,
                        lightFg = if (obj.has("lightFg")) obj.optInt("lightFg") else null,
                        lightBorder = if (obj.has("lightBorder")) obj.optInt("lightBorder") else null,
                        darkBg = if (obj.has("darkBg")) obj.optInt("darkBg") else null,
                        darkFg = if (obj.has("darkFg")) obj.optInt("darkFg") else null,
                        darkBorder = if (obj.has("darkBorder")) obj.optInt("darkBorder") else null,
                    ),
                )
            }
        } catch (_: Exception) {
        }
        return semester to list
    }

    private fun isDarkMode(context: Context): Boolean {
        val mask = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
        return mask == Configuration.UI_MODE_NIGHT_YES
    }

    private fun dp(density: Float, value: Float): Float = value * density

    private fun resolveColors(c: WidgetCourseItem, dark: Boolean): Triple<Int, Int, Int> {
        val idx = Math.floorMod(c.colorIndex, fallbackLightBgs.size)
        return if (dark) {
            val bg = c.darkBg ?: fallbackDarkBgs[idx]
            val fg = c.darkFg ?: fallbackDarkFgs[idx]
            val border = c.darkBorder ?: fg
            Triple(bg, fg, border)
        } else {
            val bg = c.lightBg ?: fallbackLightBgs[idx]
            val fg = c.lightFg ?: fallbackLightFgs[idx]
            val border = c.lightBorder ?: fg
            Triple(bg, fg, border)
        }
    }

    private fun renderBitmap(
        context: Context,
        mode: ScheduleWidgetMode,
        semester: String,
        courses: List<WidgetCourseItem>,
        isEn: Boolean,
        width: Int,
        height: Int,
        density: Float,
    ): Bitmap {
        val dark = isDarkMode(context)
        val isDynamic = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        val bgSurface = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_neutral1_900 else android.R.color.system_neutral1_10)
        } else {
            if (dark) Color.parseColor("#13161D") else Color.parseColor("#FAF8FF")
        }
        val cardBg = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_neutral1_800 else android.R.color.system_neutral1_50)
        } else {
            if (dark) Color.parseColor("#1F232E") else Color.parseColor("#F0EEF9")
        }
        val primary = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_accent1_200 else android.R.color.system_accent1_600)
        } else {
            if (dark) Color.parseColor("#B4C5FF") else Color.parseColor("#3B5BA9")
        }
        val onPrimary = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_accent1_800 else android.R.color.system_neutral1_0)
        } else {
            if (dark) Color.parseColor("#002B73") else Color.parseColor("#FFFFFF")
        }
        val onSurface = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_neutral1_100 else android.R.color.system_neutral1_900)
        } else {
            if (dark) Color.parseColor("#E4E6F0") else Color.parseColor("#1A1B22")
        }
        val onSurfaceVariant = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_neutral2_200 else android.R.color.system_neutral2_700)
        } else {
            if (dark) Color.parseColor("#C4C6D4") else Color.parseColor("#464754")
        }
        val outline = if (isDynamic) {
            context.getColor(if (dark) android.R.color.system_neutral2_700 else android.R.color.system_neutral2_200)
        } else {
            if (dark) Color.parseColor("#444653") else Color.parseColor("#D8DAE8")
        }

        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val cornerRadius = dp(density, 26f)
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bgSurface }
        canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), cornerRadius, cornerRadius, bgPaint)

        val pad = dp(density, 12f)
        if (courses.isEmpty()) {
            val titlePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = onSurface
                textSize = dp(density, 13f)
                typeface = Typeface.DEFAULT_BOLD
                textAlign = Paint.Align.CENTER
            }
            val subPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = onSurfaceVariant
                textSize = dp(density, 11f)
                textAlign = Paint.Align.CENTER
            }
            canvas.drawText(
                if (isEn) "Ikmu Plus Schedule" else "Ikmu Plus 課表",
                width / 2f,
                height / 2f - dp(density, 6f),
                titlePaint,
            )
            canvas.drawText(
                if (isEn) "Open app to load schedule" else "請先開啟 App 載入課表",
                width / 2f,
                height / 2f + dp(density, 14f),
                subPaint,
            )
            return bitmap
        }

        when (mode) {
            ScheduleWidgetMode.FIVE_DAY -> drawFiveDayGrid(
                canvas, width, height, pad, density, dark, isEn, semester, courses,
                primary, onPrimary, onSurfaceVariant, outline,
            )
            ScheduleWidgetMode.THREE_DAY -> drawMultiDayColumns(
                canvas, width, height, pad, density, dark, isEn, courses, 3,
                cardBg, primary, onPrimary, onSurface, onSurfaceVariant,
            )
            ScheduleWidgetMode.ONE_DAY -> drawOneDayAgenda(
                canvas, width, height, pad, density, dark, isEn, courses,
                primary, onSurfaceVariant,
            )
        }
        return bitmap
    }

    private fun drawFiveDayGrid(
        canvas: Canvas,
        width: Int,
        height: Int,
        pad: Float,
        density: Float,
        dark: Boolean,
        isEn: Boolean,
        semester: String,
        courses: List<WidgetCourseItem>,
        primary: Int,
        onPrimary: Int,
        onSurfaceVariant: Int,
        outline: Int,
    ) {
        val cal = Calendar.getInstance()
        val todayIso = IrsMonitorConfigStore.toIsoWeekday(cal)

        var maxPeriodIdx = 8
        for (c in courses) {
            for (p in c.periods) {
                val idx = periodOrder.indexOf(p)
                if (idx > maxPeriodIdx) maxPeriodIdx = idx
            }
        }
        val visiblePeriods = periodOrder.subList(0, min(maxPeriodIdx + 1, periodOrder.size))

        val headerTitleH = dp(density, 20f)
        val dayHeaderH = dp(density, 22f)
        val timeColW = dp(density, 20f)

        val titlePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = primary
            textSize = dp(density, 11.5f)
            typeface = Typeface.DEFAULT_BOLD
        }
        val semSuffix = if (semester.isNotEmpty()) " · $semester" else ""
        val headerBase = if (isEn) "Ikmu Plus Schedule" else "Ikmu Plus 週課表"
        canvas.drawText("$headerBase$semSuffix", pad, pad + dp(density, 12f), titlePaint)

        val gridTop = pad + headerTitleH
        val colW = (width - pad * 2 - timeColW) / 5f
        val days = if (isEn) listOf("Mon", "Tue", "Wed", "Thu", "Fri") else listOf("一", "二", "三", "四", "五")

        val dayTextPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, if (isEn) 9.8f else 10.5f)
            typeface = Typeface.DEFAULT_BOLD
            textAlign = Paint.Align.CENTER
        }
        val pillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = primary }

        for (d in 0 until 5) {
            val cx = pad + timeColW + colW * d + colW / 2f
            val cy = gridTop + dayHeaderH / 2f
            val isToday = (d + 1) == todayIso
            if (isToday) {
                val pillW = dp(density, if (isEn) 32f else 24f)
                val pillH = dp(density, 16f)
                canvas.drawRoundRect(
                    RectF(cx - pillW / 2f, cy - pillH / 2f, cx + pillW / 2f, cy + pillH / 2f),
                    dp(density, 8f),
                    dp(density, 8f),
                    pillPaint,
                )
                dayTextPaint.color = onPrimary
            } else {
                dayTextPaint.color = onSurfaceVariant
            }
            canvas.drawText(days[d], cx, cy + dp(density, 3.6f), dayTextPaint)
        }

        val bodyTop = gridTop + dayHeaderH + dp(density, 2f)
        val rowH = (height - bodyTop - pad) / visiblePeriods.size.toFloat()

        val gridLinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = outline
            alpha = 90
            strokeWidth = dp(density, 0.7f)
        }
        val periodPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = onSurfaceVariant
            textSize = dp(density, 9f)
            textAlign = Paint.Align.CENTER
        }

        for (i in visiblePeriods.indices) {
            val y = bodyTop + i * rowH
            canvas.drawLine(pad + timeColW, y, width - pad, y, gridLinePaint)
            canvas.drawText(
                visiblePeriods[i],
                pad + timeColW / 2f,
                y + rowH / 2f + dp(density, 3.2f),
                periodPaint,
            )
        }

        val blockPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        val courseNamePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 8.8f)
            typeface = Typeface.DEFAULT_BOLD
        }
        val roomPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 7.6f)
        }

        for (c in courses) {
            if (c.weekday !in 1..5 || c.periods.isEmpty()) continue
            val indices = c.periods.mapNotNull { p -> periodOrder.indexOf(p).takeIf { it >= 0 } }.sorted()
            if (indices.isEmpty()) continue

            var startIdx = indices.first()
            var prevIdx = startIdx
            val spans = mutableListOf<Pair<Int, Int>>()
            for (k in 1 until indices.size) {
                if (indices[k] == prevIdx + 1) {
                    prevIdx = indices[k]
                } else {
                    spans.add(startIdx to prevIdx)
                    startIdx = indices[k]
                    prevIdx = startIdx
                }
            }
            spans.add(startIdx to prevIdx)

            val colLeft = pad + timeColW + (c.weekday - 1) * colW + dp(density, 1.5f)
            val colRight = pad + timeColW + c.weekday * colW - dp(density, 1.5f)
            val (bg, fg, _) = resolveColors(c, dark)
            blockPaint.color = bg
            courseNamePaint.color = fg
            roomPaint.color = fg
            roomPaint.alpha = 200

            for ((sIdx, eIdx) in spans) {
                if (sIdx >= visiblePeriods.size) continue
                val top = bodyTop + sIdx * rowH + dp(density, 1f)
                val bottom = bodyTop + (min(eIdx, visiblePeriods.size - 1) + 1) * rowH - dp(density, 1f)
                val rect = RectF(colLeft, top, colRight, bottom)
                canvas.drawRoundRect(rect, dp(density, 10f), dp(density, 10f), blockPaint)

                val availW = max(dp(density, 10f), rect.width() - dp(density, 6f))
                val nameText = TextUtils.ellipsize(
                    CourseNameFormatter.formatDisplayName(c.name),
                    courseNamePaint,
                    availW,
                    TextUtils.TruncateAt.END,
                ).toString()
                canvas.drawText(nameText, rect.left + dp(density, 3.5f), rect.top + dp(density, 11f), courseNamePaint)

                if (c.classroom.isNotEmpty() && rect.height() >= dp(density, 22f)) {
                    val roomText = TextUtils.ellipsize(c.classroom, roomPaint, availW, TextUtils.TruncateAt.END).toString()
                    canvas.drawText(roomText, rect.left + dp(density, 3.5f), rect.top + dp(density, 20.5f), roomPaint)
                }
            }
        }
    }

    private fun drawMultiDayColumns(
        canvas: Canvas,
        width: Int,
        height: Int,
        pad: Float,
        density: Float,
        dark: Boolean,
        isEn: Boolean,
        courses: List<WidgetCourseItem>,
        dayCount: Int,
        cardBg: Int,
        primary: Int,
        onPrimary: Int,
        onSurface: Int,
        onSurfaceVariant: Int,
    ) {
        val gap = dp(density, 8f)
        val colW = (width - pad * 2 - gap * (dayCount - 1)) / dayCount
        val colBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = cardBg }
        val badgePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = primary }
        val dayTitlePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 10.8f)
            typeface = Typeface.DEFAULT_BOLD
        }
        val timePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 8.8f)
        }
        val namePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 10f)
            typeface = Typeface.DEFAULT_BOLD
        }
        val emptyPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = onSurfaceVariant
            textSize = dp(density, 10f)
            textAlign = Paint.Align.CENTER
        }
        val itemPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        val weekdayLabels = if (isEn) {
            arrayOf("", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
        } else {
            arrayOf("", "週一", "週二", "週三", "週四", "週五", "週六", "週日")
        }
        val dateFmt = SimpleDateFormat("M/d", Locale.US)

        for (offset in 0 until dayCount) {
            val dayCal = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, offset) }
            val isoWeekday = IrsMonitorConfigStore.toIsoWeekday(dayCal)
            val left = pad + offset * (colW + gap)
            val rect = RectF(left, pad, left + colW, height - pad)
            canvas.drawRoundRect(rect, dp(density, 16f), dp(density, 16f), colBgPaint)

            val headerText = "${dateFmt.format(dayCal.time)} ${weekdayLabels[isoWeekday]}"
            if (offset == 0) {
                val hRect = RectF(rect.left + dp(density, 6f), rect.top + dp(density, 6f), rect.right - dp(density, 6f), rect.top + dp(density, 25f))
                canvas.drawRoundRect(hRect, dp(density, 12f), dp(density, 12f), badgePaint)
                dayTitlePaint.color = onPrimary
                canvas.drawText(headerText, hRect.left + dp(density, 7f), hRect.top + dp(density, 13.5f), dayTitlePaint)
            } else {
                dayTitlePaint.color = onSurface
                canvas.drawText(headerText, rect.left + dp(density, 9f), rect.top + dp(density, 19.5f), dayTitlePaint)
            }

            val dayCourses = courses
                .filter { it.weekday == isoWeekday }
                .sortedBy { it.startTime }

            if (dayCourses.isEmpty()) {
                canvas.drawText(
                    if (isEn) "No classes" else "無課程",
                    rect.centerX(),
                    rect.centerY() + dp(density, 10f),
                    emptyPaint,
                )
                continue
            }

            var y = rect.top + dp(density, 31f)
            val itemH = dp(density, 30f)
            val itemGap = dp(density, 5f)
            val availH = (rect.bottom - dp(density, 6f)) - y
            val maxSlots = ((availH + itemGap) / (itemH + itemGap)).toInt().coerceAtLeast(1)
            val visibleCourses = if (offset == 0) {
                selectVisibleCoursesForToday(dayCourses, maxSlots)
            } else {
                dayCourses.take(maxSlots)
            }
            for (c in visibleCourses) {
                if (y + itemH > rect.bottom - dp(density, 6f)) break
                val itemRect = RectF(rect.left + dp(density, 6f), y, rect.right - dp(density, 6f), y + itemH)
                val (bg, fg, _) = resolveColors(c, dark)
                itemPaint.color = bg
                namePaint.color = fg
                timePaint.color = fg
                timePaint.alpha = 200

                canvas.drawRoundRect(itemRect, dp(density, 14f), dp(density, 14f), itemPaint)

                val availW = max(dp(density, 12f), itemRect.width() - dp(density, 10f))
                val titleStr = TextUtils.ellipsize(
                    CourseNameFormatter.formatDisplayName(c.name),
                    namePaint,
                    availW,
                    TextUtils.TruncateAt.END,
                ).toString()
                val meta = listOf(c.startTime, c.classroom).filter { it.isNotEmpty() }.joinToString(" · ")
                val metaStr = TextUtils.ellipsize(meta, timePaint, availW, TextUtils.TruncateAt.END).toString()

                canvas.drawText(titleStr, itemRect.left + dp(density, 5.5f), itemRect.top + dp(density, 12.5f), namePaint)
                canvas.drawText(metaStr, itemRect.left + dp(density, 5.5f), itemRect.top + dp(density, 24f), timePaint)
                y += itemH + itemGap
            }
        }
    }

    private fun drawOneDayAgenda(
        canvas: Canvas,
        width: Int,
        height: Int,
        pad: Float,
        density: Float,
        dark: Boolean,
        isEn: Boolean,
        courses: List<WidgetCourseItem>,
        primary: Int,
        onSurfaceVariant: Int,
    ) {
        val cal = Calendar.getInstance()
        val todayIso = IrsMonitorConfigStore.toIsoWeekday(cal)
        val weekdayLabels = if (isEn) {
            arrayOf("", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
        } else {
            arrayOf("", "週一", "週二", "週三", "週四", "週五", "週六", "週日")
        }
        val dateStr = SimpleDateFormat("M/d", Locale.US).format(cal.time)
        val titlePrefix = if (isEn) "Today" else "今日課表"

        val headerPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = primary
            textSize = dp(density, 12.5f)
            typeface = Typeface.DEFAULT_BOLD
        }
        canvas.drawText("$titlePrefix · $dateStr ${weekdayLabels[todayIso]}", pad, pad + dp(density, 13f), headerPaint)

        val todayCourses = courses
            .filter { it.weekday == todayIso }
            .sortedBy { it.startTime }

        if (todayCourses.isEmpty()) {
            val emptyPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = onSurfaceVariant
                textSize = dp(density, 12f)
                textAlign = Paint.Align.CENTER
            }
            canvas.drawText(
                if (isEn) "No classes today" else "今日無課程",
                width / 2f,
                height / 2f + dp(density, 10f),
                emptyPaint,
            )
            return
        }

        val itemPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        val namePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 11f)
            typeface = Typeface.DEFAULT_BOLD
        }
        val metaPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = dp(density, 9.5f)
        }

        var y = pad + dp(density, 22f)
        val itemH = dp(density, 34f)
        val gap = dp(density, 6f)
        val availH = (height - pad) - y
        val maxSlots = ((availH + gap) / (itemH + gap)).toInt().coerceAtLeast(1)
        val visibleCourses = selectVisibleCoursesForToday(todayCourses, maxSlots)
        for (c in visibleCourses) {
            if (y + itemH > height - pad) break
            val rect = RectF(pad, y, width - pad, y + itemH)
            val (bg, fg, _) = resolveColors(c, dark)
            itemPaint.color = bg
            namePaint.color = fg
            metaPaint.color = fg
            metaPaint.alpha = 200

            canvas.drawRoundRect(rect, dp(density, 16f), dp(density, 16f), itemPaint)

            val availW = max(dp(density, 20f), rect.width() - dp(density, 18f))
            val titleStr = TextUtils.ellipsize(
                CourseNameFormatter.formatDisplayName(c.name),
                namePaint,
                availW,
                TextUtils.TruncateAt.END,
            ).toString()
            val timeRange = if (c.startTime.isNotEmpty() && c.endTime.isNotEmpty()) "${c.startTime}-${c.endTime}" else c.startTime
            val meta = listOf(timeRange, c.classroom).filter { it.isNotEmpty() }.joinToString(" · ")
            val metaStr = TextUtils.ellipsize(meta, metaPaint, availW, TextUtils.TruncateAt.END).toString()

            canvas.drawText(titleStr, rect.left + dp(density, 9f), rect.top + dp(density, 14.5f), namePaint)
            canvas.drawText(metaStr, rect.left + dp(density, 9f), rect.top + dp(density, 27.5f), metaPaint)
            y += itemH + gap
        }
    }

    /**
     * 當今日課程數量超過小工具可容納格數時，依據目前時間自動跳過已下課的課程，
     * 確保進行中與接下來的課程優先顯示（若今日課程已全部結束，則顯示最後 maxSlots 堂）。
     */
    private fun selectVisibleCoursesForToday(
        dayCourses: List<WidgetCourseItem>,
        maxSlots: Int,
    ): List<WidgetCourseItem> {
        if (maxSlots <= 0 || dayCourses.size <= maxSlots) return dayCourses
        val nowCal = Calendar.getInstance()
        val nowMinutes = nowCal.get(Calendar.HOUR_OF_DAY) * 60 + nowCal.get(Calendar.MINUTE)
        val firstUpcomingIdx = dayCourses.indexOfFirst { course ->
            val endMin = parseTimeToMinutes(course.endTime)
                ?: parseTimeToMinutes(course.startTime)?.plus(50)
                ?: Int.MAX_VALUE
            endMin > nowMinutes
        }
        val startIdx = if (firstUpcomingIdx == -1) {
            (dayCourses.size - maxSlots).coerceAtLeast(0)
        } else {
            firstUpcomingIdx.coerceAtMost(dayCourses.size - maxSlots).coerceAtLeast(0)
        }
        return dayCourses.subList(startIdx, (startIdx + maxSlots).coerceAtMost(dayCourses.size))
    }

    private fun parseTimeToMinutes(timeStr: String): Int? {
        val parts = timeStr.trim().split(":")
        if (parts.size < 2) return null
        val h = parts[0].toIntOrNull() ?: return null
        val m = parts[1].toIntOrNull() ?: return null
        return h * 60 + m
    }
}
