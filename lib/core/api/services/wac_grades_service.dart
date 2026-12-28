// 高醫 WAC 歷年成績查詢服務 (https://wac.kmu.edu.tw/stu/stuaca/stuq0007.php)
// 透過 WacGateQrService 共用背景 WAC Session Cookie 抓取並解析 Big5 HTML 成績表。

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/review_demo_account.dart';
import '../../config/app_environment.dart';
import 'wac_gate_qr_service.dart';

/// 單學期成績統計摘要（對應 stuq0007.php 第一張成績總表）
class WacSemesterSummary {
  const WacSemesterSummary({
    required this.semester,
    required this.requiredCredits,
    required this.electiveCredits,
    required this.generalCredits,
    required this.earnedCredits,
    required this.gradCredits,
    required this.attemptedCredits,
    required this.weightedTotal,
    required this.averageScore,
    required this.transferCredits,
    required this.summerCredits,
    required this.minorDoubleCredits,
    required this.advancedCredits,
    required this.classRank,
    required this.classSize,
  });

  final String semester;
  final String requiredCredits;
  final String electiveCredits;
  final String generalCredits;
  final String earnedCredits;
  final String gradCredits;
  final String attemptedCredits;
  final String weightedTotal;
  final String averageScore;
  final String transferCredits;
  final String summerCredits;
  final String minorDoubleCredits;
  final String advancedCredits;
  final String classRank;
  final String classSize;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'semester': semester,
        'requiredCredits': requiredCredits,
        'electiveCredits': electiveCredits,
        'generalCredits': generalCredits,
        'earnedCredits': earnedCredits,
        'gradCredits': gradCredits,
        'attemptedCredits': attemptedCredits,
        'weightedTotal': weightedTotal,
        'averageScore': averageScore,
        'transferCredits': transferCredits,
        'summerCredits': summerCredits,
        'minorDoubleCredits': minorDoubleCredits,
        'advancedCredits': advancedCredits,
        'classRank': classRank,
        'classSize': classSize,
      };

  factory WacSemesterSummary.fromJson(Map<String, dynamic> json) {
    return WacSemesterSummary(
      semester: json['semester']?.toString() ?? '',
      requiredCredits: json['requiredCredits']?.toString() ?? '',
      electiveCredits: json['electiveCredits']?.toString() ?? '',
      generalCredits: json['generalCredits']?.toString() ?? '',
      earnedCredits: json['earnedCredits']?.toString() ?? '',
      gradCredits: json['gradCredits']?.toString() ?? '',
      attemptedCredits: json['attemptedCredits']?.toString() ?? '',
      weightedTotal: json['weightedTotal']?.toString() ?? '',
      averageScore: json['averageScore']?.toString() ?? '',
      transferCredits: json['transferCredits']?.toString() ?? '',
      summerCredits: json['summerCredits']?.toString() ?? '',
      minorDoubleCredits: json['minorDoubleCredits']?.toString() ?? '',
      advancedCredits: json['advancedCredits']?.toString() ?? '',
      classRank: json['classRank']?.toString() ?? '',
      classSize: json['classSize']?.toString() ?? '',
    );
  }
}

/// 單科成績明細（對應 stuq0007.php 第二張選課成績明細表）
class WacCourseGrade {
  const WacCourseGrade({
    required this.semester,
    required this.courseCode,
    required this.courseName,
    required this.bookVolume,
    required this.category,
    required this.generalCategory,
    required this.credits,
    required this.scoreText,
    required this.numericScore,
    required this.status,
    required this.countsForGraduation,
    required this.officeConfirm,
    required this.courseType,
  });

  final String semester;
  final String courseCode;
  final String courseName;
  final String bookVolume;
  final String category;
  final String generalCategory;
  final String credits;
  final String scoreText;
  final double? numericScore;
  final String status;
  final String countsForGraduation;
  final String officeConfirm;
  final String courseType;

  bool get isPending =>
      numericScore == null &&
      (scoreText == '-' ||
          scoreText == '--' ||
          scoreText.isEmpty ||
          status.contains('未送達') ||
          status.contains('未完成'));

