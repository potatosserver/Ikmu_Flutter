// KMU API 客戶端
// 封裝 Dio、加密、簽名、Token 管理
// 對應 Python ikmu.py 實作

import 'dart:convert';
import 'package:dio/dio.dart';

import '../auth/review_demo_account.dart';
import '../config/app_environment.dart';
import '../utils/crypto_utils.dart';
import '../utils/logger.dart';
import '../constants/api_constants.dart';
import '../api/exceptions/api_exception.dart';

/// KMU API 客戶端
class KmuClient {
  KmuClient(this._dio);

  final Dio _dio;

  String _currentUserId = '';
  String _currentToken = '';
  int _loginSeq = 0;

  /// 設定當前使用者憑證 (供後續 API 使用)
  void setCredentials({required String userId, required String token}) {
    ++_loginSeq;
    _currentUserId = userId;
    _currentToken = token;
    _updateAuthHeaders();
  }

  /// 清除認證
  void clearCredentials() {
    ++_loginSeq;
    _currentUserId = '';
    _currentToken = '';
    _dio.options.headers.remove('kmutoken');
    _dio.options.headers.remove('uevw');
    _dio.options.headers.remove('uevw2');
    _dio.options.headers.remove('akfw');
  }

  void _updateAuthHeaders() {
    if (_currentUserId.isNotEmpty) {
      _dio.options.headers['uevw'] = CryptoUtils.generateUevw(_currentUserId);
      _dio.options.headers['uevw2'] = CryptoUtils.generateUevw2ForLogin(_currentUserId);
      _dio.options.headers['akfw'] = kAkfw;
      _dio.options.headers['kmutoken'] = _currentToken;
    } else {
      // 未登入狀態：使用預設 UEVW
      _dio.options.headers['uevw'] = 'da39a3ee5e6b4b0d3255bfef95601890afd80709'; // SHA-1("")
      _dio.options.headers['uevw2'] = 'da39a3ee5e6b4b0d3255bfef95601890afd80709';
      _dio.options.headers['akfw'] = kAkfw;
      _dio.options.headers['kmutoken'] = '';
    }
    _dio.options.headers['User-Agent'] = 'Dalvik/2.1.0 (Linux; U; Android 10; AOSP on IA Emulator Build/QSR1.190920.001)';
    _dio.options.headers['Content-Type'] = 'application/x-www-form-urlencoded';
  }

