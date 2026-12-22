// 認證控制器 - Riverpod 狀態管理
// 不使用 @freezed 避免代碼生成衝突

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/endpoints/endpoints.dart';
import '../api/models.dart';
import '../api/services/wac_gate_qr_service.dart';
import '../config/app_environment.dart';
import '../constants/api_constants.dart';
import '../providers.dart';
import '../../features/courses/pages/my_schedule_page.dart';
import '../../features/irs/providers/irs_providers.dart';
import '../../features/irs/services/irs_background_monitor_service.dart';
import '../../features/irs/services/irs_live_session_manager.dart';
import '../../features/mail/providers/mail_providers.dart';
import 'review_demo_account.dart';

/// 認證狀態
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.isCheckingAutoLogin = false,
    this.isLoggedIn = false,
    this.isOfflineBypass = false,
    this.userProfile,
    this.cachedProfile,
    this.token,
    this.error,
    this.rememberMe = false,
    this.userId,
    this.password,
  });

  factory AuthState.initial() => const AuthState(isCheckingAutoLogin: true);
  final bool isLoading;

  /// App 剛啟動時是否正在檢查／執行記住帳密自動登入
  final bool isCheckingAutoLogin;
  final bool isLoggedIn;
  final bool isOfflineBypass;
  final UserProfile? userProfile;

  /// 上次登入儲存的使用者資訊（供自動登入動畫歡迎頁立即顯示）
  final UserProfile? cachedProfile;
  final String? token;
  final String? error;
  final bool rememberMe;
  final String? userId;
  final String? password;

  static const Object _unset = Object();

  AuthState copyWith({
    bool? isLoading,
    bool? isCheckingAutoLogin,
    bool? isLoggedIn,
    bool? isOfflineBypass,
    UserProfile? userProfile,
    Object? cachedProfile = _unset,
    String? token,
    Object? error = _unset,
    bool? rememberMe,
    String? userId,
    String? password,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isCheckingAutoLogin: isCheckingAutoLogin ?? this.isCheckingAutoLogin,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isOfflineBypass: isOfflineBypass ?? this.isOfflineBypass,
      userProfile: userProfile ?? this.userProfile,
      cachedProfile: identical(cachedProfile, _unset)
          ? this.cachedProfile
          : cachedProfile as UserProfile?,
      token: token ?? this.token,
      error: identical(error, _unset) ? this.error : error as String?,
      rememberMe: rememberMe ?? this.rememberMe,
      userId: userId ?? this.userId,
      password: password ?? this.password,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthState &&
        other.isLoading == isLoading &&
        other.isCheckingAutoLogin == isCheckingAutoLogin &&
        other.isLoggedIn == isLoggedIn &&
        other.userProfile == userProfile &&
        other.cachedProfile == cachedProfile &&
        other.token == token &&
        other.error == error &&
        other.rememberMe == rememberMe &&
        other.userId == userId &&
        other.password == password;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        isCheckingAutoLogin,
        isLoggedIn,
        userProfile,
        cachedProfile,
        token,
        error,
        rememberMe,
        userId,
        password,
      );
}

/// 認證控制器
class AuthController extends Notifier<AuthState> {
  late final Endpoints _endpoints;
  late final FlutterSecureStorage _secureStorage;

  static const String _tokenKey = 'kmutoken';
  static const String _userProfileKey = 'user_profile';
  static const String _rememberMeKey = 'remember_me';
  static const String _savedUserIdKey = 'saved_user_id';
  static const String _savedPasswordKey = 'saved_password';

  @override
  AuthState build() {
    _endpoints = ref.read(endpointsProvider);
    _secureStorage = ref.read(secureStorageProvider);

    // Web 模擬器模式：直接回傳已登入的測試帳號狀態（避免 build() 內同步讀取尚未初始化的 state）
    if (AppEnvironment.isWebSimulator) {
      Future.microtask(() {
        ref.read(irsProvider.notifier).userId = ReviewDemoAccount.userId;
      });
      return const AuthState(
        isLoading: false,
        isCheckingAutoLogin: false,
        isLoggedIn: true,
        token: ReviewDemoAccount.demoToken,
        userProfile: ReviewDemoAccount.demoProfile,
        cachedProfile: ReviewDemoAccount.demoProfile,
        rememberMe: true,
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
      );
    }

    // 嘗試自動登入
    _tryAutoLogin();

    return AuthState.initial();
  }

