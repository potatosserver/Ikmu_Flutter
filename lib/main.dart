// App 入口點
// 初始化 Riverpod、GoRouter、主題、快取服務

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest.dart' as tz_data;

import 'core.dart';
import 'core/l10n/app_localizations.dart';
import 'core/services/notification_service.dart';
import 'features/irs/services/irs_background_monitor_service.dart';
import 'routing/app_router.dart';
import 'core/ui/responsive.dart';

/// 全域錯誤處理
void _setupErrorHandling() {
  FlutterError.onError = (details) {
    logger.e('Flutter Error: ${details.exception}', stackTrace: details.stack);
  };
  
  PlatformDispatcher.instance.onError = (error, stack) {
    logger.e('Platform Error: $error', stackTrace: stack);
    return true;
  };
}

/// 初始化 sqflite (Linux 需要 ffi)
void _initSqflite() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// 主函式
Future<void> main() async {
  // 確保 Flutter binding 初始化
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化 sqflite (Linux)
  _initSqflite();
  
  // 設定錯誤處理
  _setupErrorHandling();
  
  // 設定系統 UI 模式 (支援豎屏與橫屏，適合平板)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // 啟用邊緣到邊緣 (Android)
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  // 初始化時區資料
  tz_data.initializeTimeZones();
  
  // 初始化快取服務 (sqflite + shared_preferences)
  await CacheService.instance.initialize();

  // 初始化本地通知服務（IRS 新題目提醒與點擊跳轉）
  await NotificationService.instance.initialize();

  // 執行 App
  runApp(
    const ProviderScope(
      child: IKmuApp(),
    ),
  );
}

/// 主應用程式 Widget
class IKmuApp extends ConsumerStatefulWidget {
  const IKmuApp({super.key});

  @override
  ConsumerState<IKmuApp> createState() => _IKmuAppState();
}

class _IKmuAppState extends ConsumerState<IKmuApp> {
  StreamSubscription<IrsNotificationTarget>? _notifSub;

  @override
  void initState() {
    super.initState();
    _notifSub = NotificationService.instance.onTap.listen(_openIrsFromNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = NotificationService.instance.consumePendingTarget();
      if (pending != null && pending.isValid) {
        _openIrsFromNotification(pending);
      }
    });
  }

  void _openIrsFromNotification(IrsNotificationTarget target) {
    if (!mounted) return;
    ref.read(irsPendingNotificationTargetProvider.notifier).state = target;
    final auth = ref.read(authControllerProvider);
    if (auth.isLoggedIn) {
      ref.read(routerProvider).go(RoutePaths.irs);
    }
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final appLocale = ref.watch(localeProvider);
    // 確保 IRS 背景自動偵測服務在 App 啟動後自動依設定恢復監聽
    ref.watch(irsBackgroundMonitorProvider);
    
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      
      // 路由
      routerConfig: router,
      
      // 主題
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      
      // 本地化 (i18n)
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: appLocale,
      
      // Builder 可在此包裹全域 Provider、錯誤邊界等
      builder: (context, child) {
        return ResponsiveLayout(
          child: TextScaleClamp(
            child: MediaQuery(
              // 限制文字縮放最大倍率
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.3),
                ),
              ),
              child: child!,
            ),
          ),
        );
      },
    );
  }
}

/// Logger 簡易實作
class Logger {
  void d(String msg) => debugPrint('[DEBUG] $msg');
  void i(String msg) => debugPrint('[INFO] $msg');
  void w(String msg) => debugPrint('[WARN] $msg');
  void e(String msg, {StackTrace? stackTrace}) {
    debugPrint('[ERROR] $msg');
    if (stackTrace != null) debugPrint(stackTrace.toString());
  }
}

final logger = Logger();