  /// 安全解析 Response 為 Map<String, dynamic>
  Map<String, dynamic> _parseResponseData(rawData) {
    if (rawData == null) {
      return {'result': false, 'reason': '伺服器未回傳資料', 'items': null};
    }

    if (rawData is Map<String, dynamic>) {
      return rawData;
    }

    if (rawData is Map) {
      return Map<String, dynamic>.from(rawData);
    }

    if (rawData is String) {
      final trimmed = rawData.trim();
      if (trimmed.isEmpty) {
        return {'result': false, 'reason': '伺服器回傳空內容', 'items': null};
      }
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        } else {
          return {'result': true, 'reason': '', 'items': decoded};
        }
      } catch (e) {
        // 如果是 HTML 或是非 JSON 字串
        return {
          'result': false,
          'reason': '無效的回應格式: $trimmed',
          'items': null,
        };
      }
    }

    return {
      'result': false,
      'reason': '未知的回應格式 (${rawData.runtimeType})',
      'items': null,
    };
  }

  /// 登入 - 取得 kmutoken (對應 Python /verify 端點)
  Future<Map<String, dynamic>> login({
    required String userId,
    required String password,
    String? fcmToken,
  }) async {
    if (AppEnvironment.isWebSimulator || ReviewDemoAccount.isDemoUser(userId)) {
      ++_loginSeq;
      _currentUserId = ReviewDemoAccount.userId;
      _currentToken = ReviewDemoAccount.demoToken;
      return <String, dynamic>{
        'success': true,
        'message': '【離線模擬模式】已略過校方登入請求',
        'data': <String, dynamic>{
          'token': ReviewDemoAccount.demoToken,
          'userId': ReviewDemoAccount.demoStudentId,
          'userName': ReviewDemoAccount.demoProfile.userName,
          'userType': ReviewDemoAccount.demoProfile.userType,
        },
      };
    }

    final seq = ++_loginSeq;
    _currentUserId = userId;
    _currentToken = '';

    // 登入時 headers: uevw=SHA1(userId), uevw2=動態加密, akfw, kmutoken=""
    final uevw = CryptoUtils.generateUevw(userId);
    final uevw2 = CryptoUtils.generateUevw2ForLogin(userId);

    _dio.options.headers['uevw'] = uevw;
    _dio.options.headers['uevw2'] = uevw2;
    _dio.options.headers['akfw'] = kAkfw;
    _dio.options.headers['kmutoken'] = '';
    _dio.options.headers['Content-Type'] = 'application/x-www-form-urlencoded';
    _dio.options.headers['User-Agent'] = 'Dalvik/2.1.0 (Linux; U; Android 10; AOSP on IA Emulator Build/QSR1.190920.001)';

    logger.d('[KmuClient] Login POST $kKmuApiBaseUrl${ApiEndpoints.login}');

    try {
      // 依照 Python 格式: id, pw 加密後送 form-urlencoded
      final encryptedId = CryptoUtils.encrypt3DesHex(userId);
      final encryptedPw = CryptoUtils.encrypt3DesHex(password);

      final formData = {
        'id': encryptedId,
        'pw': encryptedPw,
        'os': 'android',
        't': fcmToken ?? '',
        'lang': '0',
        'device': 'AOSP on IA Emulator',
        'deviceid': 'flutter_${DateTime.now().millisecondsSinceEpoch}',
      };

      final response = await _dio.post(
        ApiEndpoints.login,
        data: formData,
      );

      logger.d('[KmuClient] Login response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = _parseResponseData(response.data);
        if (data['result'].toString() == 'true') {
          final items = data['items'];
          if (items is Map && items['token'] != null) {
            final token = items['token'].toString();
            if (seq == _loginSeq) {
              _currentUserId = userId;
              _currentToken = token;
              _updateAuthHeaders(); // 更新 headers 帶入 token
            }
            return {
              'success': true,
              'message': data['reason']?.toString() ?? '登入成功',
              'data': items,
            };
          }
        }
        return {
          'success': false,
          'message': data['reason']?.toString() ?? '登入失敗',
        };
      }
      final statusCode = response.statusCode;
      if (statusCode == 401) {
        return {'success': false, 'message': '帳號或密碼錯誤'};
      }
      if (statusCode == 403) {
        return {'success': false, 'message': '權限不足'};
      }
      if (statusCode == 429) {
        return {'success': false, 'message': '請求過於頻繁，請稍後再試'};
      }
      if (statusCode != null && statusCode >= 500) {
        return {
          'success': false,
          'message': '學校伺服器暫時異常 ($statusCode)，請稍後再試',
        };
      }
      return {
        'success': false,
        'message': 'HTTP $statusCode: ${response.statusMessage}',
      };
    } on DioException catch (e) {
      logger.w('[KmuClient] DioException (${e.response?.statusCode}): ${e.message}');
      return {
        'success': false,
        'message': _extractDioError(e),
      };
    } catch (e) {
      logger.w('[KmuClient] Login exception: ${e.runtimeType}');
      return {
        'success': false,
        'message': '登入異常，請稍後再試',
      };
    }
  }

  /// 登出
  Future<void> logout() async {
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(_currentUserId)) {
      clearCredentials();
      return;
    }
    try {
      await _dio.post(ApiEndpoints.logout);
    } finally {
      clearCredentials();
    }
  }

  /// GET 請求 - 對應 Python GET 方式 (query parameters)
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) async {
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(_currentUserId)) {
      logger.d('[KmuClient] 示範／Web 模擬器模式已攔截 GET $path');
      return const <String, dynamic>{
        'success': false,
        'message': '示範模式不呼叫校方伺服器',
        'data': null,
      };
    }
    try {
      logger.d('[KmuClient] GET $path');
      final response = await _dio.get(path, queryParameters: queryParameters);
      logger.d('[KmuClient] GET $path status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      throw ApiException.fromError(e);
    }
  }

  /// POST 請求 - 對應 Python POST 方式 (form data)
  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? data}) async {
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(_currentUserId)) {
      logger.d('[KmuClient] 示範／Web 模擬器模式已攔截 POST $path');
      return const <String, dynamic>{
        'success': false,
        'message': '示範模式不呼叫校方伺服器',
        'data': null,
      };
    }
    try {
      logger.d('[KmuClient] POST $path');
      final response = await _dio.post(path, data: data);
      logger.d('[KmuClient] POST $path status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      throw ApiException.fromError(e);
    }
  }

  /// POST 請求 - 支援自定義 Options (headers 等)
  Future<Map<String, dynamic>> postWithOptions(
    String path, {
    Map<String, dynamic>? data,
    Options? options,
  }) async {
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(_currentUserId)) {
      logger.d('[KmuClient] 示範／Web 模擬器模式已攔截 POST $path (custom options)');
      return const <String, dynamic>{
        'success': false,
        'message': '示範模式不呼叫校方伺服器',
        'data': null,
      };
    }
    try {
      logger.d('[KmuClient] POST $path (custom options)');
      final response = await _dio.post(path, data: data, options: options);
      logger.d('[KmuClient] POST $path status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      throw ApiException.fromError(e);
    }
  }

  /// 處理回應 - Python 格式 (result 為字串 "true"/"false")
  Map<String, dynamic> _handleResponse(Response response) {
    final responseData = _parseResponseData(response.data);
    final result = responseData['result']?.toString();

    if (result == 'true') {
      return {
        'success': true,
        'message': _safeMessage(responseData['reason']) ?? '成功',
        'data': responseData['items'],
      };
    }

    return {
      'success': false,
      'message': _safeMessage(responseData['reason']) ?? '請求失敗',
      'data': responseData['items'],
    };
  }

  /// 安全取得訊息字串，避免 null 變成 literal "null"
  String? _safeMessage(Object? value) {
    if (value == null) return null;
    final s = value.toString();
    return s == 'null' || s.isEmpty ? null : s;
  }

  String _extractDioError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data['reason'] != null) {
        return data['reason'] as String;
      } else if (data is Map && data['message'] != null) {
        return data['message'] as String;
      }
      final statusCode = e.response!.statusCode;
      if (statusCode == 401) return '帳號或密碼錯誤';
      if (statusCode == 403) return '權限不足';
      if (statusCode == 429) return '請求過於頻繁，請稍後再試';
      if (statusCode != null && statusCode >= 500) {
        return '學校伺服器暫時異常 ($statusCode)，請稍後再試';
      }
      return 'HTTP $statusCode: ${e.response!.statusMessage}';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '學校伺服器連線逾時，可能是校方系統維護或暫時當機';
      case DioExceptionType.badResponse:
        return '學校伺服器暫時異常 (${e.response?.statusCode})';
      case DioExceptionType.connectionError:
        return '無法連線至學校伺服器，可能是校方系統暫時當機或維護中';
      default:
        return '網路錯誤: ${e.message}';
    }
  }

  /// 取得原始 Dio 實例 (進階用法)
  Dio get dio => _dio;
}