  /// 嘗試自動登入（讀取上次儲存的使用者資料以顯示美觀動畫歡迎頁，不閃過登入表單）
  Future<void> _tryAutoLogin() async {
    // Web 模擬器模式：自動帶入測試帳密並直接進入離線示範模式（不呼叫真實 API）
    if (AppEnvironment.isWebSimulator) {
      await login(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
        rememberMe: true,
      );
      return;
    }

    try {
      final initialReads = await Future.wait<String?>(<Future<String?>>[
        _safeRead(_tokenKey),
        _safeRead(_rememberMeKey),
      ]);
      final token = initialReads[0];
      final rememberMe = initialReads[1] == 'true';

      if (rememberMe) {
        final credReads = await Future.wait<String?>(<Future<String?>>[
          _safeRead(_savedUserIdKey),
          _safeRead(_savedPasswordKey),
          _safeRead(_userProfileKey),
        ]);
        final userId = credReads[0];
        final password = credReads[1];
        final rawProfile = credReads[2];

        UserProfile? cachedProfile;
        if (rawProfile != null && rawProfile.isNotEmpty) {
          try {
            cachedProfile = UserProfile.fromJson(
              Map<String, dynamic>.from(jsonDecode(rawProfile) as Map),
            );
          } catch (_) {}
        }

        if (token != null && userId != null && password != null) {
          state = state.copyWith(
            isLoading: true,
            isCheckingAutoLogin: true,
            cachedProfile: cachedProfile,
            userId: userId,
            password: password,
            rememberMe: true,
          );
          final ok = await login(
            userId: userId,
            password: password,
            rememberMe: true,
          );
          if (!ok) {
            state = state.copyWith(isCheckingAutoLogin: false, isLoading: false);
          }
          return;
        }

        if (userId != null || password != null) {
          state = state.copyWith(
            isCheckingAutoLogin: false,
            isLoading: false,
            cachedProfile: cachedProfile,
            userId: userId,
            password: password,
            rememberMe: true,
          );
          return;
        }
      }
      state = state.copyWith(isCheckingAutoLogin: false, isLoading: false);
    } catch (e) {
      if (kDebugMode) debugPrint('自動登入失敗: $e');
      state = state.copyWith(isCheckingAutoLogin: false, isLoading: false);
    }
  }

  /// 登入
  Future<bool> login({
    required String userId,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(
      isLoading: true,
      userId: userId,
      password: password,
      rememberMe: rememberMe,
      error: null,
    );

    // 商店審查專用測試帳號，或 Web 模擬器模式（完全拔掉校方 API 登入，強制使用本機示範資料）
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoCredentials(userId, password)) {
      await _saveAuthData(
        token: ReviewDemoAccount.demoToken,
        userProfile: ReviewDemoAccount.demoProfile,
        rememberMe: rememberMe,
        userId: rememberMe ? ReviewDemoAccount.userId : null,
        password: rememberMe ? ReviewDemoAccount.password : null,
      );
      state = state.copyWith(
        isLoading: false,
        isCheckingAutoLogin: false,
        isLoggedIn: true,
        token: ReviewDemoAccount.demoToken,
        userProfile: ReviewDemoAccount.demoProfile,
        cachedProfile: ReviewDemoAccount.demoProfile,
        rememberMe: rememberMe,
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
        error: null,
      );
      ref.read(irsProvider.notifier).userId = ReviewDemoAccount.userId;
      return true;
    }

    try {
      final response = await _endpoints.auth
          .login(
            userId: userId,
            password: password,
            fcmToken: null,
          )
          .timeout(const Duration(seconds: 5));

      if (response.success) {
        final token = response.token;
        final userProfile = response.userInfo;

        if (token != null && userProfile != null) {
          state = state.copyWith(
            isLoading: false,
            isCheckingAutoLogin: false,
            isLoggedIn: true,
            token: token,
            userProfile: userProfile,
            cachedProfile: userProfile,
            rememberMe: rememberMe,
            userId: userId,
            password: password,
            error: null,
          );
          // 設定 IRS endpoint 的 userId (供學生歷史記錄 API 使用)
          ref.read(irsProvider.notifier).userId = userId;
          // 背景寫入安全儲存區與預熱 WAC Session（不阻塞 UI 跳轉）
          unawaited(
            _saveAuthData(
              token: token,
              userProfile: userProfile,
              rememberMe: rememberMe,
              userId: rememberMe ? userId : null,
              password: rememberMe ? password : null,
            ),
          );
          WacGateQrService.instance.prewarmSession(
            userId: userId,
            password: password,
          );
          return true;
        }
      }

      state = state.copyWith(
        isLoading: false,
        error: response.message,
      );
      return false;
    } on TimeoutException {
      state = state.copyWith(
        isLoading: false,
        isCheckingAutoLogin: false,
        error: '學校伺服器連線逾時，可能是校方系統維護或暫時當機',
      );
      return false;
    } on DioException catch (e) {
      final errorMsg = _handleDioError(e);
      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('登入異常: $e');
      state = state.copyWith(
        isLoading: false,
        error: '登入失敗: $e',
      );
      return false;
    }
  }

