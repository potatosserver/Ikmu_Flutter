// 認證控制器 - Riverpod 狀態管理
// 不使用 @freezed 避免代碼生成衝突

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/endpoints/endpoints.dart';
import '../api/models.dart';
import '../config/app_environment.dart';
import '../constants/api_constants.dart';
import '../providers.dart';
import '../utils/logger.dart';
import '../../features/irs/providers/irs_providers.dart';
import '../../features/irs/services/irs_live_session_manager.dart';
import '../../features/mail/providers/mail_cache_store.dart';
import '../../features/mail/providers/mail_providers.dart'
    show kmuMailServiceProvider;
import 'review_demo_account.dart';

/// 認證狀態
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.isCheckingAutoLogin = false,
    this.isLoggedIn = false,
    this.isOfflineBypass = false,
    this.canEnterOffline = false,
    this.isBackgroundLoginPending = false,
    this.backgroundLoginError,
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

  /// 是否可顯示「以離線模式進入」選項（登入等待滿 5 秒或發生伺服器／網路類錯誤時為 true）
  final bool canEnterOffline;

  /// 使用者進入離線模式後，是否仍有登入請求在背景繼續執行
  final bool isBackgroundLoginPending;

  /// 背景登入最終失敗時低調記錄的錯誤原因（不觸發前景錯誤頁或強制導航）
  final String? backgroundLoginError;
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
    bool? canEnterOffline,
    bool? isBackgroundLoginPending,
    Object? backgroundLoginError = _unset,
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
      canEnterOffline: canEnterOffline ?? this.canEnterOffline,
      isBackgroundLoginPending:
          isBackgroundLoginPending ?? this.isBackgroundLoginPending,
      backgroundLoginError: identical(backgroundLoginError, _unset)
          ? this.backgroundLoginError
          : backgroundLoginError as String?,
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
        other.isOfflineBypass == isOfflineBypass &&
        other.canEnterOffline == canEnterOffline &&
        other.isBackgroundLoginPending == isBackgroundLoginPending &&
        other.backgroundLoginError == backgroundLoginError &&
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
        isOfflineBypass,
        canEnterOffline,
        isBackgroundLoginPending,
        backgroundLoginError,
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
  late final void Function({required String userId, required String password})
      _prewarmWacSession;

  /// 登入請求等待滿此時長後提示「以離線模式進入」（底層請求不中斷，由 Dio 30 秒上限控管）
  static const Duration offlinePromptDelay = Duration(seconds: 5);

  static const String _tokenKey = 'kmutoken';
  static const String _userProfileKey = 'user_profile';
  static const String _rememberMeKey = 'remember_me';
  static const String _savedUserIdKey = 'saved_user_id';
  static const String _savedPasswordKey = 'saved_password';

  int _authGeneration = 0;
  int? _inFlightLoginGeneration;
  Timer? _offlinePromptTimer;
  final Set<Timer> _storageReadTimers = <Timer>{};
  bool _isDisposed = false;

  bool _isCurrentGeneration(int generation) =>
      !_isDisposed && _authGeneration == generation;

  void _cancelOfflinePromptTimer() {
    _offlinePromptTimer?.cancel();
    _offlinePromptTimer = null;
  }

  void _finishInFlightLogin(int generation) {
    if (_inFlightLoginGeneration == generation) {
      _inFlightLoginGeneration = null;
    }
    _cancelOfflinePromptTimer();
  }

  void _cancelStorageReadTimers() {
    for (final timer in _storageReadTimers) {
      timer.cancel();
    }
    _storageReadTimers.clear();
  }

  void _disposeResources() {
    _isDisposed = true;
    ++_authGeneration;
    _inFlightLoginGeneration = null;
    _cancelOfflinePromptTimer();
    _cancelStorageReadTimers();
  }

  @override
  AuthState build() {
    _endpoints = ref.read(endpointsProvider);
    _secureStorage = ref.read(secureStorageProvider);
    _prewarmWacSession = ref.read(wacPrewarmSessionProvider);
    _isDisposed = false;
    _authGeneration = 0;
    _inFlightLoginGeneration = null;
    _cancelOfflinePromptTimer();
    ref.onDispose(_disposeResources);

    // Web 模擬器模式：直接回傳已登入的測試帳號狀態（避免 build() 內同步讀取尚未初始化的 state）
    if (AppEnvironment.isWebSimulator) {
      ref.read(kmuClientProvider).setCredentials(
            userId: ReviewDemoAccount.userId,
            token: ReviewDemoAccount.demoToken,
          );
      Future.microtask(() {
        if (!_isDisposed) {
          ref.read(irsProvider.notifier).userId = ReviewDemoAccount.userId;
        }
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
    final autoGen = _authGeneration;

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
      if (!_isCurrentGeneration(autoGen) || state.isLoggedIn) return;

      final token = initialReads[0];
      final rememberMe = initialReads[1] == 'true';

      if (rememberMe) {
        final credReads = await Future.wait<String?>(<Future<String?>>[
          _safeRead(_savedUserIdKey),
          _safeRead(_savedPasswordKey),
          _safeRead(_userProfileKey),
        ]);
        if (!_isCurrentGeneration(autoGen) || state.isLoggedIn) return;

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
            canEnterOffline: false,
            cachedProfile: cachedProfile,
            userId: userId,
            password: password,
            rememberMe: true,
            error: null,
          );
          await login(
            userId: userId,
            password: password,
            rememberMe: true,
          );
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
      if (!_isCurrentGeneration(autoGen) || state.isLoggedIn) return;
      state = state.copyWith(isCheckingAutoLogin: false, isLoading: false);
    } catch (e) {
      logger.w('自動登入失敗', error: e);
      if (!_isCurrentGeneration(autoGen) || state.isLoggedIn) return;
      state = state.copyWith(isCheckingAutoLogin: false, isLoading: false);
    }
  }

  /// 登入
  ///
  /// 不提前在 5 秒中斷請求，改由 Dio BaseOptions（connect/receive/send 各 30 秒）控管上限；
  /// 等待滿 [offlinePromptDelay]（5 秒）時開啟 [AuthState.canEnterOffline]，讓使用者可選擇
  /// 先以離線模式進入，而原登入請求持續在背景跑完並依結果自動升級或靜默留在離線模式。
  Future<bool> login({
    required String userId,
    required String password,
    bool rememberMe = false,
  }) async {
    final generation = ++_authGeneration;
    _cancelOfflinePromptTimer();
    _inFlightLoginGeneration = null;

    state = state.copyWith(
      isLoading: true,
      isLoggedIn: false,
      isOfflineBypass: false,
      canEnterOffline: false,
      isBackgroundLoginPending: false,
      backgroundLoginError: null,
      userId: userId,
      password: password,
      rememberMe: rememberMe,
      error: null,
    );

    // 商店審查專用測試帳號，或 Web 模擬器模式（完全拔掉校方 API 登入，強制使用本機示範資料）
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoCredentials(userId, password)) {
      if (!AppEnvironment.isWebSimulator) {
        await _saveAuthData(
          token: ReviewDemoAccount.demoToken,
          userProfile: ReviewDemoAccount.demoProfile,
          rememberMe: rememberMe,
          userId: rememberMe ? ReviewDemoAccount.userId : null,
          password: rememberMe ? ReviewDemoAccount.password : null,
        );
      }
      if (!_isCurrentGeneration(generation)) return false;
      state = state.copyWith(
        isLoading: false,
        isCheckingAutoLogin: false,
        isLoggedIn: true,
        isOfflineBypass: false,
        canEnterOffline: false,
        isBackgroundLoginPending: false,
        backgroundLoginError: null,
        token: ReviewDemoAccount.demoToken,
        userProfile: ReviewDemoAccount.demoProfile,
        cachedProfile: ReviewDemoAccount.demoProfile,
        rememberMe: rememberMe,
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
        error: null,
      );
      ref.read(kmuClientProvider).setCredentials(
            userId: ReviewDemoAccount.userId,
            token: ReviewDemoAccount.demoToken,
          );
      ref.read(irsProvider.notifier).userId = ReviewDemoAccount.userId;
      return true;
    }

    _inFlightLoginGeneration = generation;
    _offlinePromptTimer = Timer(offlinePromptDelay, () {
      if (!_isCurrentGeneration(generation)) return;
      if (!state.isLoggedIn && (state.isLoading || state.isCheckingAutoLogin)) {
        state = state.copyWith(canEnterOffline: true);
      }
    });

    try {
      final response = await _endpoints.auth.login(
        userId: userId,
        password: password,
        fcmToken: null,
      );

      if (!_isCurrentGeneration(generation)) return false;
      _finishInFlightLogin(generation);

      if (response.success) {
        final token = response.token;
        final userProfile = response.userInfo;

        if (token != null && userProfile != null) {
          final wasOfflineBypass = state.isOfflineBypass;
          state = state.copyWith(
            isLoading: false,
            isCheckingAutoLogin: false,
            isLoggedIn: true,
            isOfflineBypass: false,
            canEnterOffline: false,
            isBackgroundLoginPending: false,
            backgroundLoginError: null,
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
          _prewarmWacSession(
            userId: userId,
            password: password,
          );
          if (wasOfflineBypass) {
            logger.i('背景登入成功，已自動升級為正式登入');
          }
          return true;
        }

        _handleLoginFailure(
          errorMsg: response.message.isNotEmpty
              ? response.message
              : '學校伺服器回應資料異常，請稍後再試',
          allowOffline: true,
        );
        return false;
      }

      _handleLoginFailure(
        errorMsg: response.message,
        allowOffline: isOfflineEligibleErrorMessage(response.message),
      );
      return false;
    } on TimeoutException {
      if (!_isCurrentGeneration(generation)) return false;
      _finishInFlightLogin(generation);
      _handleLoginFailure(
        errorMsg: '學校伺服器連線逾時，可能是校方系統維護或暫時當機',
        allowOffline: true,
      );
      return false;
    } on DioException catch (e) {
      if (!_isCurrentGeneration(generation)) return false;
      _finishInFlightLogin(generation);
      _handleLoginFailure(
        errorMsg: _handleDioError(e),
        allowOffline: _isOfflineEligibleDioError(e),
      );
      return false;
    } catch (e) {
      if (!_isCurrentGeneration(generation)) return false;
      _finishInFlightLogin(generation);
      logger.w('登入異常', error: e);
      _handleLoginFailure(
        errorMsg: '登入失敗: $e',
        allowOffline: true,
      );
      return false;
    }
  }

  /// 靜默刷新登入工作階段（不改寫 `isLoggedIn`／`isLoading`／`error`，不觸發路由重導）
  ///
  /// 供 IRS 等已登入頁面在 token 過期時於背景換取新 `kmutoken`；
  /// 若目前處於離線繞過模式、尚未登入或刷新期間已登出／切換帳號，直接回傳 `false`。
  Future<bool> refreshSession() async {
    if (_isDisposed || !state.isLoggedIn || state.isOfflineBypass) {
      return false;
    }

    final userId = state.userId?.trim() ?? '';
    final password = state.password ?? '';
    if (userId.isEmpty || password.isEmpty) {
      return false;
    }

    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(userId)) {
      ref.read(kmuClientProvider).setCredentials(
            userId: ReviewDemoAccount.userId,
            token: ReviewDemoAccount.demoToken,
          );
      return true;
    }

    final generation = _authGeneration;
    try {
      final response = await _endpoints.auth.login(
        userId: userId,
        password: password,
        fcmToken: null,
      );
      if (!_isCurrentGeneration(generation) ||
          !state.isLoggedIn ||
          state.isOfflineBypass) {
        return false;
      }

      if (response.success) {
        final token = response.token;
        final userProfile = response.userInfo ?? state.userProfile;
        if (token != null && token.isNotEmpty) {
          state = state.copyWith(
            token: token,
            userProfile: userProfile,
            cachedProfile: userProfile ?? state.cachedProfile,
          );
          ref.read(irsProvider.notifier).userId = userId;
          if (userProfile != null) {
            unawaited(
              _saveAuthData(
                token: token,
                userProfile: userProfile,
                rememberMe: state.rememberMe,
                userId: state.rememberMe ? userId : null,
                password: state.rememberMe ? password : null,
              ),
            );
          }
          return true;
        }
      }
      logger.w('靜默刷新登入憑證失敗: ${response.message}');
      return false;
    } catch (e) {
      logger.w('靜默刷新登入憑證異常', error: e);
      return false;
    }
  }

  /// 登出（同時清除課表快取、桌面小工具、信箱憑證與 IRS 監控課程）
  Future<void> logout() async {
    final generation = ++_authGeneration;
    _inFlightLoginGeneration = null;
    _cancelOfflinePromptTimer();

    state = state.copyWith(
      isLoading: true,
      canEnterOffline: false,
      isBackgroundLoginPending: false,
      backgroundLoginError: null,
    );

    try {
      final token = state.token;
      if (token != null && !ReviewDemoAccount.isDemoUser(state.userId)) {
        await _endpoints.auth.logout(token);
      }
    } catch (e) {
      logger.w('登出 API 呼叫失敗', error: e);
    } finally {
      ref.read(kmuClientProvider).clearCredentials();
      await _clearUserDataOnLogout();
      await _clearAuthData();
      if (_isCurrentGeneration(generation)) {
        state = const AuthState(isCheckingAutoLogin: false);
      }
    }
  }

  /// 登出時清除使用者相關快取與背景監控（課表快取、桌面小工具、信箱憑證與 IRS 監控課程）
  ///
  /// 注意：不可透過自身 `ref` 反向讀取或 invalidate 依賴 `authControllerProvider` 的子 Provider
  /// （如 `irsBackgroundMonitorProvider`、`scheduleProvider`、`mailProvider`），
  /// 避免在 Riverpod 3 觸發 `CircularDependencyError`；此處直接清理持久化儲存與原生排程，
  /// 各子 Provider 的記憶體狀態則由其自身監聽 `authControllerProvider` 登出事件後同步重置。
  Future<void> _clearUserDataOnLogout() async {
    try {
      await IrsLiveSessionManager.instance.disconnectAndClear();
    } catch (e) {
      logger.w('登出斷開 IRS 連線失敗', error: e);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('irs_bg_monitor_enabled', false);
      await prefs.setString('irs_bg_monitor_courses', '[]');
      if (!kIsWeb && Platform.isAndroid) {
        await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
            .invokeMapMethod<String, dynamic>(
          'syncConfig',
          <String, dynamic>{
            'enabled': false,
            'userId': '',
            'windowsJson': '[]',
          },
        );
      }
    } catch (e) {
      logger.w('登出清除 IRS 監控課程失敗', error: e);
    }

    try {
      await ref.read(cacheServiceProvider).clear(CacheBoxes.courses);
    } catch (e) {
      logger.w('登出清除課表快取失敗', error: e);
    }

    try {
      await MailCacheStore(storage: _secureStorage)
          .clearAll(ref.read(cacheServiceProvider));
      await ref.read(kmuMailServiceProvider).disconnect();
    } catch (e) {
      logger.w('登出清除信箱設定失敗', error: e);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final keysToRemove = prefs
          .getKeys()
          .where((k) => k.startsWith('wac_dept_grade_'))
          .toList();
      for (final k in keysToRemove) {
        await prefs.remove(k);
      }
    } catch (e) {
      logger.w('登出清除系級紀錄失敗', error: e);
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
        logger.w('登出清除桌面課表小工具失敗', error: e);
      }
    }
  }

  /// 修改密碼
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(state.userId)) {
      state = state.copyWith(isLoading: false, error: null);
      return true;
    }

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
      logger.w('修改密碼異常', error: e);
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
    ++_authGeneration;
    _inFlightLoginGeneration = null;
    _cancelOfflinePromptTimer();
    _cancelStorageReadTimers();
    state = state.copyWith(
      isLoading: false,
      isCheckingAutoLogin: false,
      isLoggedIn: isLoggedIn,
      isOfflineBypass: false,
      canEnterOffline: false,
      isBackgroundLoginPending: false,
      backgroundLoginError: null,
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

  static const Duration _storageReadTimeout = Duration(seconds: 5);

  /// 安全讀取 secure storage (遠端桌面環境下 libsecret 可能不可用，並避免 Web/桌面環境永久卡住)
  Future<String?> _safeRead(String key) {
    final completer = Completer<String?>();
    late final Timer timer;
    timer = Timer(_storageReadTimeout, () {
      _storageReadTimers.remove(timer);
      if (!completer.isCompleted) {
        logger.w('Secure storage read timed out ($key)');
        completer.complete(null);
      }
    });
    _storageReadTimers.add(timer);

    () async {
      try {
        final value = await _secureStorage.read(key: key);
        if (!completer.isCompleted) {
          completer.complete(value);
        }
      } catch (e) {
        logger.w('Secure storage read failed ($key)', error: e);
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      } finally {
        timer.cancel();
        _storageReadTimers.remove(timer);
      }
    }();

    return completer.future;
  }

  /// 安全寫入 secure storage (遠端桌面環境下 libsecret 可能不可用)
  Future<void> _safeWrite({required String key, required String value}) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (e) {
      logger.w('Secure storage write failed ($key)', error: e);
    }
  }

  /// 安全刪除 secure storage (遠端桌面環境下 libsecret 可能不可用)
  Future<void> _safeDelete({required String key}) async {
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      logger.w('Secure storage delete failed ($key)', error: e);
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

  /// 學校伺服器異常或回應較慢時進入離線繞過模式（僅開放不需即時校方驗證的功能）
  ///
  /// 若此時仍有同 generation 的登入請求在進行中，不中斷該請求，改轉為背景登入：
  /// 成功後自動升級為正式登入，失敗則靜默維持離線模式。
  Future<void> enterOfflineBypass() async {
    if (_isDisposed) return;
    // 已正式登入時不降級為離線模式
    if (state.isLoggedIn && !state.isOfflineBypass) return;

    final generation = _authGeneration;
    final hasInFlightLogin = _inFlightLoginGeneration == generation;
    _cancelOfflinePromptTimer();

    final uid = state.userId?.trim();
    final pwd = state.password;
    final shouldPersistCredentials = state.rememberMe &&
        uid != null &&
        uid.isNotEmpty &&
        pwd != null &&
        pwd.isNotEmpty;

    state = state.copyWith(
      isLoading: false,
      isCheckingAutoLogin: false,
      isLoggedIn: true,
      isOfflineBypass: true,
      canEnterOffline: false,
      isBackgroundLoginPending: hasInFlightLogin,
      backgroundLoginError: null,
      userProfile: state.cachedProfile ??
          UserProfile(
            userId: uid ?? '',
            userName: '離線模式',
            userType: '訪客',
          ),
      error: null,
    );

    if (shouldPersistCredentials) {
      await Future.wait([
        _safeWrite(key: _rememberMeKey, value: 'true'),
        _safeWrite(key: _savedUserIdKey, value: uid),
        _safeWrite(key: _savedPasswordKey, value: pwd),
      ]);
    }
  }

  /// 離開離線繞過模式回到登入頁（保留已儲存的帳號密碼、記住我與本機快取）
  ///
  /// 同時推進 generation，避免先前仍在背景執行的舊登入結果覆蓋返回登入頁後的新狀態。
  void exitOfflineBypass() {
    ++_authGeneration;
    _inFlightLoginGeneration = null;
    _cancelOfflinePromptTimer();
    state = state.copyWith(
      isLoggedIn: false,
      isOfflineBypass: false,
      isLoading: false,
      isCheckingAutoLogin: false,
      canEnterOffline: false,
      isBackgroundLoginPending: false,
      backgroundLoginError: null,
      error: null,
    );
  }

  void _handleLoginFailure({
    required String errorMsg,
    required bool allowOffline,
  }) {
    if (state.isOfflineBypass) {
      logger.w('背景登入失敗，維持離線模式: $errorMsg');
      state = state.copyWith(
        isLoading: false,
        isCheckingAutoLogin: false,
        canEnterOffline: false,
        isBackgroundLoginPending: false,
        backgroundLoginError: errorMsg,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      isCheckingAutoLogin: false,
      canEnterOffline: allowOffline,
      isBackgroundLoginPending: false,
      backgroundLoginError: null,
      error: errorMsg,
    );
  }

  /// 判斷錯誤訊息是否屬於伺服器／網路／逾時類錯誤（適合提供離線模式入口）
  /// 帳號或密碼錯誤（如 401、密碼錯誤、權限不足）回傳 false，避免誤導使用者進入離線模式。
  static bool isOfflineEligibleErrorMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('帳號或密碼錯誤') ||
        lower.contains('密碼錯誤') ||
        lower.contains('帳號錯誤') ||
        lower.contains('無此帳號') ||
        lower.contains('帳號不存在') ||
        lower.contains('權限不足') ||
        lower.contains('http 401') ||
        lower.contains('http 403') ||
        lower.contains('unauthorized') ||
        lower.contains('invalid password') ||
        lower.contains('wrong password') ||
        lower.contains('請求已取消')) {
      return false;
    }

    return lower.contains('逾時') ||
        lower.contains('timeout') ||
        lower.contains('timed out') ||
        lower.contains('無法連線') ||
        lower.contains('網路錯誤') ||
        lower.contains('伺服器暫時異常') ||
        lower.contains('伺服器錯誤') ||
        lower.contains('伺服器回應資料異常') ||
        lower.contains('無效的回應格式') ||
        lower.contains('登入異常') ||
        lower.contains('請求過於頻繁') ||
        lower.contains('socketexception') ||
        lower.contains('connection') ||
        lower.contains('failed host lookup') ||
        RegExp(r'\bhttp\s*5\d{2}\b').hasMatch(lower) ||
        RegExp(r'\bhttp\s*429\b').hasMatch(lower);
  }

  bool _isOfflineEligibleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return true;
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == null) return true;
        return statusCode >= 500 || statusCode == 429;
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return false;
      default:
        return true;
    }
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