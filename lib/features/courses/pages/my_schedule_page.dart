// 課表頁面
// 學期切換、週課表網格、課程詳情、Riverpod 狀態管理

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/api/models/course_models.dart';
import '../../../core/api/models/common_models.dart';
import '../../../core/api/services/wac_course_catalog.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../../core/auth/review_demo_account.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';

/// Intent for Ctrl+R (normal refresh)
class _RefreshIntent extends Intent {
  const _RefreshIntent();
}

/// Intent for Ctrl+Shift+R (force refresh with WAC)
class _ForceRefreshIntent extends Intent {
  const _ForceRefreshIntent();
}

/// 週課表表格視圖 (節次=列, 星期=欄) - M3 風格重構
/// 高醫節次：1~9 (日間), A~D (夜間)；星期：一~五 (移除週六)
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
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  timeParts[1],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10,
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
                    block.course.localizedName(Localizations.localeOf(context)),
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
                        fontSize: 10,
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
                          fontSize: 9,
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

/// 課表狀態
@immutable
class ScheduleState {
  const ScheduleState({
    this.courses = const [],
    this.semesters = const [],
    this.currentSemester,
    this.isLoading = true,
    this.isRefreshing = false,
    this.error,
  });

  final List<Course> courses;
  final List<SemesterInfo> semesters;
  final String? currentSemester;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;

  ScheduleState copyWith({
    List<Course>? courses,
    List<SemesterInfo>? semesters,
    String? currentSemester,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
  }) {
    return ScheduleState(
      courses: courses ?? this.courses,
      semesters: semesters ?? this.semesters,
      currentSemester: currentSemester ?? this.currentSemester,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error,
    );
  }
}

/// 課表 Notifier（保留狀態避免切換底部導覽分頁重複載入）
class ScheduleNotifier extends Notifier<ScheduleState> {
  static const String _cacheKey = 'schedule_data_v2';
  bool _isFetching = false;

  @override
  ScheduleState build() {
    // 監聽登入帳號變化：未登入時不預先觸發請求避免快取「請先登入」錯誤；
    // 首次登入完成或切換帳號時自動重新載入課表。
    final userId = ref.watch(
      currentUserCredentialsProvider.select((c) => c?['userId']),
    );
    final isOfflineBypass = ref.watch(
      authControllerProvider.select((s) => s.isOfflineBypass),
    );
    _isFetching = false;
    if ((userId == null || userId.isEmpty) && !isOfflineBypass) {
      debugPrint('[ScheduleNotifier] build() — 尚未登入，待登入後自動載入課表');
      return const ScheduleState(isLoading: false);
    }
    debugPrint('[ScheduleNotifier] build() — 已登入 ($userId)，排程 _loadSchedule');
    scheduleMicrotask(() async {
      try {
        await _loadSchedule();
      } catch (e, st) {
        debugPrint('[ScheduleNotifier] microtask error: $e\n$st');
      }
    });
    return const ScheduleState(isLoading: true);
  }