  bool get isPassed => numericScore != null && numericScore! >= 60.0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'semester': semester,
        'courseCode': courseCode,
        'courseName': courseName,
        'bookVolume': bookVolume,
        'category': category,
        'generalCategory': generalCategory,
        'credits': credits,
        'scoreText': scoreText,
        'numericScore': numericScore,
        'status': status,
        'countsForGraduation': countsForGraduation,
        'officeConfirm': officeConfirm,
        'courseType': courseType,
      };

  factory WacCourseGrade.fromJson(Map<String, dynamic> json) {
    final rawNum = json['numericScore'];
    return WacCourseGrade(
      semester: json['semester']?.toString() ?? '',
      courseCode: json['courseCode']?.toString() ?? '',
      courseName: json['courseName']?.toString() ?? '',
      bookVolume: json['bookVolume']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      generalCategory: json['generalCategory']?.toString() ?? '',
      credits: json['credits']?.toString() ?? '',
      scoreText: json['scoreText']?.toString() ?? '',
      numericScore: rawNum is num
          ? rawNum.toDouble()
          : double.tryParse(rawNum?.toString() ?? ''),
      status: json['status']?.toString() ?? '',
      countsForGraduation: json['countsForGraduation']?.toString() ?? '',
      officeConfirm: json['officeConfirm']?.toString() ?? '',
      courseType: json['courseType']?.toString() ?? '',
    );
  }
}

/// 歷年成績完整報告
class WacGradesReport {
  const WacGradesReport({
    required this.semesters,
    required this.courses,
    required this.fetchedAt,
  });

