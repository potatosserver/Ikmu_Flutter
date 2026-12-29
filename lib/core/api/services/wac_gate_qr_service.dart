// 高醫 WAC 門禁動態 QR 碼服務
// 透過背景 WAC Session 登入取得 Cookie，呼叫 https://wac.kmu.edu.tw/qur/api/a1/api0035.php
// 回傳格式：{ "qr_data": "<base64>", "expires_at": <unix_seconds> }

import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:webview_flutter/webview_flutter.dart';

import '../../auth/review_demo_account.dart';
import '../../config/app_environment.dart';

class GateQrResult {
  const GateQrResult({
    required this.qrData,
    required this.expiresAt,
  });

  final String qrData;
  final DateTime expiresAt;

  int get remainingSeconds {
    final diff = expiresAt.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }
}

class WacGateQrService {
  WacGateQrService._();
  static final WacGateQrService instance = WacGateQrService._();

  static const String wacUserAgent =
      'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';

  static const String _loginUrl =
      'https://wac.kmu.edu.tw/loginnew.php?PNO=tea/team0023.php&usertype=stu&lang=zh';
  static const String _loginPostUrl = 'https://wac.kmu.edu.tw/loginchk.php';
  static const String _apiUrl = 'https://wac.kmu.edu.tw/qur/api/a1/api0035.php';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: <String, dynamic>{
        'User-Agent': wacUserAgent,
      },
      followRedirects: false,
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  final Map<String, String> _cookies = <String, String>{};
  String? _loggedInUserId;
  Future<void>? _loginInFlight;
  String? _loginInFlightUserId;

  /// 登出或切換帳號時清除快取的 WAC Session Cookie
  void clearSession() {
    _cookies.clear();
    _loggedInUserId = null;
  }

  /// 目前記憶體中是否已有預熱完成的 WAC Session Cookie
  bool get hasActiveSession => _cookies.isNotEmpty;

  /// 確保單一進行中的 WAC 登入（避免門禁 QR、成績查詢同時觸發重複登入）
  Future<void> _ensureLoggedIn({
    required String userId,
    required String password,
    bool forceRelogin = false,
  }) async {
    final uid = userId.trim();
    if (uid.isEmpty || password.isEmpty) return;

    if (!forceRelogin && _loginInFlight != null && _loginInFlightUserId == uid) {
      await _loginInFlight;
      return;
    }

    if (_loggedInUserId != uid || forceRelogin) {
      clearSession();
    }
    if (_cookies.isNotEmpty) return;

    final future = _loginWac(userId: uid, password: password);
    _loginInFlight = future;
    _loginInFlightUserId = uid;
    try {
      await future;
    } finally {
      if (identical(_loginInFlight, future)) {
        _loginInFlight = null;
        _loginInFlightUserId = null;
      }
    }
  }

  /// 背景預熱 WAC Session（App 登入成功後呼叫，讓門禁 QR、成績查詢與內建瀏覽器秒開）
  void prewarmSession({
    required String userId,
    required String password,
  }) {
    final uid = userId.trim();
    if (uid.isEmpty ||
        password.isEmpty ||
        AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(uid)) {
      return;
    }
    if (_loggedInUserId == uid && _cookies.isNotEmpty) return;
    unawaited(
      _ensureLoggedIn(userId: uid, password: password).catchError((_) {}),
    );
  }

  /// 確保已取得有效的 WAC Session Cookie Header（供課表目錄、成績查詢等需要 WAC 登入的查詢使用）
  Future<Map<String, String>> ensureSessionCookieHeader({
    required String userId,
    required String password,
    bool forceRelogin = false,
  }) async {
    final uid = userId.trim();
    if (uid.isEmpty ||
        password.isEmpty ||
        AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(uid)) {
      return const <String, String>{};
    }
    await _ensureLoggedIn(
      userId: uid,
      password: password,
      forceRelogin: forceRelogin,
    );
    return Map<String, String>.from(_cookieHeader);
  }

