import 'dart:ui' show Locale;

import '../../../core/api/models/course_models.dart';

/// 組裝同步至 Android 桌面課表小工具（5 天 / 3 天 / 當天）的純資料 payload：
/// - 過濾無實際上課時段的課程（避免套用預設週一 08:00-08:50）
/// - 以課程名稱鍵值分配一致的馬卡龍配色索引與淺／深色 ARGB 色碼
/// - 分離中英文課名與教師姓名供小工具即時切換語系
List<Map<String, dynamic>> buildScheduleWidgetPayload(List<Course> courses) {
  final colorMap = allocateCourseMacaronColors(courses);
  final scheduledCourses = courses.where((c) => c.hasScheduledTime);
  return scheduledCourses.map((c) {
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
}