  final List<WacSemesterSummary> semesters;
  final List<WacCourseGrade> courses;
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'semesters': semesters.map((e) => e.toJson()).toList(),
        'courses': courses.map((e) => e.toJson()).toList(),
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory WacGradesReport.fromJson(Map<String, dynamic> json) {
    final semList = (json['semesters'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => WacSemesterSummary.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final courseList = (json['courses'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => WacCourseGrade.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final fetchedRaw = json['fetchedAt']?.toString() ?? '';
    return WacGradesReport(
      semesters: semList,
      courses: courseList,
      fetchedAt: DateTime.tryParse(fetchedRaw) ?? DateTime.now(),
    );
  }
}

class WacGradesService {
  WacGradesService._();

  static final WacGradesService instance = WacGradesService._();

  static const String _gradesUrl =
      'https://wac.kmu.edu.tw/stu/stuaca/stuq0007.php';
  static const String _refererUrl =
      'https://wac.kmu.edu.tw/indexstuv2.php?PARAS=&lang=zh';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      followRedirects: true,
      validateStatus: (s) => s != null && s < 400,
      headers: const <String, String>{
        'User-Agent': WacGateQrService.wacUserAgent,
      },
    ),
  );

  /// 取得歷年成績（支援本機快取與強制重整）
  Future<WacGradesReport> fetchGrades({
    required String userId,
    required String password,
    bool forceRefresh = false,
  }) async {
    final trimmedId = userId.trim();
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(trimmedId)) {
      return ReviewDemoAccount.demoGradesReport();
    }

    final cacheKey = 'wac_grades_cache_v1_$trimmedId';

    if (!forceRefresh && trimmedId.isNotEmpty) {
      final cached = await _readCache(cacheKey);
      if (cached != null &&
          (cached.semesters.isNotEmpty || cached.courses.isNotEmpty)) {
        return cached;
      }
    }

    try {
      var cookieHeader =
          await WacGateQrService.instance.ensureSessionCookieHeader(
        userId: trimmedId,
        password: password,
      );
      var html = await _requestGradesHtml(cookieHeader);
      var report = parseGradesHtml(html);

      if (_looksLikeLoginPage(html) ||
          (report.semesters.isEmpty && report.courses.isEmpty)) {
        WacGateQrService.instance.clearSession();
        cookieHeader =
            await WacGateQrService.instance.ensureSessionCookieHeader(
          userId: trimmedId,
          password: password,
          forceRelogin: true,
        );
        html = await _requestGradesHtml(cookieHeader);
        report = parseGradesHtml(html);
      }

      if (trimmedId.isNotEmpty &&
          (report.semesters.isNotEmpty || report.courses.isNotEmpty)) {
        await _writeCache(cacheKey, report);
      }
      return report;
    } catch (e) {
      if (trimmedId.isNotEmpty) {
        final fallback = await _readCache(cacheKey);
        if (fallback != null &&
            (fallback.semesters.isNotEmpty || fallback.courses.isNotEmpty)) {
          return fallback;
        }
      }
      rethrow;
    }
  }

  Future<String> _requestGradesHtml(Map<String, String> cookieHeader) async {
    final resp = await _dio.get<List<int>>(
      _gradesUrl,
      options: Options(
        responseType: ResponseType.bytes,
        headers: <String, String>{
          ...cookieHeader,
          'Referer': _refererUrl,
        },
      ),
    );
    final bytes = resp.data ?? const <int>[];
    if (bytes.isEmpty) {
      throw Exception('WAC 成績頁面回傳空白內容');
    }
    return WacGateQrService.instance.decodeWacHtml(bytes);
  }

  bool _looksLikeLoginPage(String html) {
    final lower = html.toLowerCase();
    return lower.contains('id="login-form"') ||
        lower.contains("id='login-form'") ||
        lower.contains('loginchk.php');
  }

  Future<WacGradesReport?> _readCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return WacGradesReport.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(String key, WacGradesReport report) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(report.toJson()));
    } catch (_) {}
  }

  /// 解析 stuq0007.php 的 HTML 表格
  static WacGradesReport parseGradesHtml(String html) {
    final tableRegex = RegExp(
      r'<table[^>]*>([\s\S]*?)</table>',
      caseSensitive: false,
    );
    final rowRegex = RegExp(
      r'<tr[^>]*>([\s\S]*?)</tr>',
      caseSensitive: false,
    );
    final cellRegex = RegExp(
      r'<t[hd][^>]*>([\s\S]*?)</t[hd]>',
      caseSensitive: false,
    );

    final semesters = <WacSemesterSummary>[];
    final courses = <WacCourseGrade>[];

    for (final tableMatch in tableRegex.allMatches(html)) {
      final tableBody = tableMatch.group(1) ?? '';
      final rows = <List<String>>[];
      for (final rowMatch in rowRegex.allMatches(tableBody)) {
        final rowHtml = rowMatch.group(1) ?? '';
        final cells = cellRegex
            .allMatches(rowHtml)
            .map((m) => _cleanCellText(m.group(1) ?? ''))
            .toList();
        if (cells.isNotEmpty) {
          rows.add(cells);
        }
      }
      if (rows.length < 2) continue;

      final header = rows.first;
      final isSummaryTable =
          header.any((h) => h.contains('學年') && h.contains('期')) &&
          header.any((h) => h.contains('總修學分') || h.contains('成績平均'));
      final isCourseTable =
          header.any((h) => h.contains('學年') && h.contains('期')) &&
          header.any((h) => h.contains('開課序號')) &&
          header.any((h) => h.contains('科目名稱'));

      if (isSummaryTable) {
        for (final row in rows.skip(1)) {
          if (row.length < 15) continue;
          final sem = row[0];
          if (sem.isEmpty) continue;
          semesters.add(
            WacSemesterSummary(
              semester: sem,
              requiredCredits: row[1],
              electiveCredits: row[2],
              generalCredits: row[3],
              earnedCredits: row[4],
              gradCredits: row[5],
              attemptedCredits: row[6],
              weightedTotal: row[7],
              averageScore: row[8],
              transferCredits: row[9],
              summerCredits: row[10],
              minorDoubleCredits: row[11],
              advancedCredits: row[12],
              classRank: row[13],
              classSize: row[14],
            ),
          );
        }
      } else if (isCourseTable) {
        for (final row in rows.skip(1)) {
          if (row.length < 12) continue;
          final sem = row[0];
          final name = row[2];
          if (sem.isEmpty && name.isEmpty) continue;
          final scoreText = row[7];
          courses.add(
            WacCourseGrade(
              semester: sem,
              courseCode: row[1],
              courseName: name,
              bookVolume: row[3],
              category: row[4],
              generalCategory: row[5],
              credits: row[6],
              scoreText: scoreText,
              numericScore: double.tryParse(scoreText),
              status: row[8],
              countsForGraduation: row[9],
              officeConfirm: row[10],
              courseType: row[11],
            ),
          );
        }
      }
    }

    semesters.sort((a, b) => _compareSemesterDesc(a.semester, b.semester));

    return WacGradesReport(
      semesters: semesters,
      courses: courses,
      fetchedAt: DateTime.now(),
    );
  }

  static int _compareSemesterDesc(String a, String b) {
    final pa = a.split('-');
    final pb = b.split('-');
    final ya = int.tryParse(pa.first) ?? 0;
    final yb = int.tryParse(pb.first) ?? 0;
    if (ya != yb) return yb.compareTo(ya);
    final sa = pa.length > 1 ? (int.tryParse(pa[1]) ?? 0) : 0;
    final sb = pb.length > 1 ? (int.tryParse(pb[1]) ?? 0) : 0;
    return sb.compareTo(sa);
  }

  static String _cleanCellText(String raw) {
    return raw
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
