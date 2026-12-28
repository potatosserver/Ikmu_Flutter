// IRS 背景自動偵測服務
// 僅在所選課程「上課前 5 分鐘至下課後 5 分鐘」自動啟動前景服務與 MQTT 監聽，
// 過濾 MQTT retained 歷史殘留訊息與過期題目，避免非上課時間誤跳通知。

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../core/api/services/irs_mqtt_service.dart';
import '../../../core/services/notification_service.dart';
import '../../courses/pages/my_schedule_page.dart';

/// 被納入背景自動偵測的課程＋教師目標
class WatchedIrsCourse {
  const WatchedIrsCourse({
    required this.classId,
    required this.className,
    required this.teacherNo,
    required this.teacherName,
    this.seqno,
  });

  factory WatchedIrsCourse.fromJson(Map<String, dynamic> json) {
    return WatchedIrsCourse(
      classId: json['classId']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      teacherNo: json['teacherNo']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      seqno: json['seqno']?.toString(),
    );
  }

  final String classId;
  final String className;
  final String teacherNo;
  final String teacherName;
  final String? seqno;

  /// 唯一識別鍵（課程＋教師）
  String get key => '${classId}_$teacherNo';

  String get quickTopic => 'xnow_quick_${classId}_$teacherNo';
  String get normalTopic => 'xnow_normal_${classId}_$teacherNo';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'classId': classId,
        'className': className,
        'teacherNo': teacherNo,
        'teacherName': teacherName,
        'seqno': seqno,
      };
}

/// IRS 背景自動偵測狀態
class IrsBackgroundMonitorState {
  const IrsBackgroundMonitorState({
    this.enabled = false,
    this.watchedCourses = const <WatchedIrsCourse>[],
    this.activeCourses = const <WatchedIrsCourse>[],
    this.isConnected = false,
    this.isServiceRunning = false,
    this.lastDetectedLabel,
  });

  final bool enabled;
  final List<WatchedIrsCourse> watchedCourses;

  /// 目前正處於「上課前 5 分鐘～下課後 5 分鐘」且正在監控的課程
  final List<WatchedIrsCourse> activeCourses;

  final bool isConnected;
  final bool isServiceRunning;
  final String? lastDetectedLabel;

  bool isWatched(String classId, String teacherNo) =>
      watchedCourses.any((c) => c.classId == classId && c.teacherNo == teacherNo);

  bool isActive(String classId, String teacherNo) =>
      activeCourses.any((c) => c.classId == classId && c.teacherNo == teacherNo);

  IrsBackgroundMonitorState copyWith({
    bool? enabled,
    List<WatchedIrsCourse>? watchedCourses,
    List<WatchedIrsCourse>? activeCourses,
    bool? isConnected,
    bool? isServiceRunning,
    String? lastDetectedLabel,
  }) {
    return IrsBackgroundMonitorState(
      enabled: enabled ?? this.enabled,
      watchedCourses: watchedCourses ?? this.watchedCourses,
      activeCourses: activeCourses ?? this.activeCourses,
      isConnected: isConnected ?? this.isConnected,
      isServiceRunning: isServiceRunning ?? this.isServiceRunning,
      lastDetectedLabel: lastDetectedLabel ?? this.lastDetectedLabel,
    );
  }
}

/// 待處理的 IRS 通知點擊導航目標
final irsPendingNotificationTargetProvider =
    StateProvider<IrsNotificationTarget?>((ref) => null);

/// IRS 背景自動偵測 Notifier
class IrsBackgroundMonitorNotifier extends Notifier<IrsBackgroundMonitorState> {
  static const String _enabledPrefKey = 'irs_bg_monitor_enabled';
  static const String _coursesPrefKey = 'irs_bg_monitor_courses';
  static const MethodChannel _nativeChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  static const Duration _windowCheckInterval = Duration(minutes: 1);

  /// 上課前／下課後緩衝時間（分鐘）
  static const int classWindowBufferMinutes = 5;

  Timer? _windowCheckTimer;

