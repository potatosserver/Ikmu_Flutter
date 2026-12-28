import 'package:flutter/material.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';

class WeekScheduleGrid extends StatelessWidget {
  const WeekScheduleGrid({
    required this.courses, required this.onCourseTap, super.key,
  });

  final List<Course> courses;
  final void Function(Course) onCourseTap;

  static const List<KmuPeriod> _periods = KmuPeriod.all;
  static const List<String> _weekdayLabels = ['一', '二', '三', '四', '五']; // 移除週六
  static const double _timeColumnWidth = 48.0;
  static const double _headerHeight = 48.0;
  static const double _rowHeight = 64.0;
  static const double _cardRadius = 12.0;
  static const double _cardPadding = 6.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final today = _getTodayWeekday(); // 1~5

    // 使用統一的零重複馬卡龍色分配器（最多 20 門不同課程保證不撞色）
    final colorAssignments = allocateCourseMacaronColors(courses);

    // 建立課表查找表: weekday (1-5) -> periodCode -> List<Course>
    final Map<int, Map<String, List<Course>>> scheduleMap = {};
    for (final course in courses) {
      for (final periodCode in course.periods) {
        if (course.weekday >= 1 && course.weekday <= 5) {
          scheduleMap
              .putIfAbsent(course.weekday, () => {})
              .putIfAbsent(periodCode, () => [])
              .add(course);
        }
      }
    }

    final totalHeight = _periods.length * _rowHeight;

    // 合併相同課程的連續節次為一個大方塊
    final Map<int, Map<String, List<_MergedCourseBlock>>> mergedMap = {};
    for (final entry1 in scheduleMap.entries) {
      final weekday = entry1.key;
      final periodMap = entry1.value;
      mergedMap[weekday] = {};
      final Map<String, Course> courseById = {};
      for (final entry2 in periodMap.entries) {
        for (final course in entry2.value) {
          courseById[course.id] = course;
        }
      }
      for (final course in courseById.values) {
        final coursePeriods = course.periods.where((p) => periodMap.containsKey(p)).toList();
        if (coursePeriods.isEmpty) continue;
        final periodIndexMap = {for (int i = 0; i < _periods.length; i++) _periods[i].code: i};
        final sortedPeriods = coursePeriods..sort((a, b) => (periodIndexMap[a] ?? 0).compareTo(periodIndexMap[b] ?? 0));
        int groupStart = 0;
        for (int i = 1; i <= sortedPeriods.length; i++) {
          final isLast = i == sortedPeriods.length;
          final isNotConsecutive = isLast ||
              (periodIndexMap[sortedPeriods[i]] ?? 0) !=
                  (periodIndexMap[sortedPeriods[i - 1]] ?? 0) + 1;
          if (isNotConsecutive) {
            final group = sortedPeriods.sublist(groupStart, i);
            final startCode = group.first;
            final endCode = group.last;
            mergedMap[weekday]!.putIfAbsent(startCode, () => []);
            mergedMap[weekday]![startCode]!.add(_MergedCourseBlock(
              course: course,
              startPeriod: startCode,
              endPeriod: endCode,
              spanPeriods: group.length,
            ));
            groupStart = i;
          }
        }
      }
    }

