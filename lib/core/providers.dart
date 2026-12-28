// 全域 Provider 定義
// 集中管理所有 Riverpod Provider

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/kmu_client.dart';
import '../core/api/endpoints/endpoints.dart';
import '../core/auth/auth_controller.dart';
import '../core/cache/cache_service.dart';
import '../core/api/services/wac_gate_qr_service.dart';
import '../core/api/services/weather_service.dart';
import 'constants/api_constants.dart';

/// Dio Provider - 全域單例
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: kKmuApiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      // 不在 Dio 層面拋出 HTTP 錯誤狀態碼，改由 _handleResponse 統一處理
      validateStatus: (status) => true,
    ),
  );
  return dio;
}, name: 'dioProvider');

/// 安全儲存 Provider（限定本機裝置 Keychain，避免隨 iCloud 備份遷移）
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
}, name: 'secureStorageProvider');

/// KMU Client Provider
final kmuClientProvider = Provider<KmuClient>((ref) {
  return KmuClient(ref.read(dioProvider));
}, name: 'kmuClientProvider');

/// Endpoints Provider
final endpointsProvider = Provider<Endpoints>((ref) {
  return Endpoints(ref.read(kmuClientProvider));
}, name: 'endpointsProvider');

/// WAC Session 背景預熱 Provider（測試時可覆寫避免觸發真實 HTTP 請求）
final wacPrewarmSessionProvider =
    Provider<void Function({required String userId, required String password})>(
  (ref) => WacGateQrService.instance.prewarmSession,
  name: 'wacPrewarmSessionProvider',
);

/// 認證控制器 Provider
final authControllerProvider = NotifierProvider.autoDispose<AuthController, AuthState>(() {
  return AuthController();
}, name: 'authControllerProvider');

/// 是否處於離線繞過模式 Provider
final isOfflineBypassProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider.select((s) => s.isOfflineBypass));
}, name: 'isOfflineBypassProvider');

/// 是否已登入 Provider
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider.select((s) => s.isLoggedIn));
}, name: 'isLoggedInProvider');

/// 當前登入使用者帳號 (userId) Provider
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider.select((s) => s.userId));
}, name: 'currentUserIdProvider');

/// 當前登入使用者憑證 Provider (userId, password)
/// 從 authController 衍生
final currentUserCredentialsProvider = Provider<Map<String, String>?>((ref) {
  final authState = ref.watch(authControllerProvider);
  if (authState.isLoggedIn && authState.token != null && authState.userId != null && authState.password != null) {
    return {
      'userId': authState.userId!,
      'password': authState.password!,
    };
  }
  return null;
}, name: 'currentUserCredentialsProvider');

/// 快取服務 Provider
final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService.instance;
}, name: 'cacheServiceProvider');

/// 主題模式 Provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
}, name: 'themeModeProvider');

/// 主題種子色偏好鍵值（'dynamic' 代表跟隨 Android 12+ 桌布動態取色）
final themeSeedKeyProvider =
    StateNotifierProvider<ThemeSeedKeyNotifier, String>((ref) {
  return ThemeSeedKeyNotifier();
}, name: 'themeSeedKeyProvider');

class ThemeSeedKeyNotifier extends StateNotifier<String> {
  ThemeSeedKeyNotifier() : super(dynamicKey) {
    _loadFuture = _load();
  }

  static const String dynamicKey = 'dynamic';
  static const String defaultPresetKey = 'kmu_blue';
  static const String _prefKey = 'theme_seed_color_mode';
  static const String _lastPresetPrefKey = 'theme_seed_last_preset';

  static const Map<String, Color> presets = <String, Color>{
    'kmu_blue': Color(0xFF0B57D0),
    'sage_green': Color(0xFF2E6B4E),
    'warm_amber': Color(0xFF9C5700),
    'lavender': Color(0xFF6750A4),
    'rose': Color(0xFF9B4058),
  };

  late final Future<void> _loadFuture;
  bool _loaded = false;
  bool _hasExplicitUpdate = false;
  bool _hasPresetUpdate = false;
  String _lastPresetKey = defaultPresetKey;

  /// 上一次選取的靜態色票鍵值（無紀錄時預設為 'kmu_blue'）
  String get lastPresetKey => _lastPresetKey;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      final savedLast = prefs.getString(_lastPresetPrefKey);

      if (!_hasPresetUpdate) {
        if (savedLast != null && presets.containsKey(savedLast)) {
          _lastPresetKey = savedLast;
        } else if (saved != null && presets.containsKey(saved)) {
          _lastPresetKey = saved;
        }
      }

