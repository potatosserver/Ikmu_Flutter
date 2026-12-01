import '../../../core/api/models/course_models.dart';
import '../models/irs_models.dart';

/// 推薦課程狀態
enum IrsRecommendStatus {
  inProgress, // 正在上課（開課前 5 分鐘～下課後 5 分鐘）
}

/// 單筆 IRS 課程推薦結果
class IrsCourseRecommendation {
  const IrsCourseRecommendation({
    required this.irsClass,
    required this.scheduleCourse,
    required this.status,
    required this.timeLabel,
    required this.sortScore,
  });

  final IrsStudentClass irsClass;
  final Course scheduleCourse;
  final IrsRecommendStatus status;
  final String timeLabel;
  final int sortScore;

  String get statusLabel => '正在上課';
}

/// 依據手機當前時間與課表，僅推薦「正在上課」（前 5 分鐘～後 5 分鐘）的課程，預設最多 1 門
List<IrsCourseRecommendation> recommendIrsCourses({
  required List<IrsStudentClass> irsClasses,
  required List<Course> scheduleCourses,
  DateTime? now,
  int maxResults = 1,
}) {
  if (irsClasses.isEmpty || scheduleCourses.isEmpty) {
    return const <IrsCourseRecommendation>[];
  }

  final current = now ?? DateTime.now();
  final todayWeekday = current.weekday; // 1=Mon .. 7=Sun
  final nowMinutes = current.hour * 60 + current.minute;

  final todayCourses =
      scheduleCourses.where((c) => c.weekday == todayWeekday).toList();
  if (todayCourses.isEmpty) {
    return const <IrsCourseRecommendation>[];
  }

  final bestByIrsId = <String, IrsCourseRecommendation>{};

  for (final course in todayCourses) {
    final startMin = _parseMinutes(course.startTime);
    final endMin = _parseMinutes(course.endTime);
    if (startMin == null || endMin == null) continue;

    // 僅推薦開課前 5 分鐘至結束後 5 分鐘內的課程
    if (nowMinutes < startMin - 5 || nowMinutes > endMin + 5) {
      continue;
    }

    final matchedIrs = _matchIrsClass(course, irsClasses);
    if (matchedIrs == null) continue;

    // 優先排序：已在正式上課時段內 (0) > 前後 5 分鐘緩衝 (依距離開課/下課分鐘數)
    final sortScore = (nowMinutes >= startMin && nowMinutes <= endMin)
        ? 0
        : (nowMinutes < startMin ? startMin - nowMinutes : nowMinutes - endMin);

    final timeLabel = '${course.startTime}-${course.endTime}';

    final candidate = IrsCourseRecommendation(
      irsClass: matchedIrs,
      scheduleCourse: course,
      status: IrsRecommendStatus.inProgress,
      timeLabel: timeLabel,
      sortScore: sortScore,
    );

    final existing = bestByIrsId[matchedIrs.id];
    if (existing == null || candidate.sortScore < existing.sortScore) {
      bestByIrsId[matchedIrs.id] = candidate;
    }
  }

  final sorted = bestByIrsId.values.toList()
    ..sort((a, b) => a.sortScore.compareTo(b.sortScore));
  return sorted.take(maxResults).toList();
}

int? _parseMinutes(String hhmm) {
  final parts = hhmm.trim().split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}

IrsStudentClass? _matchIrsClass(
  Course course,
  List<IrsStudentClass> irsClasses,
) {
  final courseSeq = course.seqno?.trim() ?? '';
  final courseCono = course.cono?.trim() ?? '';
  final courseName = _normalizeName(course.name);

  // 1. 優先以 seqno 精準比對（包含課程本身 seqno 或 teacherList 內 seqno）
  if (courseSeq.isNotEmpty) {
    for (final ic in irsClasses) {
      if ((ic.seqno?.trim() ?? '') == courseSeq) return ic;
      if (ic.teacherList.any((t) => (t.seqno?.trim() ?? '') == courseSeq)) {
        return ic;
      }
    }
  }

  // 2. 次之以 cono / classId 比對
  if (courseCono.isNotEmpty) {
    for (final ic in irsClasses) {
      if (ic.id.trim() == courseCono) return ic;
    }
  }

  // 3. 最後以課程名稱比對（完全相等優先，其次包含）
  if (courseName.isNotEmpty) {
    for (final ic in irsClasses) {
      final irsName = _normalizeName(ic.displayName);
      if (irsName == courseName) return ic;
    }
    if (courseName.length >= 2) {
      for (final ic in irsClasses) {
        final irsName = _normalizeName(ic.displayName);
        if (irsName.length >= 2 &&
            (irsName.contains(courseName) || courseName.contains(irsName))) {
          return ic;
        }
      }
    }
  }

  return null;
}

String _normalizeName(String raw) => raw
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'\[[^\]]*\]'), '')
    .replaceAll(RegExp(r'[（(].*?[）)]'), '')
    .replaceAll(RegExp(r'\s+'), '');