    // 時間軸：節次號 + 緊湊兩行時間，去掉 ~
    final timeColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(_periods.length, (i) {
        final period = _periods[i];
        final timeParts = period.timeRange.split('-');
        return SizedBox(
          height: _rowHeight,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 節次號：放大粗體
                Text(
                  '${i + 1}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                // 時間：緊湊兩行，次要文字色
                Text(
                  timeParts[0],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  timeParts[1],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }),
    );

    return Column(
      children: [
        // 表頭：星期標題，今天用 primaryContainer 膠囊高亮
        Container(
          height: _headerHeight,
          color: colorScheme.surfaceContainerLow,
          child: Row(
            children: [
              SizedBox(width: _timeColumnWidth, child: const Center()),
              ...[
                AppLocalizations.of(context).scheduleDayMon,
                AppLocalizations.of(context).scheduleDayTue,
                AppLocalizations.of(context).scheduleDayWed,
                AppLocalizations.of(context).scheduleDayThu,
                AppLocalizations.of(context).scheduleDayFri,
              ].asMap().entries.map((entry) {
                final weekday = entry.key + 1;
                final isToday = weekday == today;
                return Expanded(
                  child: Center(
                    child: Container(
                      padding: isToday
                          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                          : null,
                      decoration: isToday
                          ? BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            )
                          : null,
                      child: Text(
                        entry.value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isToday
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        // 表身：一個大 Stack，高度 totalHeight (576)
        Expanded(
          child: SizedBox(
            height: totalHeight.toDouble(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 時間欄
                SizedBox(width: _timeColumnWidth, child: timeColumn),
                // 星期欄位
                ..._weekdayLabels.asMap().entries.map((entry) {
                  final weekday = entry.key + 1;
                  return Expanded(
                    child: Stack(
                      children: [
                        // 背景格線：弱化 outlineVariant
                        ...List.generate(_periods.length, (i) {
                          return Positioned(
                            top: i * _rowHeight,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: _rowHeight,
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                      color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                                      width: 0.5),
                                  bottom: BorderSide(
                                      color: colorScheme.outlineVariant.withValues(
                                        alpha: 0.3),
                                      width: 0.5),
                                ),
                              ),
                            ),
                          );
                        }),
                        // 今天欄位底色極淡 primary
                        if (weekday == today)
                          Positioned.fill(
                            child: Container(
                              color: colorScheme.primary.withValues(alpha: 0.04),
                            ),
                          ),
                        // 課程方塊
                        ...?mergedMap[weekday]?.entries.expand((entry) =>
                            entry.value.map((block) {
                          return _buildCourseBlock(
                            context,
                            block,
                            _periods.indexWhere((p) => p.code == block.startPeriod),
                            _rowHeight,
                            colorAssignments,
                            theme,
                          );
                        })),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 建立單一課程卡片 (M3 馬卡龍風格，自動適配淺／深色模式且保證不撞色)
  Widget _buildCourseBlock(
    BuildContext context,
    _MergedCourseBlock block,
    int startIndex,
    double rowHeight,
    Map<String, int> colorAssignments,
    ThemeData theme,
  ) {
    final brightness = theme.brightness;
    final pair = resolveCourseMacaronPair(block.course, colorAssignments);
    final bgColor = pair.backgroundFor(brightness);
    final fgColor = pair.foregroundFor(brightness);
    final borderColor = pair.borderFor(brightness);

    final now = DateTime.now();
    bool isNowActive = false;
    if (block.course.weekday == now.weekday) {
      final s = block.course.parsedStartTime;
      final e = block.course.parsedEndTime;
      if (s != null && e != null) {
        final nowMin = now.hour * 60 + now.minute;
        final sMin = s.hour * 60 + s.minute;
        final eMin = e.hour * 60 + e.minute;
        isNowActive = nowMin >= sMin && nowMin < eMin;
      }
    }

    final topPosition = startIndex * rowHeight;

    return Positioned(
      top: topPosition.toDouble() + 1.5,
      left: 2.0,
      right: 2.0,
      child: SizedBox(
        height: (block.spanPeriods * rowHeight - 4.0).clamp(24.0, double.infinity),
        child: Material(
          color: bgColor,
          elevation: isNowActive ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_cardRadius),
            side: BorderSide(
              color: isNowActive
                  ? theme.colorScheme.primary
                  : borderColor.withValues(alpha: 0.75),
              width: isNowActive ? 2.2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onCourseTap(block.course),
            borderRadius: BorderRadius.circular(_cardRadius),
            splashColor: fgColor.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(_cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 課程名稱：置中，依語系自動顯示中／英文
                  Text(
                    formatDisplayCourseName(
                      block.course.localizedName(Localizations.localeOf(context)),
                    ),
                    maxLines: block.spanPeriods > 1 ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      height: 1.2,
                    ),
                  ),
                  if (block.course
                          .localizedTeacher(Localizations.localeOf(context))
                          ?.isNotEmpty ==
                      true) ...[
                    const SizedBox(height: 2),
                    Text(
                      block.course
                          .localizedTeacher(Localizations.localeOf(context))!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: fgColor.withValues(alpha: 0.78),
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  if (block.course.classroom?.isNotEmpty == true) ...[
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: fgColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        block.course.classroom!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fgColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                          fontFeatures: [const FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 取得今天是星期幾 (1=Monday ... 5=Friday)
  int _getTodayWeekday() {
    final now = DateTime.now();
    // DateTime.monday=1 ... DateTime.friday=5, saturday=6, sunday=7
    final weekday = now.weekday;
    if (weekday >= 1 && weekday <= 5) return weekday;
    return 1; // 週末預設顯示星期一
  }
}

/// 合併後的課程區塊 (跨多個連續節次)
class _MergedCourseBlock {
  const _MergedCourseBlock({
    required this.course,
    required this.startPeriod,
    required this.endPeriod,
    required this.spanPeriods,
  });

  final Course course;
  final String startPeriod;
  final String endPeriod;
  final int spanPeriods;
}
