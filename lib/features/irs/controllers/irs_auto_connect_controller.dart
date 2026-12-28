import '../../../core/services/notification_service.dart';
import '../models/irs_models.dart';
import '../services/irs_background_monitor_service.dart';

/// 背景監控同步的第一階段純資料計畫（尚未載入教師清單前）
class IrsBackgroundSyncPlan {
  const IrsBackgroundSyncPlan({
    required this.activeClassId,
    required this.targetTeacherNo,
    required this.watchedMatch,
    required this.classes,
    required this.addedFallbackClass,
  });

  final String activeClassId;
  final String? targetTeacherNo;
  final WatchedIrsCourse? watchedMatch;
  final List<IrsStudentClass> classes;
  final bool addedFallbackClass;
}

/// 背景監控同步完成後的目標連線狀態
class IrsBackgroundSyncResolution {
  const IrsBackgroundSyncResolution({
    required this.selectedClassId,
    required this.selectedTeacherNo,
    required this.seqno,
    required this.classes,
    required this.teachers,
    required this.shouldAutoConnect,
  });

  final String selectedClassId;
  final String? selectedTeacherNo;
  final String? seqno;
  final List<IrsStudentClass> classes;
  final List<IrsRealtimeTeacher> teachers;
  final bool shouldAutoConnect;
}

/// IRS 即時頁自動連線與背景監控同步狀態機（純 Dart，可獨立單測）
/// 涵蓋：
/// - activeClassId / activeTeacherNo 比對與前後空白 trim
/// - watchedCourses fallback 與已選課程/教師 fallback
/// - 補課程 / 補教師 fallback（當清單缺漏時確保可連線）
/// - _isAutoConnecting 防重入保護
class IrsAutoConnectController {
  bool _isAutoConnecting = false;
  bool _isSyncingBackground = false;

  bool get isAutoConnecting => _isAutoConnecting;
  bool get isSyncingBackground => _isSyncingBackground;

  /// 防重入執行自動連線流程：若正在連線中直接回傳 false，不會重複觸發
  Future<bool> runAutoConnectGuarded(
    Future<void> Function() action, {
    void Function({required bool isAutoConnecting})? onStateChanged,
  }) async {
    if (_isAutoConnecting) return false;
    _isAutoConnecting = true;
    onStateChanged?.call(isAutoConnecting: true);
    try {
      await action();
      return true;
    } finally {
      if (_isAutoConnecting) {
        _isAutoConnecting = false;
        onStateChanged?.call(isAutoConnecting: false);
      }
    }
  }

  /// App 從背景恢復時強制重置防重入鎖（避免先前連線卡死無法重試）
  void resetAutoConnecting() {
    _isAutoConnecting = false;
    _isSyncingBackground = false;
  }

  /// 課程清單去重（過濾空 id 並保留首次出現順序）
  static List<IrsStudentClass> dedupeClasses(List<IrsStudentClass> raw) {
    final seen = <String>{};
    final result = <IrsStudentClass>[];
    for (final c in raw) {
      if (c.id.isNotEmpty && seen.add(c.id)) {
        result.add(c);
      }
    }
    return result;
  }

  /// 教師清單去重（過濾空 teacherNo 並保留首次出現順序）
  static List<IrsRealtimeTeacher> dedupeTeachers(List<IrsRealtimeTeacher> raw) {
    final seen = <String>{};
    final result = <IrsRealtimeTeacher>[];
    for (final t in raw) {
      if (t.teacherNo.isNotEmpty && seen.add(t.teacherNo)) {
        result.add(t);
      }
    }
    return result;
  }

  /// 通知目標課程不在現有課程清單時，補上一筆 fallback 課程以確保下拉選單正確顯示課名
  static List<IrsStudentClass> ensureNotificationTargetClass({
    required List<IrsStudentClass> classes,
    required IrsNotificationTarget target,
  }) {
    final targetId = target.classId.trim();
    if (targetId.isEmpty) return classes;
    if (classes.any((c) => c.id.trim() == targetId)) {
      return classes;
    }
    final fallbackName = target.className.trim().isNotEmpty
        ? target.className.trim()
        : targetId;
    return <IrsStudentClass>[
      IrsStudentClass(
        id: targetId,
        name: fallbackName,
        seqno: target.seqno,
      ),
      ...classes,
    ];
  }

  /// 切換課程後依優先順序決定要自動選取的教師：
  /// 1. 指定 preferredTeacherNo（例如背景監控指定）
  /// 2. watchedCourses 中對應課程的教師
  /// 3. 該課程僅有一位教師
  static String? resolvePreferredTeacher({
    required String classId,
    required List<IrsRealtimeTeacher> teachers,
    required List<WatchedIrsCourse> watchedCourses,
    String? preferredTeacherNo,
  }) {
    final normalizedClassId = classId.trim();
    final normalizedPreferred = preferredTeacherNo?.trim();
    if (normalizedPreferred != null &&
        normalizedPreferred.isNotEmpty &&
        teachers.any((t) => t.id.trim() == normalizedPreferred)) {
      return teachers
          .firstWhere((t) => t.id.trim() == normalizedPreferred)
          .id;
    }
    if (normalizedClassId.isNotEmpty) {
      for (final w in watchedCourses) {
        if (w.classId.trim() != normalizedClassId) continue;
        final wTeacher = w.teacherNo.trim();
        if (wTeacher.isEmpty) continue;
        for (final t in teachers) {
          if (t.id.trim() == wTeacher) return t.id;
        }
      }
    }
    if (teachers.length == 1) {
      return teachers.first.id;
    }
    return null;
  }