  /// 載入課表（快取優先：命中已補齊節次的快取直接秒顯，不重複請求）
  Future<void> _loadSchedule({bool bypassCache = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    final endpoints = ref.read(endpointsProvider);
    final cache = ref.read(cacheServiceProvider);
    final hasExistingCourses = state.courses.isNotEmpty;

    state = state.copyWith(
      isLoading: !hasExistingCourses,
      isRefreshing: hasExistingCourses,
      error: null,
    );

    try {
      final currentCredentials = ref.read(currentUserCredentialsProvider);
      if (ReviewDemoAccount.isDemoUser(currentCredentials?['userId'])) {
        _processScheduleData(
          ReviewDemoAccount.demoScheduleData,
          ReviewDemoAccount.demoSemesters,
          fallbackSemester: '115-1',
        );
        return;
      }

      if (!bypassCache) {
        final cached = await cache.getSimple<Map<dynamic, dynamic>>(
          CacheBoxes.courses,
          _cacheKey,
        );
        if (cached != null && cached['_schedule_data'] == true) {
          try {
            final data = ScheduleData.fromJson(
              Map<String, dynamic>.from(cached['data'] as Map<dynamic, dynamic>),
            );
            final cachedSemesters = (cached['semesters'] as List?)
                    ?.whereType<Map>()
                    .map((e) => SemesterInfo.fromJson(Map<String, dynamic>.from(e)))
                    .toList() ??
                const <SemesterInfo>[];
            final hasPeriods = data.courses.any((c) => c.periods.isNotEmpty);
            final hasValidYearSem = data.courses.any((c) {
              final parts = c.id.split('-');
              return parts.length >= 2 && parts[0] != '0' && parts[1] != '0';
            });

            if (data.courses.isNotEmpty && hasPeriods && hasValidYearSem) {
              debugPrint(
                '[ScheduleNotifier] 命中完整課表快取 (${data.courses.length} 門課)，直接顯示',
              );
              _processScheduleData(
                data,
                cachedSemesters,
                fallbackSemester: cached['currentSemester']?.toString(),
              );
              return;
            }
            debugPrint('[ScheduleNotifier] 快取不完整，清除並重新下載');
            await cache.delete(CacheBoxes.courses, _cacheKey);
          } catch (e) {
            debugPrint('[ScheduleNotifier] cache 解析失敗，清除: $e');
            await cache.delete(CacheBoxes.courses, _cacheKey);
          }
        }
      }

      if (ref.read(authControllerProvider).isOfflineBypass) {
        state = state.copyWith(isLoading: false, isRefreshing: false);
        return;
      }

      final credentials = ref.read(currentUserCredentialsProvider);
      if (credentials == null) {
        throw Exception('請先登入');
      }

      final userId = credentials['userId']!;
      final password = credentials['password']!;

      final semesters = await endpoints.courses.getSemesters(
        userId: userId,
        password: password,
      );
      debugPrint('[ScheduleNotifier] 學期清單: ${semesters.length} 筆');

      final response = await endpoints.courses.getSchedule(
        userId: userId,
        password: password,
      );

      if (response != null && response.success && response.data != null) {
        final rawData = response.data!;
        final currentSem = _resolveCurrentSemester(semesters, rawData.semester);

        // 先顯示基本課表並補齊 WAC 節次，補齊完成後將完整資料回寫快取
        final enrichedData = await _enrichWithWacCatalog(rawData);
        _processScheduleData(
          enrichedData,
          semesters,
          fallbackSemester: currentSem,
        );

        try {
          await cache.setSimple(
            CacheBoxes.courses,
            _cacheKey,
            <String, dynamic>{
              '_schedule_data': true,
              'currentSemester': currentSem,
              'semesters': semesters
                  .map(
                    (s) => <String, dynamic>{
                      'id': s.id,
                      'name': s.name,
                      'isCurrent': s.isCurrent,
                      'startDate': s.startDate,
                      'endDate': s.endDate,
                    },
                  )
                  .toList(),
              'data': enrichedData.toJson(),
            },
            ttl: CacheTTL.courses,
          );
          debugPrint('[ScheduleNotifier] 已寫入完整含節次課表快取');
        } catch (e) {
          debugPrint('[ScheduleNotifier] 快取寫入失敗: $e');
        }
      } else {
        throw Exception(response?.message ?? '取得課表失敗');
      }
    } catch (e) {
      debugPrint('[ScheduleNotifier] 載入課表失敗: $e');
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: state.courses.isEmpty ? '載入課表失敗: $e' : null,
      );
    } finally {
      _isFetching = false;
    }
  }

  /// 用 wac 全校課表 CSV 補齊節次/星期/教室（完整展開同一課程多時段）
  Future<ScheduleData> _enrichWithWacCatalog(ScheduleData data) async {
    final cache = ref.read(cacheServiceProvider);

    if (data.courses.isEmpty) {
      return data;
    }

    final firstId = data.courses.first.id;
    final idParts = firstId.split('-');
    final year = idParts.isNotEmpty ? idParts[0] : '';
    final sem = idParts.length > 1 ? idParts[1] : '';

    if (year.isEmpty || sem.isEmpty) {
      return data;
    }

    final catalogCacheKey = 'wac_catalog_${year}_$sem';
    WacCourseCatalog? catalog;

    final cachedCatalog = await cache.getSimple<Map<dynamic, dynamic>>(
      CacheBoxes.courses,
      catalogCacheKey,
    );
    if (cachedCatalog != null) {
      catalog = WacCourseCatalog.fromJson(Map<String, dynamic>.from(cachedCatalog));
      if (catalog.length == 0) {
        await cache.delete(CacheBoxes.courses, catalogCacheKey);
        catalog = null;
      } else {
        debugPrint('[ScheduleNotifier] wac 目錄從快取載入: ${catalog.length} 筆');
      }
    }

    if (catalog == null) {
      try {
        final seqnos = data.courses
            .map((c) => c.seqno?.trim() ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();
        debugPrint('[ScheduleNotifier] 正在透過公開 HTML 查詢 wac 課表時段: $year-$sem (${seqnos.length} 門)');
        catalog = await WacCourseCatalog.loadBySeqnos(
          year,
          sem,
          seqnos,
        ).timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            throw TimeoutException('wac 查詢超時', const Duration(seconds: 20));
          },
        );
        if (catalog.length > 0) {
          await cache.setSimple(
            CacheBoxes.courses,
            catalogCacheKey,
            catalog.toJson(),
            ttl: CacheTTL.courses,
          );
        }
      } catch (e) {
        debugPrint('[ScheduleNotifier] wac 目錄下載失敗: $e — 將以無節次模式顯示課表');
        catalog = null;
      }
    }

