import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_environment.dart';
import '../utils/logger.dart';

/// 動態下載、檢查更新並快取 KMU Exam Suite 腳本的服務（不內嵌於 APK 體積內）
///
/// 安全限制：
/// - 嚴格鎖定 HTTPS `raw.githubusercontent.com/potatosserver/kmu-exam-suite/main/` 來源。
/// - 若遠端 `version.json` 提供 `sha256` / `script_sha256` / `hash`（64 位十六進位字串），
///   則強制驗證 SHA-256 完整性，不符時拒絕寫入與注入。
class ExamSuiteScriptService {
  ExamSuiteScriptService._();

  static final ExamSuiteScriptService instance = ExamSuiteScriptService._();

  static const String prefEnabledKey = 'elearning_exam_suite_enabled';
  static const String prefVersionKey = 'elearning_exam_suite_version';
  static const String _fileName = 'kmu-moocs-exam-suite.user.js';

  static const String _allowedHost = 'raw.githubusercontent.com';
  static const String _allowedPathPrefix =
      '/potatosserver/kmu-exam-suite/main/';

  static const String versionUrl =
      'https://raw.githubusercontent.com/potatosserver/kmu-exam-suite/main/version.json';
  static const String scriptUrl =
      'https://raw.githubusercontent.com/potatosserver/kmu-exam-suite/main/kmu-moocs-exam-suite.user.js';

  static final RegExp _sha256HexPattern = RegExp(r'^[0-9a-fA-F]{64}$');

  String? _memoryCache;
  Future<bool>? _inFlightSync;

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      followRedirects: false,
      headers: const <String, String>{
        'Cache-Control': 'no-cache',
      },
    ),
  );

  static bool _isTrustedRawUri(Uri? uri) {
    if (uri == null) return false;
    return uri.scheme.toLowerCase() == 'https' &&
        uri.host.toLowerCase() == _allowedHost &&
        uri.path.startsWith(_allowedPathPrefix);
  }

  static String? _extractExpectedSha256(Map<dynamic, dynamic> data) {
    for (final key in const <String>['sha256', 'script_sha256', 'hash']) {
      final raw = data[key]?.toString().trim();
      if (raw != null && _sha256HexPattern.hasMatch(raw)) {
        return raw.toLowerCase();
      }
    }
    return null;
  }

  Future<File> _getLocalFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// 僅在「啟用 Exam Suite」開關開啟時，於背景檢查版本並下載更新
  Future<bool> syncIfEnabled({bool force = false}) async {
    if (kIsWeb || AppEnvironment.isWebSimulator) return false;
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
    if (kIsWeb || AppEnvironment.isWebSimulator) return Future<bool>.value(false);
    final existing = _inFlightSync;
    if (existing != null && !force) return existing;

    final future = _performSync(force: force).whenComplete(() {
      _inFlightSync = null;
    });
    _inFlightSync = future;
    return future;
  }

  Future<bool> _performSync({required bool force}) async {
    final verUri = Uri.tryParse(versionUrl);
    final jsUri = Uri.tryParse(scriptUrl);
    if (!_isTrustedRawUri(verUri) || !_isTrustedRawUri(jsUri)) {
      logger.w('[ExamSuite] 來源網址未通過 HTTPS raw 白名單驗證，已拒絕下載');
      return false;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final file = await _getLocalFile();
      final hasLocal = await file.exists() && (await file.length()) > 0;
      final cachedVersion = prefs.getString(prefVersionKey);

      String? remoteVersion;
      String? expectedSha256;
      try {
        final verResp = await _dio.get<dynamic>(versionUrl);
        if (!_isTrustedRawUri(verResp.realUri)) {
          logger.w('[ExamSuite] version.json 實際回應來源不符白名單，已中止');
          return false;
        }
        final data = verResp.data is String
            ? jsonDecode(verResp.data as String)
            : verResp.data;
        if (data is Map) {
          if (data['version'] != null) {
            remoteVersion = data['version'].toString().trim();
          }
          expectedSha256 = _extractExpectedSha256(data);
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
      if (!_isTrustedRawUri(scriptResp.realUri)) {
        logger.w('[ExamSuite] 腳本實際回應來源不符白名單，已拒絕寫入');
        return false;
      }

      final raw = scriptResp.data;
      if (raw == null || raw.trim().isEmpty) return false;

      if (expectedSha256 != null) {
        final actualSha256 =
            sha256.convert(utf8.encode(raw)).toString().toLowerCase();
        if (actualSha256 != expectedSha256) {
          logger.w('[ExamSuite] 下載腳本 SHA-256 驗證失敗，已拒絕套用');
          return false;
        }
      }

      await file.parent.create(recursive: true);
      await file.writeAsString(raw, flush: true);
      _memoryCache = raw;

      if (remoteVersion != null && remoteVersion.isNotEmpty) {
        await prefs.setString(prefVersionKey, remoteVersion);
      }
      return true;
    } catch (e) {
      logger.w('[ExamSuite] 同步腳本失敗', error: e);
      return false;
    }
  }

  /// 包裝可安全重複呼叫的注入腳本：
  /// - 若 DOM 尚未就緒（`document.readyState === 'loading'` 或 `document.body` 不存在）則提前返回且不立旗標，
  ///   確保後續 `onPageFinished` 可正常補注。
  /// - 僅在腳本執行無例外後才將 `window.__kmuExamSuiteLoaded` 設為 `true`。
  @visibleForTesting
  static String wrapInjectScript(String raw) {
    return '''
(function() {
  if (window.__kmuExamSuiteLoaded) return;
  if (document.readyState === 'loading' || !document.body) return;
  try {
$raw
    window.__kmuExamSuiteLoaded = true;
  } catch (e) {
    window.__kmuExamSuiteLoaded = false;
  }
})();
''';
  }

  /// 取得可安全重複呼叫的注入腳本（含防重複執行與 DOM 就緒保護）
  Future<String?> getInjectScript() async {
    if (kIsWeb || AppEnvironment.isWebSimulator) return null;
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

    return wrapInjectScript(raw);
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