  /// 解析背景監控狀態，決定目標課程、目標教師與是否需補齊課程項目
  static IrsBackgroundSyncPlan? planBackgroundMonitorSync({
    required Map<String, dynamic>? status,
    required List<WatchedIrsCourse> watchedCourses,
    required List<IrsStudentClass> existingClasses,
    String? currentSelectedClassId,
    String? currentSelectedTeacherNo,
  }) {
    final bgRunning = status?['isRunning'] == true;
    final bgConnected = status?['isConnected'] == true;
    final manualActive = status?['manualActive'] == true;
    final activeClassId = (status?['activeClassId'] as String?)?.trim();
    final activeTeacherNo = (status?['activeTeacherNo'] as String?)?.trim();

    if ((!bgConnected && !bgRunning && !manualActive) ||
        activeClassId == null ||
        activeClassId.isEmpty) {
      return null;
    }

    WatchedIrsCourse? watchedMatch;
    for (final w in watchedCourses) {
      if (w.classId.trim() == activeClassId) {
        watchedMatch = w;
        break;
      }
    }

    String? targetTeacherNo =
        (activeTeacherNo != null && activeTeacherNo.isNotEmpty)
            ? activeTeacherNo
            : null;
    if (targetTeacherNo == null && watchedMatch != null) {
      final wTeacher = watchedMatch.teacherNo.trim();
      if (wTeacher.isNotEmpty) {
        targetTeacherNo = wTeacher;
      }
    }
    final normalizedSelectedClassId = currentSelectedClassId?.trim();
    final normalizedSelectedTeacherNo = currentSelectedTeacherNo?.trim();
    if (targetTeacherNo == null &&
        normalizedSelectedClassId == activeClassId &&
        normalizedSelectedTeacherNo != null &&
        normalizedSelectedTeacherNo.isNotEmpty) {
      targetTeacherNo = normalizedSelectedTeacherNo;
    }

    final classes = List<IrsStudentClass>.from(existingClasses);
    var addedFallbackClass = false;
    if (classes.every((c) => c.id.trim() != activeClassId)) {
      final fallbackName = watchedMatch != null &&
              watchedMatch.className.trim().isNotEmpty
          ? watchedMatch.className.trim()
          : activeClassId;
      classes.insert(
        0,
        IrsStudentClass(id: activeClassId, name: fallbackName),
      );
      addedFallbackClass = true;
    }

    return IrsBackgroundSyncPlan(
      activeClassId: activeClassId,
      targetTeacherNo: targetTeacherNo,
      watchedMatch: watchedMatch,
      classes: classes,
      addedFallbackClass: addedFallbackClass,
    );
  }

  /// 完整執行背景監控同步解析（含防重入、載入教師、補教師 fallback、seqno 解析）
  Future<IrsBackgroundSyncResolution?> resolveBackgroundMonitorSync({
    required bool isConnected,
    required bool isSubscribed,
    required Future<Map<String, dynamic>?> Function() fetchMonitorStatus,
    required List<WatchedIrsCourse> watchedCourses,
    required List<IrsStudentClass> existingClasses,
    required Future<List<IrsRealtimeTeacher>> Function(String classId)
        loadTeachers,
    String? currentSelectedClassId,
    String? currentSelectedTeacherNo,
    String? currentSeqno,
    void Function(List<IrsStudentClass> classes)? onFallbackClassesReady,
  }) async {
    if (isConnected ||
        isSubscribed ||
        _isAutoConnecting ||
        _isSyncingBackground) {
      return null;
    }
    _isSyncingBackground = true;
    try {
      final status = await fetchMonitorStatus();
      final plan = planBackgroundMonitorSync(
        status: status,
        watchedCourses: watchedCourses,
        existingClasses: existingClasses,
        currentSelectedClassId: currentSelectedClassId,
        currentSelectedTeacherNo: currentSelectedTeacherNo,
      );
      if (plan == null) return null;

      if (plan.addedFallbackClass) {
        onFallbackClassesReady?.call(plan.classes);
      }

      var teachers = dedupeTeachers(await loadTeachers(plan.activeClassId));
      final targetTeacherNo = plan.targetTeacherNo;
      if (targetTeacherNo != null &&
          targetTeacherNo.isNotEmpty &&
          teachers.every((t) => t.id.trim() != targetTeacherNo)) {
        final fallbackTeacherName = plan.watchedMatch != null &&
                plan.watchedMatch!.teacherName.trim().isNotEmpty
            ? plan.watchedMatch!.teacherName.trim()
            : targetTeacherNo;
        teachers = <IrsRealtimeTeacher>[
          IrsRealtimeTeacher(id: targetTeacherNo, name: fallbackTeacherName),
          ...teachers,
        ];
      }

      final resolvedTeacherNo =
          (targetTeacherNo != null && targetTeacherNo.isNotEmpty)
              ? targetTeacherNo
              : (teachers.isNotEmpty ? teachers.first.id : null);

      String? resolvedSeqno = currentSeqno;
      if (resolvedTeacherNo != null) {
        for (final t in teachers) {
          if (t.id.trim() == resolvedTeacherNo &&
              (t.seqno ?? '').trim().isNotEmpty) {
            resolvedSeqno = t.seqno;
            break;
          }
        }
      }

      return IrsBackgroundSyncResolution(
        selectedClassId: plan.activeClassId,
        selectedTeacherNo: resolvedTeacherNo,
        seqno: resolvedSeqno,
        classes: plan.classes,
        teachers: teachers,
        shouldAutoConnect:
            resolvedTeacherNo != null && resolvedTeacherNo.isNotEmpty,
      );
    } finally {
      _isSyncingBackground = false;
    }
  }
}