  /// 取得最新門禁動態 QR 碼（自動管理 WAC Session，若 Cookie 過期會自動重新登入一次）
  Future<GateQrResult> fetchGateQr({
    required String userId,
    required String password,
  }) async {
    if (AppEnvironment.isWebSimulator || ReviewDemoAccount.isDemoUser(userId)) {
      final rand = Random();
      final bytes = List<int>.generate(128, (_) => rand.nextInt(256));
      return GateQrResult(
        qrData: base64Encode(bytes),
        expiresAt: DateTime.now().add(const Duration(seconds: 30)),
      );
    }

    if (userId.trim().isEmpty || password.isEmpty) {
      throw Exception('缺少登入憑證，請重新登入後再試');
    }

    if (_loggedInUserId != userId.trim()) {
      clearSession();
    }

    // 若已有快取 Cookie，先直接嘗試呼叫 api0035.php（省去重複登入）
    if (_cookies.isNotEmpty) {
      final direct = await _tryFetchApi();
      if (direct != null) return direct;
    }

    // 執行背景 WAC 登入並取得最新 Session Cookie
    await _loginWac(userId: userId.trim(), password: password);

    final result = await _tryFetchApi();
    if (result != null) return result;

    throw Exception('無法取得門禁 QR 碼，請確認網路連線或稍後再試');
  }