      if (!_hasExplicitUpdate &&
          mounted &&
          saved != null &&
          (saved == dynamicKey || presets.containsKey(saved))) {
        state = saved;
      }
    } catch (_) {
    } finally {
      _loaded = true;
    }
  }

  Future<void> setSeedKey(String key) async {
    if (key != dynamicKey && !presets.containsKey(key)) return;

    final previousState = state;
    _hasExplicitUpdate = true;
    if (presets.containsKey(key)) {
      _lastPresetKey = key;
      _hasPresetUpdate = true;
    }
    if (mounted) {
      state = key;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, key);
      if (presets.containsKey(key)) {
        await prefs.setString(_lastPresetPrefKey, key);
      } else if (presets.containsKey(previousState) &&
          prefs.getString(_lastPresetPrefKey) == null) {
        await prefs.setString(_lastPresetPrefKey, previousState);
      }
    } catch (_) {}
  }

  /// 切換桌布動態取色：開啟時保留上次色票，關閉時還原上次色票（無紀錄時回退 kmu_blue）
  Future<void> setDynamicEnabled({required bool enabled}) async {
    if (enabled) {
      await setSeedKey(dynamicKey);
      return;
    }
    if (!_loaded && !_hasPresetUpdate) {
      await _loadFuture;
    }
    await setSeedKey(_lastPresetKey);
  }
}

/// 主題模式 Notifier
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt('theme_mode') ?? 0;
      state = ThemeMode.values[themeIndex];
    } catch (_) {
      state = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }
}

/// 應用程式語系 Provider（null 代表跟隨系統預設）
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale?>((ref) {
  return LocaleNotifier();
}, name: 'localeProvider');

class LocaleNotifier extends StateNotifier<Locale?> {
  LocaleNotifier() : super(null) {
    _load();
  }

  static const String _prefKey = 'app_locale_code';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefKey);
      if (code == 'zh') {
        state = const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
          countryCode: 'TW',
        );
      } else if (code == 'en') {
        state = const Locale('en', 'US');
      } else {
        state = null;
      }
    } catch (_) {
      state = null;
    }
  }

  Future<void> setLanguageCode(String? code) async {
    if (code == 'zh') {
      state = const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      );
    } else if (code == 'en') {
      state = const Locale('en', 'US');
    } else {
      state = null;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      if (code == null || code.isEmpty) {
        await prefs.remove(_prefKey);
      } else {
        await prefs.setString(_prefKey, code);
      }
    } catch (_) {}
    // 同步語系到 Android 桌面課表小工具
    try {
      const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
          .invokeMethod<bool>('setWidgetLocale', <String, String>{
        'lang': code ?? '',
      });
    } catch (_) {}
  }
}

/// IRS 依課表智慧推薦課程開關 Provider (預設開啟)
final irsSmartRecommendProvider =
    StateNotifierProvider<IrsSmartRecommendNotifier, bool>((ref) {
  return IrsSmartRecommendNotifier();
}, name: 'irsSmartRecommendProvider');

class IrsSmartRecommendNotifier extends StateNotifier<bool> {
  IrsSmartRecommendNotifier() : super(true) {
    _load();
  }

  static const String _prefKey = 'irs_smart_course_recommend';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool(_prefKey) ?? true;
    } catch (_) {
      state = true;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, enabled);
    } catch (_) {}
  }
}

/// E-Learning Exam Suite 輔助套件開關 Provider (預設停用)
final examSuiteEnabledProvider =
    StateNotifierProvider<ExamSuiteEnabledNotifier, bool>((ref) {
  return ExamSuiteEnabledNotifier();
}, name: 'examSuiteEnabledProvider');

class ExamSuiteEnabledNotifier extends StateNotifier<bool> {
  ExamSuiteEnabledNotifier() : super(false) {
    _load();
  }

  static const String _prefKey = 'elearning_exam_suite_enabled';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool(_prefKey) ?? false;
    } catch (_) {
      state = false;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, enabled);
    } catch (_) {}
  }
}

/// 天氣服務 Provider
final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
}, name: 'weatherServiceProvider');

/// 天氣狀態
class WeatherState {
  const WeatherState({
    this.data,
    this.isLoading = false,
    this.error,
  });

  final WeatherData? data;
  final bool isLoading;
  final String? error;

  WeatherState copyWith({
    WeatherData? data,
    bool? isLoading,
    String? error,
  }) {
    return WeatherState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// 天氣 Notifier
class WeatherNotifier extends Notifier<WeatherState> {
  @override
  WeatherState build() {
    Future.microtask(fetchWeather);
    return const WeatherState(isLoading: true);
  }

  Future<void> fetchWeather() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final weatherService = ref.read(weatherServiceProvider);
      final userId = ref.read(currentUserIdProvider);
      final data = await weatherService.fetchCurrentWeather(userId: userId);
      state = state.copyWith(data: data, isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '載入天氣失敗: $e',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// 天氣 Provider
final weatherProvider = NotifierProvider<WeatherNotifier, WeatherState>(() {
  return WeatherNotifier();
}, name: 'weatherProvider');