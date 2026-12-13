import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 動態下載、檢查更新並快取 KMU Exam Suite 腳本的服務（不內嵌於 APK 體積內）
class ExamSuiteScriptService {
  ExamSuiteScriptService._();

  static final ExamSuiteScriptService instance = ExamSuiteScriptService._();

  static const String prefEnabledKey = 'elearning_exam_suite_enabled';
  static const String prefVersionKey = 'elearning_exam_suite_version';
  static const String _fileName = 'kmu-moocs-exam-suite.user.js';

  static const String versionUrl =
      'https://raw.githubusercontent.com/potatosserver/kmu-exam-suite/main/version.json';
  static const String scriptUrl =
      'https://raw.githubusercontent.com/potatosserver/kmu-exam-suite/main/kmu-moocs-exam-suite.user.js';

  String? _memoryCache;
  Future<bool>? _inFlightSync;

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      headers: const <String, String>{
        'Cache-Control': 'no-cache',
      },
    ),
  );

  Future<File> _getLocalFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// 僅在「啟用 Exam Suite」開關開啟時，於背景檢查版本並下載更新
  Future<bool> syncIfEnabled({bool force = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(prefEnabledKey) ?? false;
      if (!enabled) return false;
      return await syncNow(force: force);
    } catch (_) {
      return false;
    }
  }

  /// 檢查遠端 version.json 並在需要時下載最新腳本至本機快取
  Future<bool> syncNow({bool force = false}) {
    final existing = _inFlightSync;
    if (existing != null && !force) return existing;

    final future = _performSync(force: force).whenComplete(() {
      _inFlightSync = null;
    });
    _inFlightSync = future;
    return future;
  }

  Future<bool> _performSync({required bool force}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final file = await _getLocalFile();
      final hasLocal = await file.exists() && (await file.length()) > 0;
      final cachedVersion = prefs.getString(prefVersionKey);

      String? remoteVersion;
      try {
        final verResp = await _dio.get<dynamic>(versionUrl);
        final data = verResp.data is String
            ? jsonDecode(verResp.data as String)
            : verResp.data;
        if (data is Map && data['version'] != null) {
          remoteVersion = data['version'].toString().trim();
        }
      } catch (_) {
        // 版本檢查失敗時，若本機已有快取就沿用，沒有才嘗試直接下載腳本
      }

      final needsDownload = force ||
          !hasLocal ||
          (remoteVersion != null &&
              remoteVersion.isNotEmpty &&
              remoteVersion != cachedVersion);

      if (!needsDownload) return true;

      final scriptResp = await _dio.get<String>(
        scriptUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final raw = scriptResp.data;
      if (raw == null || raw.trim().isEmpty) return false;

      await file.parent.create(recursive: true);
      await file.writeAsString(raw, flush: true);
      _memoryCache = raw;

      if (remoteVersion != null && remoteVersion.isNotEmpty) {
        await prefs.setString(prefVersionKey, remoteVersion);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 取得可安全重複呼叫的注入腳本（含防重複執行保護）
  Future<String?> getInjectScript() async {
    var raw = _memoryCache;
    if (raw == null || raw.isEmpty) {
      try {
        final file = await _getLocalFile();
        if (await file.exists()) {
          raw = await file.readAsString();
          if (raw.isNotEmpty) {
            _memoryCache = raw;
          }
        }
      } catch (_) {}
    }

    if (raw == null || raw.isEmpty) {
      final ok = await syncNow();
      if (ok) {
        raw = _memoryCache;
      }
    }

    if (raw == null || raw.isEmpty) return null;

    return '''
(function() {
  if (window.__kmuExamSuiteLoaded) return;
  window.__kmuExamSuiteLoaded = true;
$raw
})();
''';
  }

  /// 清除本機快取腳本與版本紀錄
  Future<void> clearCache() async {
    _memoryCache = null;
    try {
      final file = await _getLocalFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(prefVersionKey);
    } catch (_) {}
  }
}