  /// 登出（同時清除課表快取、桌面小工具與 IRS 監控課程）
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    try {
      final token = state.token;
      if (token != null && !ReviewDemoAccount.isDemoUser(state.userId)) {
        await _endpoints.auth.logout(token);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('登出 API 呼叫失敗: $e');
    } finally {
      ref.read(kmuClientProvider).clearCredentials();
      await _clearUserDataOnLogout();
      await _clearAuthData();
      state = const AuthState(isCheckingAutoLogin: false);
    }
  }

  /// 登出時清除使用者相關快取與背景監控（課表快取、桌面小工具、IRS 監控課程）
  Future<void> _clearUserDataOnLogout() async {
    try {
      await IrsLiveSessionManager.instance.disconnectAndClear();
    } catch (e) {
      if (kDebugMode) debugPrint('登出斷開 IRS 連線失敗: $e');
    }

    try {
      final irsBg = ref.read(irsBackgroundMonitorProvider.notifier);
      await irsBg.clearCourses();
      await irsBg.setEnabled(enabled: false);
    } catch (e) {
      if (kDebugMode) debugPrint('登出清除 IRS 監控課程失敗: $e');
    }

    try {
      await ref.read(cacheServiceProvider).clear(CacheBoxes.courses);
      ref.invalidate(scheduleProvider);
    } catch (e) {
      if (kDebugMode) debugPrint('登出清除課表快取失敗: $e');
    }

    try {
      await ref.read(mailProvider.notifier).clearSavedConfig();
    } catch (e) {
      if (kDebugMode) debugPrint('登出清除信箱設定失敗: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final keysToRemove = prefs
          .getKeys()
          .where(
            (k) =>
                k.startsWith('wac_dept_grade_') ||
                k == 'irs_notified_quiz_keys',
          )
          .toList();
      for (final k in keysToRemove) {
        await prefs.remove(k);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('登出清除系級與通知紀錄失敗: $e');
    }

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
            .invokeMethod<bool>(
          'syncScheduleWidget',
          <String, dynamic>{
            'semester': '',
            'coursesJson': '[]',
          },
        );
      } catch (e) {
        if (kDebugMode) debugPrint('登出清除桌面課表小工具失敗: $e');
      }
    }
  }