  Future<GateQrResult?> _tryFetchApi() async {
    final response = await _dio.get<List<int>>(
      _apiUrl,
      options: Options(
        responseType: ResponseType.bytes,
        headers: <String, String>{
          ..._cookieHeader,
          'Referer': 'https://wac.kmu.edu.tw/tea/team0023.php',
          'X-Requested-With': 'XMLHttpRequest',
        },
      ),
    );
    _storeCookies(response.headers.map['set-cookie']);

    final raw = utf8.decode(response.data ?? const <int>[], allowMalformed: true).trim();

    if (response.statusCode != 200 || raw.isEmpty) {
      return null;
    }

    if (!raw.startsWith('{')) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final qrData = decoded['qr_data']?.toString().trim() ?? '';
      final expiresRaw = decoded['expires_at'];
      if (qrData.isEmpty) return null;

      int? expiresEpoch;
      if (expiresRaw is num) {
        expiresEpoch = expiresRaw.toInt();
      } else if (expiresRaw is String) {
        expiresEpoch = int.tryParse(expiresRaw.trim());
      }

      final expiresAt = expiresEpoch != null
          ? DateTime.fromMillisecondsSinceEpoch(expiresEpoch * 1000)
          : DateTime.now().add(const Duration(seconds: 30));

      return GateQrResult(qrData: qrData, expiresAt: expiresAt);
    } catch (_) {
      return null;
    }
  }

  Future<void> _loginWac({
    required String userId,
    required String password,
  }) async {
    clearSession();

    // 1. 先 GET 登入頁取得初始 PHPSESSID 與表單 hidden 欄位（loginnew.php 為 Big5 編碼，以 bytes+latin1 安全解碼避免 UTF-8 例外）
    final getResp = await _dio.get<List<int>>(
      _loginUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    _storeCookies(getResp.headers.map['set-cookie']);

    final html = latin1.decode(getResp.data ?? const <int>[]);
    final formData = <String, String>{
      'PNO': 'tea/team0023.php',
      'usertype': 'stu',
      'lang': 'zh',
    };

    // 擷取表單中的 hidden input（含 csrf_token）
    final hiddenRegex = RegExp(
      '<input[^>]*type=["\']hidden["\'][^>]*>',
      caseSensitive: false,
    );
    final nameRegex = RegExp('name=["\']([^"\']+)["\']', caseSensitive: false);
    final valRegex = RegExp('value=["\']([^"\']*)["\']', caseSensitive: false);
    for (final m in hiddenRegex.allMatches(html)) {
      final tag = m.group(0) ?? '';
      final name = nameRegex.firstMatch(tag)?.group(1);
      final value = valRegex.firstMatch(tag)?.group(1) ?? '';
      if (name != null && name.isNotEmpty) {
        formData[name] = value;
      }
    }

    formData['userid'] = userId;
    formData['pwd'] = password;

    // 2. POST 登入表單至 /loginchk.php 並手動追蹤 302 轉址以收集所有 Set-Cookie
    var postResp = await _dio.post<List<int>>(
      _loginPostUrl,
      data: formData,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        responseType: ResponseType.bytes,
        headers: <String, String>{
          ..._cookieHeader,
          'Referer': _loginUrl,
          'Origin': 'https://wac.kmu.edu.tw',
        },
      ),
    );
    _storeCookies(postResp.headers.map['set-cookie']);

    var hops = 0;
    while ((postResp.statusCode == 301 ||
            postResp.statusCode == 302 ||
            postResp.statusCode == 303 ||
            postResp.statusCode == 307) &&
        hops < 5) {
      final loc = postResp.headers.value('location');
      if (loc == null || loc.isEmpty) break;
      final nextUri = Uri.parse(_loginPostUrl).resolve(loc);
      postResp = await _dio.get<List<int>>(
        nextUri.toString(),
        options: Options(
          responseType: ResponseType.bytes,
          headers: _cookieHeader,
        ),
      );
      _storeCookies(postResp.headers.map['set-cookie']);
      hops++;
    }

    _loggedInUserId = userId;
    unawaited(_syncCookiesToWebView());
  }

  /// 將已登入的 WAC Session Cookie 同步寫入內建瀏覽器（WebViewCookieManager），
  /// 讓門禁 QR 碼與內建瀏覽器共用同一個 WAC Session，避免互踢或重複登入。
  Future<void> _syncCookiesToWebView() async {
    if (kIsWeb || _cookies.isEmpty) return;
    try {
      final cookieManager = WebViewCookieManager();
      for (final entry in _cookies.entries) {
        await cookieManager.setCookie(
          WebViewCookie(
            name: entry.key,
            value: entry.value,
            domain: 'wac.kmu.edu.tw',
            path: '/',
          ),
        );
      }
    } catch (_) {}
  }

  Map<String, String> get _cookieHeader {
    if (_cookies.isEmpty) return const <String, String>{};
    final joined =
        _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');
    return <String, String>{'Cookie': joined};
  }

  void _storeCookies(List<String>? setCookies) {
    if (setCookies == null) return;
    for (final raw in setCookies) {
      final firstPart = raw.split(';').first.trim();
      final eq = firstPart.indexOf('=');
      if (eq > 0) {
        final key = firstPart.substring(0, eq).trim();
        final val = firstPart.substring(eq + 1).trim();
        if (key.isNotEmpty) {
          _cookies[key] = val;
        }
      }
    }
  }

  /// 將 WAC Big5/UTF-8 回應位元組解碼為字串
  Future<String> decodeWacHtml(List<int> bytes) => _decodeWacHtml(bytes);

  Future<String> _decodeWacHtml(List<int> bytes) async {
    try {
      return utf8.decode(bytes);
    } catch (_) {
      try {
        final decoded = await const MethodChannel(
          'com.potatossever.ikmuplus/irs_monitor',
        ).invokeMethod<String>('decodeCharset', <String, dynamic>{
          'bytes': Uint8List.fromList(bytes),
          'charset': 'MS950',
        });
        if (decoded != null && decoded.isNotEmpty) return decoded;
      } catch (_) {}
      return String.fromCharCodes(bytes);
    }
  }

  /// 從 WAC 學生基本資料頁 (stu/stuaca/stum0002.php) 抓取系所與年級，並快取於本機
  Future<String?> fetchStudentDeptGrade({
    required String userId,
    required String password,
  }) async {
    final trimmedId = userId.trim();
    if (trimmedId.isEmpty) return null;
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(trimmedId)) {
      return ReviewDemoAccount.demoDeptGrade;
    }
    final cacheKey = 'wac_dept_grade_v2_$trimmedId';

    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.trim().isNotEmpty) {
        return cached.trim();
      }
    } catch (_) {}

    try {
      final resp = await _dio.get<List<int>>(
        'https://wac.kmu.edu.tw/stu/stuaca/stum0002.php',
        options: Options(
          responseType: ResponseType.bytes,
          headers: <String, String>{
            ..._cookieHeader,
            'Referer': 'https://wac.kmu.edu.tw/indexstuv2.php',
          },
          followRedirects: true,
          validateStatus: (s) => s != null && s < 400,
        ),
      );
      final bytes = resp.data;
      if (bytes == null || bytes.isEmpty) return null;
      final html = await _decodeWacHtml(bytes);

      final plain = html
          .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
          .replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ')
          .replaceAll(RegExp(r'<[^>]+>'), ' ')
          .replaceAll('&nbsp;', ' ')
          .replaceAll(RegExp(r'\s+'), ' ');

      final match = RegExp(r'系所年級\s+([^\s]+)\s+(\d+)').firstMatch(plain);
      if (match != null) {
        final dept = match.group(1)?.trim() ?? '';
        final grade = match.group(2)?.trim() ?? '';
        if (dept.isNotEmpty) {
          final result = grade.isNotEmpty ? '$dept $grade 年級' : dept;
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(cacheKey, result);
          } catch (_) {}
          return result;
        }
      }
    } catch (_) {}
    return null;
  }
}