    if (catalog == null) {
      return data;
    }

    final enrichedCourses = <Course>[];
    for (final course in data.courses) {
      if (course.seqno == null || course.seqno!.isEmpty) {
        enrichedCourses.add(course);
        continue;
      }
      final wacEntries = catalog.findBySeqno(course.seqno!.trim());
      if (wacEntries.isEmpty) {
        enrichedCourses.add(course);
        continue;
      }

      // 展開同一門課的所有上課時段（避免多天上課只顯示第一天）
      for (final wac in wacEntries) {
        final periods = wac.expandedPeriods;
        if (periods.isEmpty) continue;
        enrichedCourses.add(
          course.copyWith(
            weekday: int.tryParse(wac.weekday) ?? course.weekday,
            startTime: KmuPeriod.startTimeOf(periods.first) ?? course.startTime,
            endTime: KmuPeriod.endTimeOf(periods.last) ?? course.endTime,
            periods: periods,
            classroom: wac.room.isNotEmpty ? wac.room : course.classroom,
            periodCode: periods.first,
            credit: course.credit > 0 ? course.credit : wac.credit,
          ),
        );
      }
    }

    return ScheduleData(
      courses: enrichedCourses,
      semester: data.semester,
      totalCredits: data.totalCredits,
    );
  }

  String? _resolveCurrentSemester(
    List<SemesterInfo> semesters,
    String? fallback,
  ) {
    if (semesters.isNotEmpty) {
      return semesters
          .firstWhere((s) => s.isCurrent, orElse: () => semesters.first)
          .id;
    }
    return fallback ?? state.currentSemester;
  }

  void _processScheduleData(
    ScheduleData data,
    List<SemesterInfo> semesters, {
    String? fallbackSemester,
  }) {
    final currentSem = _resolveCurrentSemester(
      semesters,
      fallbackSemester ?? data.semester,
    );

    state = state.copyWith(
      courses: data.courses,
      semesters: semesters.isNotEmpty ? semesters : state.semesters,
      currentSemester: currentSem,
      isLoading: false,
      isRefreshing: false,
      error: null,
    );

    // 同步課表資料到 Android 桌面小工具（5 天 / 3 天 / 當天）
    unawaited(_syncToDesktopWidgets(data.courses, currentSem));
  }

  static const MethodChannel _widgetChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  Future<void> _syncToDesktopWidgets(
    List<Course> courses,
    String? semester,
  ) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final colorMap = allocateCourseMacaronColors(courses);
      final lang = ref.read(localeProvider)?.languageCode ?? '';
      // 僅同步具備實際排定上課時段的課程，避免無節次課程（如大學入門）套用預設週一 08:00-08:50
      final scheduledCourses = courses.where((c) => c.hasScheduledTime);
      final payload = scheduledCourses.map((c) {
        final colorKey = normalizeCourseColorKey(c);
        final colorIdx = colorMap[colorKey] ?? 0;
        final pair = resolveCourseMacaronPair(c, colorMap);
        return <String, dynamic>{
          'id': c.id,
          'name': c.name,
          'englishName': c.englishco ?? '',
          'classroom': c.classroom ?? '',
          'teacher': c.localizedTeacher(const Locale('zh')) ?? '',
          'englishTeacher': c.localizedTeacher(const Locale('en')) ?? '',
          'weekday': c.weekday,
          'startTime': c.startTime,
          'endTime': c.endTime,
          'periods': c.periods,
          'colorIndex': colorIdx,
          'lightBg': pair.lightBg.toARGB32(),
          'lightFg': pair.lightFg.toARGB32(),
          'lightBorder': pair.lightBorder.toARGB32(),
          'darkBg': pair.darkBg.toARGB32(),
          'darkFg': pair.darkFg.toARGB32(),
          'darkBorder': pair.darkBorder.toARGB32(),
        };
      }).toList();
      await _widgetChannel.invokeMethod<bool>(
        'syncScheduleWidget',
        <String, dynamic>{
          'semester': semester ?? '',
          'coursesJson': jsonEncode(payload),
          'lang': lang,
        },
      );
    } catch (e) {
      debugPrint('[ScheduleNotifier] 同步桌面小工具失敗: $e');
    }
  }

  /// 刷新（保留現有課表畫面，背景更新完成後無縫替換）
  /// [forceWacRefresh] 為 true 時同時清除 WAC 全校課表 CSV 快取
  Future<void> refresh({bool forceWacRefresh = false}) async {
    final cache = ref.read(cacheServiceProvider);
    await cache.delete(CacheBoxes.courses, _cacheKey);
    await cache.delete(CacheBoxes.courses, 'schedule_data'); // 清理舊版鍵
    if (forceWacRefresh) {
      final currentState = state;
      if (currentState.currentSemester != null) {
        final parts = currentState.currentSemester!.split('-');
        if (parts.length >= 2) {
          final catalogCacheKey = 'wac_catalog_${parts[0]}_${parts[1]}';
          await cache.delete(CacheBoxes.courses, catalogCacheKey);
        }
      }
    }
    await _loadSchedule(bypassCache: true);
  }

  /// 顯示課程詳細資料 Dialog
  void showCourseDetail(BuildContext context, Course course) {
    final endpoints = ref.read(endpointsProvider);
    final parts = course.id.split('-');
    final seq = parts.length >= 3 ? parts[2].trim() : '';

    late final Future<Map<String, dynamic>?> detailFuture;
    final credentials = ref.read(currentUserCredentialsProvider);
    if (ReviewDemoAccount.isDemoUser(credentials?['userId'])) {
      detailFuture = Future.value(ReviewDemoAccount.demoCourseDetail(course));
    } else if (seq.isNotEmpty) {
      if (credentials != null) {
        detailFuture = endpoints.courses.getClassDetail(
          seq: seq,
          userId: credentials['userId']!,
          password: credentials['password']!,
        );
      } else {
        detailFuture = Future.value(null);
      }
    } else {
      detailFuture = Future.value(null);
    }

    final dialogLocale = Localizations.localeOf(context);
    final isEn = dialogLocale.languageCode == 'en';
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(course.localizedName(dialogLocale)),
        content: FutureBuilder<Map<String, dynamic>?>(
          future: detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (!snapshot.hasData || snapshot.data == null) {
              return Text(isEn ? 'No details available' : '無詳細資料');
            }
            final detail = snapshot.data as Map<String, dynamic>;
            final smText = isEn
                ? ((detail['esm']?.toString().trim().isNotEmpty == true)
                    ? detail['esm'].toString()
                    : (detail['sm']?.toString() ?? ''))
                : (detail['sm']?.toString() ?? '');
            final deptText = isEn
                ? ((detail['edeptnam']?.toString().trim().isNotEmpty == true)
                    ? detail['edeptnam'].toString()
                    : (detail['deptnam']?.toString() ?? ''))
                : (detail['deptnam']?.toString() ?? '');
            final teacherText = formatLocalizedPersonName(
              locale: dialogLocale,
              zhName: detail['teafnam']?.toString() ?? course.teafnam ?? course.teacher,
              enName: detail['teafenam']?.toString() ?? course.teafenam,
            );
            final detailRoom = detail['roomNo']?.toString().trim() ?? '';
            final roomText = detailRoom.isNotEmpty
                ? detailRoom
                : (course.classroom?.trim() ?? '');
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DetailRow(isEn ? 'Course Code' : '課程代碼', detail['cono']?.toString() ?? ''),
                  _DetailRow(isEn ? 'Credits' : '學分', detail['credit']?.toString() ?? ''),
                  _DetailRow(isEn ? 'Type' : '必選修', smText),
                  _DetailRow(isEn ? 'Department' : '開課系所', deptText),
                  _DetailRow(isEn ? 'Instructor' : '授課教師', teacherText),
                  _DetailRow(isEn ? 'Room' : '教室', roomText),
                  if (detail['outline'] != null && detail['outline'] is List) ...[
                    const SizedBox(height: 12),
                    Text(isEn ? 'Syllabus' : '大綱', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ..._buildOutlineList(detail['outline'] as List),
                  ],
                  if (detail['textbook'] != null && detail['textbook'] is List) ...[
                    const SizedBox(height: 12),
                    Text(isEn ? 'Textbooks' : '教科書', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ..._buildTextbookList(detail['textbook'] as List),
                  ],
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEn ? 'Close' : '關閉'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// 將 outline list 轉為 Text widgets
List<Widget> _buildOutlineList(List outlineList) {
  return outlineList.map((item) {
    final m = item as Map?;
    return Text(m?['syllabn']?.toString() ?? '');
  }).toList();
}

/// 將 textbook list 轉為 Text widgets
List<Widget> _buildTextbookList(List textbookList) {
  return textbookList.map((item) {
    final t = item as Map?;
    return Text('${t?['title']} (${t?['author']}, ${t?['pub']})');
  }).toList();
}

/// 課表頁面
class MySchedulePage extends ConsumerStatefulWidget {
  const MySchedulePage({super.key});

  @override
  ConsumerState<MySchedulePage> createState() => _MySchedulePageState();
}

class _MySchedulePageState extends ConsumerState<MySchedulePage> {
  static const MethodChannel _platformChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  final GlobalKey _exportBoundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _showPinWidgetSheet(BuildContext context) async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    final options = [
      (
        mode: '1day',
        icon: Icons.view_day_outlined,
        title: isEn ? "Today's Schedule (Small)" : '今日課表（小）',
        subtitle: isEn ? 'Compact daily list' : '精簡顯示今日課程與時間',
      ),
      (
        mode: '3day',
        icon: Icons.view_week_outlined,
        title: isEn ? '3-Day Schedule (Medium)' : '三日課表（中）',
        subtitle: isEn ? 'Today + next 2 days' : '今日與未來兩天課程總覽',
      ),
      (
        mode: '5day',
        icon: Icons.calendar_view_week_outlined,
        title: isEn ? '5-Day Weekly Schedule (Large)' : '週課表（大）',
        subtitle: isEn ? 'Full Mon–Fri timetable grid' : '完整週一至週五格狀課表',
      ),
    ];

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                child: Text(
                  isEn ? 'Add Home Screen Widget' : '加入桌面小工具',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              M3SegmentedContainer(
                children: [
                  for (final opt in options)
                    ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          opt.icon,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        opt.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(opt.subtitle),
                      trailing: Icon(
                        Icons.add_circle_outline_rounded,
                        color: cs.primary,
                      ),
                      onTap: () async {
                        Navigator.of(sheetCtx).pop();
                        await _pinScheduleWidget(opt.mode);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pinScheduleWidget(String mode) async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    bool pinned = false;
    try {
      pinned = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
              .invokeMethod<bool>('pinScheduleWidget', {'mode': mode}) ??
          false;
    } catch (_) {
      pinned = false;
    }
    if (!mounted) return;
    if (!pinned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEn
                ? 'Please long-press your home screen and add the Ikmu Plus widget manually.'
                : '此桌面啟動器不支援一鍵釘選，請長按桌面空白處手動新增「Ikmu Plus」小工具',
          ),
        ),
      );
    }
  }

  Future<void> _exportScheduleImage(ScheduleState state) async {
    if (_isExporting) return;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    setState(() => _isExporting = true);
    try {
      final pngBytes = await _renderA4SchedulePng(
        courses: state.courses,
        semester: state.currentSemester,
        theme: theme,
        isEn: isEn,
      );
      final sem = (state.currentSemester ?? 'schedule')
          .replaceAll(RegExp(r'[^0-9A-Za-z_-]'), '_');
      final ts = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'IkmuPlus_A4_${sem}_$ts.png';

      if (!kIsWeb && Platform.isAndroid) {
        final savedPath = await _platformChannel.invokeMethod<String>(
          'saveImageToGallery',
          <String, dynamic>{
            'bytes': pngBytes,
            'fileName': fileName,
          },
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              savedPath != null && savedPath.isNotEmpty
                  ? '${l10n.scheduleExportSuccess} (A4 · $fileName)'
                  : l10n.scheduleExportSuccess,
            ),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.scheduleExportSuccess)),
        );
      }
    } catch (e) {
      debugPrint('[MySchedulePage] 匯出課表圖片失敗: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.scheduleExportFailed}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  /// 以標準 A4 直向比例 (1488 × 2104, 210:297) 離屏繪製高解析馬卡龍課表 PNG
  Future<Uint8List> _renderA4SchedulePng({
    required List<Course> courses,
    required String? semester,
    required ThemeData theme,
    required bool isEn,
  }) async {
    const double width = 1488.0;
    const double height = 2104.0; // 標準 A4 比例 (1 : 1.414)
    const double margin = 36.0;
    const double headerH = 124.0;
    const double dayHeaderH = 74.0;
    const double timeColW = 118.0;

    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // 至少保留日間 1~9 節；若有夜間課程 (A~D) 則延伸至最晚有課的節次，減少底部空白
    final allPeriods = KmuPeriod.all;
    final fullIndexMap = <String, int>{
      for (int i = 0; i < allPeriods.length; i++) allPeriods[i].code: i,
    };
    int lastPeriodIdx = 8; // index 8 = 第 9 節
    for (final c in courses) {
      if (c.weekday < 1 || c.weekday > 5) continue;
      for (final p in c.periods) {
        final idx = fullIndexMap[p];
        if (idx != null && idx > lastPeriodIdx) {
          lastPeriodIdx = idx;
        }
      }
    }
    final periods = allPeriods.sublist(0, lastPeriodIdx + 1);
    final colorMap = allocateCourseMacaronColors(courses);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

    // 1. A4 紙張底色
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = cs.surface,
    );

    // 2. 頁首標題列（置中，不含 App 名稱與匯出時間）
    final semPrefix = (semester != null && semester.isNotEmpty) ? '$semester ' : '';
    final mainHeaderText = isEn ? '${semPrefix}My Schedule' : '$semPrefix我的課表';
    final subHeaderText = isEn ? 'KMU Mobile Schedule' : '高雄醫學大學行動課表';

    _paintCenteredText(
      canvas,
      mainHeaderText,
      const Offset(width / 2, margin + 36),
      TextStyle(
        color: cs.primary,
        fontSize: 48,
        fontWeight: FontWeight.w700,
      ),
      maxWidth: width - margin * 2,
    );

    _paintCenteredText(
      canvas,
      subHeaderText,
      const Offset(width / 2, margin + 90),
      TextStyle(
        color: cs.onSurfaceVariant,
        fontSize: 24,
        fontWeight: FontWeight.w500,
      ),
      maxWidth: width - margin * 2,
    );

    // 3. 表格外框卡片
    const tableTop = margin + headerH;
    const tableRect = Rect.fromLTRB(margin, tableTop, width - margin, height - margin);
    final tableRRect = RRect.fromRectAndRadius(tableRect, const Radius.circular(24));
    canvas.drawRRect(tableRRect, Paint()..color = cs.surfaceContainerLowest);
    canvas.drawRRect(
      tableRRect,
      Paint()
        ..color = cs.outlineVariant
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 星期表頭
    final dayBarRect = Rect.fromLTWH(tableRect.left, tableRect.top, tableRect.width, dayHeaderH);
    canvas.save();
    canvas.clipRRect(tableRRect);
    canvas.drawRect(dayBarRect, Paint()..color = cs.surfaceContainerLow);

    final colW = (tableRect.width - timeColW) / 5.0;
    final days = isEn
        ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']
        : const ['週一', '週二', '週三', '週四', '週五'];
    for (int d = 0; d < 5; d++) {
      final cx = tableRect.left + timeColW + d * colW + colW / 2;
      _paintCenteredText(
        canvas,
        days[d],
        Offset(cx, tableRect.top + dayHeaderH / 2),
        TextStyle(
          color: cs.onSurface,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    // 格線與時間欄
    final bodyTop = tableRect.top + dayHeaderH;
    final rowH = (tableRect.bottom - bodyTop) / periods.length;
    final gridPaint = Paint()
      ..color = cs.outlineVariant.withValues(alpha: 0.5)
      ..strokeWidth = 1.4;

    for (int i = 0; i < periods.length; i++) {
      final y = bodyTop + i * rowH;
      canvas.drawLine(Offset(tableRect.left, y), Offset(tableRect.right, y), gridPaint);
      final p = periods[i];
      final parts = p.timeRange.split('-');
      _paintCenteredText(
        canvas,
        p.code,
        Offset(tableRect.left + timeColW / 2, y + rowH * 0.30),
        TextStyle(color: cs.onSurface, fontSize: 30, fontWeight: FontWeight.w700),
      );
      if (parts.length == 2) {
        _paintCenteredText(
          canvas,
          '${parts[0]}\n${parts[1]}',
          Offset(tableRect.left + timeColW / 2, y + rowH * 0.68),
          TextStyle(color: cs.onSurfaceVariant, fontSize: 19, fontWeight: FontWeight.w500, height: 1.2),
        );
      }
    }
    for (int d = 0; d < 5; d++) {
      final x = tableRect.left + timeColW + d * colW;
      canvas.drawLine(Offset(x, tableRect.top), Offset(x, tableRect.bottom), gridPaint);
    }

    // 4. 合併連續節次並繪製馬卡龍課程方塊
    final periodIndexMap = <String, int>{
      for (int i = 0; i < periods.length; i++) periods[i].code: i,
    };

    for (final c in courses) {
      if (c.weekday < 1 || c.weekday > 5 || c.periods.isEmpty) continue;
      final idxs = c.periods
          .map((p) => periodIndexMap[p])
          .whereType<int>()
          .toList()
        ..sort();
      if (idxs.isEmpty) continue;

      final spans = <(int, int)>[];
      int s = idxs.first;
      int prev = s;
      for (int k = 1; k < idxs.length; k++) {
        if (idxs[k] == prev + 1) {
          prev = idxs[k];
        } else {
          spans.add((s, prev));
          s = idxs[k];
          prev = s;
        }
      }
      spans.add((s, prev));

      final pair = resolveCourseMacaronPair(c, colorMap);
      final bg = isDark ? pair.darkBg : pair.lightBg;
      final fg = isDark ? pair.darkFg : pair.lightFg;
      final border = isDark ? pair.darkBorder : pair.lightBorder;

      for (final (startIdx, endIdx) in spans) {
        final left = tableRect.left + timeColW + (c.weekday - 1) * colW + 5;
        final right = tableRect.left + timeColW + c.weekday * colW - 5;
        final top = bodyTop + startIdx * rowH + 4;
        final bottom = bodyTop + (endIdx + 1) * rowH - 4;
        final blockRect = Rect.fromLTRB(left, top, right, bottom);
        final blockRRect = RRect.fromRectAndRadius(
          blockRect,
          const Radius.circular(14),
        );
        canvas.drawRRect(blockRRect, Paint()..color = bg);
        canvas.drawRRect(
          blockRRect,
          Paint()
            ..color = border
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );

        // 依 App 內課表格子排版：課程名稱、教師、教室膠囊標籤皆水平與垂直置中
        canvas.save();
        canvas.clipRRect(blockRRect);

        final innerW = (right - left) - 16;
        final innerH = (bottom - top) - 12;
        final centerX = (left + right) / 2;
        final centerY = (top + bottom) / 2;
        final spanCount = endIdx - startIdx + 1;
        final isMulti = spanCount > 1;

        final double nameFontSize = isMulti ? 30.0 : 26.0;
        final double teacherFontSize = isMulti ? 22.0 : 19.0;
        final double roomFontSize = isMulti ? 21.0 : 18.0;
        final double pillPadH = isMulti ? 14.0 : 10.0;
        final double pillPadV = isMulti ? 5.0 : 3.0;
        final double gapAfterName = isMulti ? 10.0 : 5.0;
        final double gapAfterTeacher = isMulti ? 10.0 : 5.0;

        final exportLocale = Locale(isEn ? 'en' : 'zh');
        final nameTp = TextPainter(
          text: TextSpan(
            text: c.localizedName(exportLocale),
            style: TextStyle(
              color: fg,
              fontSize: nameFontSize,
              fontWeight: FontWeight.w700,
              height: 1.22,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: isMulti ? 4 : 2,
          ellipsis: '…',
        )..layout(maxWidth: innerW);

        final teacherStr = c.localizedTeacher(exportLocale)?.trim() ?? '';
        TextPainter? teacherTp;
        if (teacherStr.isNotEmpty) {
          teacherTp = TextPainter(
            text: TextSpan(
              text: teacherStr,
              style: TextStyle(
                color: fg.withValues(alpha: 0.80),
                fontSize: teacherFontSize,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: innerW);
        }

        final roomStr = c.classroom?.trim() ?? '';
        TextPainter? roomTp;
        if (roomStr.isNotEmpty) {
          roomTp = TextPainter(
            text: TextSpan(
              text: roomStr,
              style: TextStyle(
                color: fg,
                fontSize: roomFontSize,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: (innerW - pillPadH * 2).clamp(24.0, innerW));
        }

        final double roomPillH =
            roomTp != null ? roomTp.height + pillPadV * 2 : 0.0;

        // 依可用高度決定要繪製的元素（優先保留課程名稱與教室）
        bool showTeacher = teacherTp != null;
        bool showRoom = roomTp != null;

        double computeTotalH() {
          double h = nameTp.height;
          if (showTeacher && teacherTp != null) {
            h += gapAfterName + teacherTp.height;
          }
          if (showRoom && roomTp != null) {
            h += (showTeacher ? gapAfterTeacher : gapAfterName) + roomPillH;
          }
          return h;
        }

        if (computeTotalH() > innerH && showTeacher) {
          showTeacher = false;
        }
        if (computeTotalH() > innerH && showRoom) {
          showRoom = false;
        }

        final totalH = computeTotalH();
        double curY = centerY - totalH / 2;

        nameTp.paint(canvas, Offset(centerX - nameTp.width / 2, curY));
        curY += nameTp.height;

        if (showTeacher && teacherTp != null) {
          curY += gapAfterName;
          teacherTp.paint(canvas, Offset(centerX - teacherTp.width / 2, curY));
          curY += teacherTp.height;
        }

        if (showRoom && roomTp != null) {
          curY += showTeacher ? gapAfterTeacher : gapAfterName;
          final pillW = (roomTp.width + pillPadH * 2).clamp(0.0, innerW);
          final pillRect = Rect.fromLTWH(
            centerX - pillW / 2,
            curY,
            pillW,
            roomPillH,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(pillRect, Radius.circular(isMulti ? 12 : 9)),
            Paint()..color = fg.withValues(alpha: 0.11),
          );
          roomTp.paint(
            canvas,
            Offset(
              centerX - roomTp.width / 2,
              curY + (roomPillH - roomTp.height) / 2,
            ),
          );
        }

        canvas.restore();
      }
    }

    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw Exception('PNG encoding failed');
    }
    return byteData.buffer.asUint8List();
  }

  void _paintCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style, {
    double? maxWidth,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: maxWidth != null ? 1 : null,
      ellipsis: maxWidth != null ? '…' : null,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  Widget build(BuildContext context) {
      final state = ref.watch(scheduleProvider);
      final notifier = ref.read(scheduleProvider.notifier);
      final l10n = AppLocalizations.of(context);

      return FocusScope(
        autofocus: true,
        child: Shortcuts(
          shortcuts: <LogicalKeySet, Intent>{
            LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyR): const _RefreshIntent(),
            LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.shift, LogicalKeyboardKey.keyR): const _ForceRefreshIntent(),
          },
          child: Actions(
            actions: <Type, Action<Intent>>{
              _RefreshIntent: CallbackAction<_RefreshIntent>(onInvoke: (_) {
                debugPrint('[MySchedulePage] Ctrl+R triggered');
                notifier.refresh();
                return null;
              }),
              _ForceRefreshIntent: CallbackAction<_ForceRefreshIntent>(onInvoke: (_) {
                debugPrint('[MySchedulePage] Ctrl+Shift+R triggered');
                notifier.refresh(forceWacRefresh: true);
                return null;
              }),
            },
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Text(l10n.scheduleTitle),
                bottom: state.isRefreshing && state.courses.isNotEmpty
                    ? const PreferredSize(
                        preferredSize: Size.fromHeight(3),
                        child: LinearProgressIndicator(minHeight: 3),
                      )
                    : null,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.widgets_outlined),
                    tooltip: Localizations.localeOf(context).languageCode == 'en'
                        ? 'Add Home Screen Widget'
                        : '加入桌面小工具',
                    onPressed: () => _showPinWidgetSheet(context),
                  ),
                  if (state.courses.isNotEmpty)
                    IconButton(
                      icon: _isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.image_outlined),
                      tooltip: l10n.scheduleExportImage,
                      onPressed: _isExporting
                          ? null
                          : () => _exportScheduleImage(state),
                    ),
                ],
              ),
              body: state.isLoading && state.courses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            '正在載入課表...',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    )
                  : state.error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 48,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  state.error!,
                                  style: Theme.of(context).textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                FilledButton.tonalIcon(
                                  onPressed: () => notifier.refresh(),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('重試'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => notifier.refresh(),
                          child: _buildScheduleView(context, state, notifier),
                        ),
            ),
          ),
        ),
      );
  }

  List<Course> _dedupeCourses(List<Course> courses) {
    final byKey = <String, Course>{};
    for (final c in courses) {
      final seq = c.seqno?.trim() ?? '';
      final key = seq.isNotEmpty ? seq : c.id;
      final existing = byKey[key];
      if (existing == null || c.credit > existing.credit) {
        byKey[key] = c;
      }
    }
    return byKey.values.toList();
  }

  String _formatCredits(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  void _showCreditsBreakdownSheet(
    BuildContext context,
    List<Course> uniqueCourses,
    double totalCredits,
    String? semester,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final isEn = locale.languageCode == 'en';

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEn ? 'Credit Summary' : '本學期學分統計',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (semester != null && semester.isNotEmpty)
                              Text(
                                isEn
                                    ? 'Semester $semester · ${uniqueCourses.length} courses'
                                    : '$semester 學期 · 共 ${uniqueCourses.length} 門課',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isEn
                              ? '${_formatCredits(totalCredits)} cr'
                              : '${_formatCredits(totalCredits)} 學分',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: uniqueCourses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (_, index) {
                      final c = uniqueCourses[index];
                      final teacher = c.localizedTeacher(locale);
                      return ListTile(
                        dense: true,
                        title: Text(
                          c.localizedName(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: (teacher != null && teacher.isNotEmpty)
                            ? Text(
                                teacher,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: Text(
                          isEn
                              ? '${_formatCredits(c.credit)} cr'
                              : '${_formatCredits(c.credit)} 學分',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleView(BuildContext context, ScheduleState state, ScheduleNotifier notifier) {
    final allCourses = state.courses;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final uniqueCourses = _dedupeCourses(allCourses);
    final totalCredits = uniqueCourses.fold<double>(
      0.0,
      (sum, c) => sum + c.credit,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (uniqueCourses.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: Material(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _showCreditsBreakdownSheet(
                  context,
                  uniqueCourses,
                  totalCredits,
                  state.currentSemester,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      if (state.currentSemester != null &&
                          state.currentSemester!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            state.currentSemester!,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isEn
                            ? '${uniqueCourses.length} courses'
                            : '${uniqueCourses.length} 門課',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 15,
                              color: cs.onPrimaryContainer,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isEn
                                  ? 'Total ${_formatCredits(totalCredits)} cr'
                                  : '總學分 ${_formatCredits(totalCredits)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        RepaintBoundary(
          key: _exportBoundaryKey,
          child: ColoredBox(
            color: cs.surface,
            child: SizedBox(
              height: 48.0 + KmuPeriod.all.length * 64.0,
              child: WeekScheduleGrid(
                courses: allCourses,
                onCourseTap: (course) => notifier.showCourseDetail(context, course),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 課表 Provider（保留狀態避免切換底部導覽分頁時重複載入）
final scheduleProvider = NotifierProvider<ScheduleNotifier, ScheduleState>(() {
  return ScheduleNotifier();
});