  /// 修改密碼
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _endpoints.auth.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (response.success) {
        state = state.copyWith(isLoading: false, error: null);
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: response.message,
      );
      return false;
    } on TimeoutException {
      state = state.copyWith(
        isLoading: false,
        isCheckingAutoLogin: false,
        error: '學校伺服器連線逾時，可能是校方系統維護或暫時當機',
      );
      return false;
    } on DioException catch (e) {
      final errorMsg = _handleDioError(e);
      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('修改密碼異常: $e');
      state = state.copyWith(
        isLoading: false,
        error: '修改密碼失敗: $e',
      );
      return false;
    }
  }

  /// 更新使用者資訊
  Future<void> updateUserProfile(UserProfile profile) async {
    await _secureStorage.write(
      key: _userProfileKey,
      value: jsonEncode(profile.toJson()),
    );
    state = state.copyWith(userProfile: profile);
  }

  /// 手動設定認證狀態 (供測試模式使用)
  void setAuthState({
    required bool isLoggedIn,
    String? token,
    String? userId,
    String? password,
    UserProfile? userProfile,
  }) {
    state = state.copyWith(
      isLoading: false,
      isLoggedIn: isLoggedIn,
      token: token,
      userId: userId,
      password: password,
      userProfile: userProfile,
      error: null,
    );
  }

  // ===========================================
  // 私有方法
  // ===========================================

  /// 安全讀取 secure storage (遠端桌面環境下 libsecret 可能不可用)
  Future<String?> _safeRead(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (e) {
      if (kDebugMode) debugPrint('Secure storage read failed ($key): $e');
      return null;
    }
  }

  /// 安全寫入 secure storage (遠端桌面環境下 libsecret 可能不可用)
  Future<void> _safeWrite({required String key, required String value}) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      if (kDebugMode) debugPrint('Secure storage write failed ($key): $e');
    }
  }

  /// 安全刪除 secure storage (遠端桌面環境下 libsecret 可能不可用)
  Future<void> _safeDelete({required String key}) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      if (kDebugMode) debugPrint('Secure storage delete failed ($key): $e');
    }
  }

  Future<void> _saveAuthData({
    required String token,
    required UserProfile userProfile,
    required bool rememberMe,
    String? userId,
    String? password,
  }) async {
    await Future.wait([
      _safeWrite(key: _tokenKey, value: token),
      _safeWrite(key: _userProfileKey, value: jsonEncode(userProfile.toJson())),
      _safeWrite(key: _rememberMeKey, value: rememberMe.toString()),
    ]);

    if (rememberMe && userId != null && password != null) {
      await Future.wait([
        _safeWrite(key: _savedUserIdKey, value: userId),
        _safeWrite(key: _savedPasswordKey, value: password),
      ]);
    } else {
      await Future.wait([
        _safeDelete(key: _savedUserIdKey),
        _safeDelete(key: _savedPasswordKey),
      ]);
    }
  }

  /// 學校伺服器異常時進入離線繞過模式（僅開放不需即時校方驗證的功能）
  Future<void> enterOfflineBypass() async {
    final uid = state.userId?.trim();
    final pwd = state.password;
    if (state.rememberMe &&
        uid != null &&
        uid.isNotEmpty &&
        pwd != null &&
        pwd.isNotEmpty) {
      await Future.wait([
        _safeWrite(key: _rememberMeKey, value: 'true'),
        _safeWrite(key: _savedUserIdKey, value: uid),
        _safeWrite(key: _savedPasswordKey, value: pwd),
      ]);
    }
    state = state.copyWith(
      isLoading: false,
      isCheckingAutoLogin: false,
      isLoggedIn: true,
      isOfflineBypass: true,
      userProfile: state.cachedProfile ??
          UserProfile(
            userId: uid ?? '',
            userName: '離線模式',
            userType: '訪客',
          ),
      error: null,
    );
  }

  /// 離開離線繞過模式回到登入頁（保留已儲存的帳號密碼、記住我與本機快取）
  void exitOfflineBypass() {
    state = state.copyWith(
      isLoggedIn: false,
      isOfflineBypass: false,
      isLoading: false,
      isCheckingAutoLogin: false,
      error: null,
    );
  }

  Future<void> _clearAuthData() async {
    await Future.wait([
      _safeDelete(key: _tokenKey),
      _safeDelete(key: _userProfileKey),
      _safeDelete(key: _rememberMeKey),
      // 登出時一律清除已儲存之帳號密碼，符合隱私權政策承諾
      _safeDelete(key: _savedUserIdKey),
      _safeDelete(key: _savedPasswordKey),
    ]);
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return '學校伺服器連線逾時，可能是校方系統維護或暫時當機';
      case DioExceptionType.connectionError:
        return '無法連線至學校伺服器，可能是校方系統暫時當機或維護中';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) return '帳號或密碼錯誤';
        if (statusCode == 403) return '權限不足';
        if (statusCode == 429) return '請求過於頻繁，請稍後再試';
        if (statusCode != null && statusCode >= 500) {
          return '學校伺服器暫時異常 ($statusCode)，請稍後再試';
        }
        return '請求失敗: ${e.response?.statusCode}';
      case DioExceptionType.cancel:
        return '請求已取消';
      case DioExceptionType.unknown:
        return '網路錯誤: ${e.message}';
      default:
        return '發生未知錯誤';
    }
  }
}

/// Logger 簡易實作（僅於 Debug 模式輸出，避免 Release 外洩機敏資訊）
class Logger {
  void d(String msg) {
    if (kDebugMode) debugPrint('[DEBUG] $msg');
  }

  void i(String msg) {
    if (kDebugMode) debugPrint('[INFO] $msg');
  }

  void w(String msg) {
    if (kDebugMode) debugPrint('[WARN] $msg');
  }

  void e(String msg, {StackTrace? stackTrace}) {
    if (kDebugMode) {
      if (kDebugMode) debugPrint('[ERROR] $msg');
      if (kDebugMode) if (stackTrace != null) debugPrint(stackTrace.toString());
    }
  }
}

final logger = Logger();