  @override
  IrsBackgroundMonitorState build() {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (!next.isLoggedIn) {
        final isFullLogout = previous?.isLoggedIn == true &&
            (next.userId == null || next.userId!.isEmpty);
        if (isFullLogout) {
          state = const IrsBackgroundMonitorState();
          unawaited(_persistConfig());
        }
        unawaited(_stopAll());
      } else if (state.enabled && state.watchedCourses.isNotEmpty) {
        _ensureWindowTimer();
        unawaited(_syncMonitoring());
      }
    });

    // 課表更新時重新評估目前是否在上課時段內
    ref.listen<ScheduleState>(scheduleProvider, (previous, next) {
      if (state.enabled &&
          state.watchedCourses.isNotEmpty &&
          next.courses.isNotEmpty) {
        unawaited(_syncMonitoring());
      }
    });

    ref.onDispose(() {
      _stopWindowTimer();
    });

    Future.microtask(_loadSavedConfig);
    return const IrsBackgroundMonitorState();
  }

  Future<void> _loadSavedConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_enabledPrefKey) ?? false;
      final rawList = prefs.getString(_coursesPrefKey);
      final courses = <WatchedIrsCourse>[];
      if (rawList != null && rawList.isNotEmpty) {
        final decoded = jsonDecode(rawList);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final c = WatchedIrsCourse.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (c.classId.isNotEmpty && c.teacherNo.isNotEmpty) {
                // 每門課僅保留單一監控老師，遷移舊版多選設定
                courses.removeWhere((existing) => existing.classId == c.classId);
                courses.add(c);
              }
            }
          }
        }
      }
      state = state.copyWith(enabled: enabled, watchedCourses: courses);
      if (enabled && courses.isNotEmpty) {
        _ensureWindowTimer();
        await _syncMonitoring();
      }
    } catch (e) {
      logger.w('[IrsBgMonitor] 讀取設定失敗', error: e);
    }
  }

  Future<void> _persistConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledPrefKey, state.enabled);
      await prefs.setString(
        _coursesPrefKey,
        jsonEncode(state.watchedCourses.map((c) => c.toJson()).toList()),
      );
    } catch (e) {
      logger.w('[IrsBgMonitor] 儲存設定失敗', error: e);
    }
  }

  /// 開啟或關閉背景自動偵測
  Future<void> setEnabled({required bool enabled}) async {
    state = state.copyWith(enabled: enabled);
    await _persistConfig();
    if (enabled && state.watchedCourses.isNotEmpty) {
      _ensureWindowTimer();
      await _syncMonitoring();
    } else {
      await _stopAll();
    }
  }

  /// 單選切換要背景偵測的課程老師（同課程同時僅允許選取單一老師）
  Future<void> toggleCourse(WatchedIrsCourse course) async {
    final current = List<WatchedIrsCourse>.from(state.watchedCourses);
    final idx = current.indexWhere((c) => c.key == course.key);
    if (idx >= 0) {
      current.removeAt(idx);
    } else {
      current.removeWhere((c) => c.classId == course.classId);
      current.add(course);
    }
    state = state.copyWith(watchedCourses: current);
    await _persistConfig();

    if (state.enabled && current.isNotEmpty) {
      _ensureWindowTimer();
      await _syncMonitoring();
    } else {
      await _stopAll();
    }
  }

  /// 批次勾選或取消多筆（課程＋教師）項目（每門課僅保留單一老師）
  Future<void> setCoursesSelected(
    List<WatchedIrsCourse> targets, {
    required bool selected,
  }) async {
    final current = List<WatchedIrsCourse>.from(state.watchedCourses);
    if (selected) {
      for (final target in targets) {
        current.removeWhere((c) => c.classId == target.classId);
        current.add(target);
      }
    } else {
      final removeClassIds = targets.map((t) => t.classId).toSet();
      current.removeWhere((c) => removeClassIds.contains(c.classId));
    }
    state = state.copyWith(watchedCourses: current);
    await _persistConfig();

    if (state.enabled && current.isNotEmpty) {
      _ensureWindowTimer();
      await _syncMonitoring();
    } else {
      await _stopAll();
    }
  }

  /// 清除所有監聽課程
  Future<void> clearCourses() async {
    state = state.copyWith(
      watchedCourses: const <WatchedIrsCourse>[],
      activeCourses: const <WatchedIrsCourse>[],
    );
    await _persistConfig();
    await _stopAll();
  }

  void _ensureWindowTimer() {
    // Android 由原生 AlarmManager 排程處理，不需額外每分鐘輪詢
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return;
    if (_windowCheckTimer != null) return;
    _windowCheckTimer = Timer.periodic(_windowCheckInterval, (_) {
      if (state.enabled && state.watchedCourses.isNotEmpty) {
        unawaited(_syncMonitoring());
      } else {
        _stopWindowTimer();
      }
    });
  }

  void _stopWindowTimer() {
    _windowCheckTimer?.cancel();
    _windowCheckTimer = null;
  }

  /// 取得目前課表（優先從 scheduleProvider，否則讀取本機快取）
  Future<List<Course>> _resolveScheduleCourses() async {
    final memCourses = ref.read(scheduleProvider).courses;
    if (memCourses.isNotEmpty) return memCourses;

    try {
      final cache = ref.read(cacheServiceProvider);
      final raw = await cache.getSimple<dynamic>(
        CacheBoxes.courses,
        'schedule_data_v2',
      );
      if (raw is Map && raw['courses'] is List) {
        return (raw['courses'] as List)
            .whereType<Map>()
            .map((e) => Course.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return const <Course>[];
  }

  /// 依目前時間與課表決定要啟動監控或進入待命（非上課時間不連線、不佔用通知列）
  Future<void> _syncMonitoring() async {
    final auth = ref.read(authControllerProvider);
    final userId = auth.userId;
    if (!auth.isLoggedIn ||
        userId == null ||
        userId.isEmpty ||
        !state.enabled ||
        state.watchedCourses.isEmpty) {
      await _stopAll();
      return;
    }

    final scheduleCourses = await _resolveScheduleCourses();
    final activeNow = filterActiveWatchedCourses(
      watchedCourses: state.watchedCourses,
      scheduleCourses: scheduleCourses,
      now: DateTime.now(),
    );

    // Android：交由原生 AlarmManager + IrsMonitorForegroundService (Paho MQTT) 獨立執行，
    // 支援滑掉 App 與重開機自動排程喚醒，並不再於 Dart 端建立背景 MQTT 連線。
    if (!kIsWeb && Platform.isAndroid) {
      final ansUserId = IrsMqttService.resolveAnsUserId(
        userId,
        auth.userProfile?.userType,
      );
      final windowsJson = buildScheduledWindowsJson(
        watchedCourses: state.watchedCourses,
        scheduleCourses: scheduleCourses,
      );
      try {
        final status = await _nativeChannel.invokeMapMethod<String, dynamic>(
          'syncConfig',
          <String, dynamic>{
            'enabled': state.enabled,
            'userId': ansUserId,
            'windowsJson': windowsJson,
          },
        );
        final running = status?['isRunning'] == true;
        final connected = status?['isConnected'] == true;
        final lastDetected = status?['lastDetectedLabel']?.toString();
        state = state.copyWith(
          activeCourses: activeNow,
          isServiceRunning: running || activeNow.isNotEmpty,
          isConnected: connected || (running && activeNow.isNotEmpty),
          lastDetectedLabel:
              (lastDetected != null && lastDetected.isNotEmpty)
                  ? lastDetected
                  : state.lastDetectedLabel,
        );
      } catch (e) {
        logger.w('[IrsBgMonitor] 同步原生排程與監控服務失敗', error: e);
      }
      return;
    }

    // iOS：同步上課前 5 分鐘本地排程提醒（即使 App 關閉也能提醒點開進入即時監控）
    if (!kIsWeb && Platform.isIOS) {
      final windowsJson = buildScheduledWindowsJson(
        watchedCourses: state.watchedCourses,
        scheduleCourses: scheduleCourses,
      );
      final decoded = jsonDecode(windowsJson);
      if (decoded is List) {
        unawaited(
          NotificationService.instance.syncIosClassReminders(
            decoded.whereType<Map<String, dynamic>>().toList(),
          ),
        );
      }
    }

    // iOS / 非 Android：不再執行 Dart 背景 MQTT，僅保留課程狀態更新與 iOS 本地排程提醒
    if (activeNow.isEmpty) {
      await _enterStandby();
      return;
    }
    state = state.copyWith(activeCourses: activeNow);
  }

  /// 主動從 Android 原生前景服務查詢最新執行與連線狀態，避免設定頁顯示舊狀態
  Future<void> refreshNativeStatus() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final status = await _nativeChannel.invokeMapMethod<String, dynamic>(
        'getBackgroundMonitorStatus',
      );
      final running = status?['isRunning'] == true;
      final connected = status?['isConnected'] == true;
      final lastDetected = status?['lastDetectedLabel']?.toString();
      final activeNow = filterActiveWatchedCourses(
        watchedCourses: state.watchedCourses,
        scheduleCourses: ref.read(scheduleProvider).courses,
        now: DateTime.now(),
      );
      state = state.copyWith(
        activeCourses: activeNow,
        isServiceRunning: running,
        isConnected: connected,
        lastDetectedLabel:
            (lastDetected != null && lastDetected.isNotEmpty)
                ? lastDetected
                : state.lastDetectedLabel,
      );
    } catch (e) {
      logger.w('[IrsBgMonitor] 查詢原生監控狀態失敗', error: e);
    }
  }

  /// 將已勾選課程與課表時段配對後序列化，供 Android 原生 AlarmManager 與前景服務使用
  static String buildScheduledWindowsJson({
    required List<WatchedIrsCourse> watchedCourses,
    required List<Course> scheduleCourses,
  }) {
    final windows = <Map<String, dynamic>>[];
    final seen = <String>{};
    for (final w in watchedCourses) {
      final wSeq = _normalize(w.seqno);
      final wId = _normalizeCode(w.classId);
      final wName = _normalize(w.className);
      for (final s in scheduleCourses) {
        if (s.weekday < 1 || s.weekday > 7) continue;
        final startMin = _parseMinutes(s.startTime);
        final endMin = _parseMinutes(s.endTime);
        if (startMin == null || endMin == null) continue;

        final sSeq = _normalize(s.seqno);
        final sCono = _normalizeCode(s.cono);
        final sName = _normalize(s.name);
        final matched = (wSeq.isNotEmpty && sSeq.isNotEmpty && wSeq == sSeq) ||
            (wId.isNotEmpty && sCono.isNotEmpty && wId == sCono) ||
            (wName.isNotEmpty &&
                sName.isNotEmpty &&
                (wName == sName ||
                    wName.contains(sName) ||
                    sName.contains(wName)));
        if (!matched) continue;

        final dedupeKey = '${w.key}_${s.weekday}_${startMin}_$endMin';
        if (!seen.add(dedupeKey)) continue;
        windows.add(<String, dynamic>{
          'classId': w.classId,
          'className': w.className,
          'teacherNo': w.teacherNo,
          'teacherName': w.teacherName,
          'seqno': w.seqno ?? '',
          'weekday': s.weekday,
          'startMin': startMin,
          'endMin': endMin,
        });
      }
    }
    return jsonEncode(windows);
  }

  /// 進入待命（非上課時段）：清空前景執行旗標，不主動呼叫 stopService 以免誤殺共用上課提醒
  Future<void> _enterStandby() async {
    state = state.copyWith(
      activeCourses: const <WatchedIrsCourse>[],
      isConnected: false,
      isServiceRunning: false,
    );
  }

  /// 完全停止（關閉功能、無課程或登出）
  ///
  /// Android 端透過 `syncConfig(enabled: false)` 交由原生 `IrsAlarmScheduler.rescheduleAndEvaluate`
  /// 判斷是否停止服務，絕不額外呼叫無條件 `stopService`，避免誤殺共用的上課提醒鬧鐘與前景服務。
  Future<void> _stopAll() async {
    _stopWindowTimer();
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _nativeChannel.invokeMapMethod<String, dynamic>(
          'syncConfig',
          <String, dynamic>{
            'enabled': false,
            'userId': '',
            'windowsJson': '[]',
          },
        );
      } catch (e) {
        logger.w('[IrsBgMonitor] 清除原生排程失敗', error: e);
      }
    }
    if (!kIsWeb && Platform.isIOS) {
      unawaited(NotificationService.instance.cancelIosClassReminders());
    }
    state = state.copyWith(
      activeCourses: const <WatchedIrsCourse>[],
      isConnected: false,
      isServiceRunning: false,
    );
  }


  /// 篩選出目前處於「上課前 5 分鐘至下課後 5 分鐘」的已勾選監聽課程
  static List<WatchedIrsCourse> filterActiveWatchedCourses({
    required List<WatchedIrsCourse> watchedCourses,
    required List<Course> scheduleCourses,
    DateTime? now,
  }) {
    if (watchedCourses.isEmpty || scheduleCourses.isEmpty) {
      return const <WatchedIrsCourse>[];
    }
    final current = now ?? DateTime.now();
    final todayWeekday = current.weekday;
    final nowMinutes = current.hour * 60 + current.minute;

    // 先找出今天正處於 [start - 5 min, end + 5 min] 區間的課表課程
    final inWindowSchedule = <Course>[];
    for (final c in scheduleCourses) {
      if (c.weekday != todayWeekday) continue;
      final startMin = _parseMinutes(c.startTime);
      final endMin = _parseMinutes(c.endTime);
      if (startMin == null || endMin == null) continue;
      if (nowMinutes >= startMin - classWindowBufferMinutes &&
          nowMinutes <= endMin + classWindowBufferMinutes) {
        inWindowSchedule.add(c);
      }
    }
    if (inWindowSchedule.isEmpty) return const <WatchedIrsCourse>[];

    final active = <WatchedIrsCourse>[];
    for (final w in watchedCourses) {
      final wSeq = _normalize(w.seqno);
      final wId = _normalizeCode(w.classId);
      final wName = _normalize(w.className);
      final matched = inWindowSchedule.any((s) {
        final sSeq = _normalize(s.seqno);
        if (wSeq.isNotEmpty && sSeq.isNotEmpty && wSeq == sSeq) return true;
        final sCono = _normalizeCode(s.cono);
        if (wId.isNotEmpty && sCono.isNotEmpty && wId == sCono) return true;
        final sName = _normalize(s.name);
        if (wName.isNotEmpty &&
            sName.isNotEmpty &&
            (wName == sName || wName.contains(sName) || sName.contains(wName))) {
          return true;
        }
        return false;
      });
      if (matched) {
        active.add(w);
      }
    }
    return active;
  }

  /// 檢查題目是否已逾時或過舊，避免誤報殘留舊題
  /// 1. 優先對齊官方 IRSActivity.java:933, 1938：檢查 question.endTime ("yyyy/MM/dd HH:mm:ss")
  /// 2. 次要檢查 sendTime / createTime + period 是否已過期
  static bool isStaleOrExpiredQuestion(
    Map<String, dynamic> rawJson,
    Map<String, dynamic> questionMap, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();

    // 1. 檢查官方 endTime 欄位（超過結束時間即視為已逾時舊題）
    final rawEndTime = questionMap['endTime'] ?? rawJson['endTime'];
    if (rawEndTime != null && rawEndTime.toString().trim().isNotEmpty) {
      final endAt = _parseIrsDateTime(rawEndTime.toString());
      if (endAt != null && endAt.isBefore(current)) {
        return true;
      }
    }

    // 2. 次要檢查 sendTime / createTime
    final rawTime = questionMap['sendTime'] ??
        rawJson['sendTime'] ??
        questionMap['createTime'] ??
        rawJson['createTime'] ??
        rawJson['serverTime'];
    if (rawTime == null) return false;

    final sentAt = _parseIrsDateTime(rawTime.toString());
    if (sentAt == null) return false;

    final diffSeconds = current.difference(sentAt).inSeconds;
    final period = int.tryParse(
      (questionMap['period'] ?? rawJson['period'])?.toString() ?? '',
    );
    if (period != null && period > 0 && diffSeconds > period + 60) {
      return true;
    }
    if (diffSeconds > 600) {
      return true;
    }
    return false;
  }

  static DateTime? _parseIrsDateTime(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    if (RegExp(r'^\d{14}$').hasMatch(s)) {
      return DateTime.tryParse(
        '${s.substring(0, 4)}-${s.substring(4, 6)}-${s.substring(6, 8)} '
        '${s.substring(8, 10)}:${s.substring(10, 12)}:${s.substring(12, 14)}',
      );
    }
    final normalized = s.replaceAll('/', '-');
    final direct = DateTime.tryParse(normalized);
    if (direct != null) return direct;
    try {
      return DateFormat('yyyy-MM-dd HH:mm:ss').parse(normalized);
    } catch (_) {
      return null;
    }
  }

  static int? _parseMinutes(String timeStr) {
    final parts = timeStr.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  static String _normalizeCode(String? value) {
    if (value == null) return '';
    return value.trim().toLowerCase().replaceAll(RegExp(r'[\[\]\s]'), '');
  }

  static String _normalize(String? value) {
    if (value == null) return '';
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .replaceAll(RegExp(r'[（(].*?[）)]'), '')
        .replaceAll(RegExp(r'\s+'), '');
  }

  /// 依 MQTT topic 匹配對應的監聽課程（獨立成純函式方便單元測試）
  static WatchedIrsCourse? matchCourseForTopic(
    String topic,
    List<WatchedIrsCourse> courses,
  ) {
    for (final c in courses) {
      if (topic == c.quickTopic || topic == c.normalTopic) {
        return c;
      }
    }
    return null;
  }

  /// 從 MQTT JSON 萃取通知顯示用的題目預覽文字（對齊官方 description / questionContent / title）
  static String extractQuestionPreview(
    Map<String, dynamic> questionMap,
    IrsMqttMsgType msgType,
  ) {
    final candidates = <dynamic>[
      questionMap['description'],
      questionMap['questionContent'],
      questionMap['title'],
      questionMap['quText'],
      questionMap['question'],
      questionMap['content'],
    ];
    for (final c in candidates) {
      final text = c?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    if (msgType == IrsMqttMsgType.examPaper) {
      return '老師已發佈隨堂測驗試卷，點擊立即前往作答';
    }
    return '老師已推送新的 IRS 題目，點擊立即前往作答';
  }

}

/// IRS 背景自動偵測 Provider
final irsBackgroundMonitorProvider =
    NotifierProvider<IrsBackgroundMonitorNotifier, IrsBackgroundMonitorState>(
  IrsBackgroundMonitorNotifier.new,
  name: 'irsBackgroundMonitorProvider',
);
