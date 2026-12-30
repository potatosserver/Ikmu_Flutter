// App 入口點
// 初始化 Riverpod、GoRouter、主題、快取服務

import 'dart:async';
import 'dart:ui';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz_data;

import 'core.dart';
import 'core/l10n/app_localizations.dart';
import 'core/services/class_reminder_service.dart';
import 'core/services/exam_suite_script_service.dart';
import 'core/services/firebase/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'features/irs/services/irs_background_monitor_service.dart';
import 'routing/app_router.dart';
import 'routing/entry_navigation.dart';
import 'shared/widgets/app_scaffold.dart';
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

/// 主函式
Future<void> main() async {
  // 確保 Flutter binding 初始化
  WidgetsFlutterBinding.ensureInitialized();
  
  // 設定錯誤處理
  _setupErrorHandling();
  
  // 初始化時區資料
  tz_data.initializeTimeZones();

  // 並行執行互不相依的啟動初始化，縮短冷啟動等待時間
  await Future.wait([
    if (!kIsWeb) ...[
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]),
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
    ],
    initializeDateFormatting(),
    CacheService.instance.initialize(),
    NotificationService.instance.initialize(),
  ]);

  // 初始化 Firebase Core、App Check、FCM 推播與雲端裝置活躍回報（非阻塞、缺設定檔時安全略過）
  unawaited(_initFirebaseServices());

  // 若使用者已啟用 Exam Suite，於背景檢查版本並更新腳本
  unawaited(ExamSuiteScriptService.instance.syncIfEnabled());

  // 執行 App
  runApp(
    const ProviderScope(
      child: IKmuApp(),
    ),
  );
}

Future<void> _initFirebaseServices() async {
  try {
    final ready = await FirebaseCoreService.instance.ensureInitialized();
    if (!ready) return;

    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
        providerApple: const AppleAppAttestProvider(),
      );
    } catch (e) {
      logger.w('[Firebase] App Check 啟用失敗（略過）', error: e);
    }

    await FcmMessageHandler.instance.registerListeners();
    await FirestoreDeviceStatsService.instance.reportAppActive();
  } catch (e) {
    logger.w('[Firebase] 啟動初始化失敗', error: e);
  }
}

/// 主應用程式 Widget
class IKmuApp extends ConsumerStatefulWidget {
  const IKmuApp({super.key});

  @override
  ConsumerState<IKmuApp> createState() => _IKmuAppState();
}

class _IKmuAppState extends ConsumerState<IKmuApp> {
  final EntryNavigationCoordinator _entryCoordinator =
      EntryNavigationCoordinator();
  StreamSubscription<IrsNotificationTarget>? _notifSub;
  StreamSubscription<String>? _routeSub;
  Color? _dynamicSeedColor;

  @override
  void initState() {
    super.initState();
    _loadDynamicSeedColor();
    _notifSub = NotificationService.instance.onTap.listen(_openIrsFromNotification);
    _routeSub = NotificationService.instance.onRouteTap.listen(_openTargetRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pendingTarget = NotificationService.instance.consumePendingTarget();
      final pendingRoute = NotificationService.instance.consumePendingRoute();
      if (pendingTarget != null && pendingTarget.isValid) {
        _openIrsFromNotification(pendingTarget);
        return;
      }
      if (pendingRoute != null && pendingRoute.isNotEmpty) {
        _openTargetRoute(pendingRoute);
      }
    });
  }

  Future<void> _loadDynamicSeedColor() async {
    try {
      final argb = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
          .invokeMethod<int>('getDynamicSeedColor');
      if (argb != null && mounted) {
        setState(() => _dynamicSeedColor = Color(argb));
      }
    } catch (_) {
      // 非 Android 12+ 或測試環境忽略，自動使用預設 Google Blue 色盤
    }
  }

  bool _canDeepLinkNow() {
    final auth = ref.read(authControllerProvider);
    final reminder = ref.read(classReminderProvider);
    return auth.isLoggedIn &&
        !auth.isCheckingAutoLogin &&
        reminder.loaded &&
        reminder.postLoginSetupDone;
  }

  void _openIrsFromNotification(IrsNotificationTarget target) {
    if (!mounted) return;
    _entryCoordinator.handleIrsTarget(
      target: target,
      canNavigateNow: _canDeepLinkNow(),
      readRouter: () => ref.read(routerProvider),
      onSetIrsPendingTarget: (t) {
        ref.read(irsPendingNotificationTargetProvider.notifier).state = t;
      },
    );
  }

  void _openTargetRoute(String route) {
    if (!mounted) return;
    _entryCoordinator.handleTargetRoute(
      rawRoute: route,
      canNavigateNow: _canDeepLinkNow(),
      readRouter: () => ref.read(routerProvider),
    );
  }

  void _flushDeferredNavigation() {
    if (!mounted) return;
    _entryCoordinator.flushDeferred(
      canNavigateNow: () => mounted && _canDeepLinkNow(),
      readRouter: () => ref.read(routerProvider),
      onSetIrsPendingTarget: (t) {
        ref.read(irsPendingNotificationTargetProvider.notifier).state = t;
      },
      schedule: (action) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) action();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      },
    );
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    _routeSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final seedKey = ref.watch(themeSeedKeyProvider);
    final effectiveSeedColor = seedKey == 'dynamic'
        ? _dynamicSeedColor
        : ThemeSeedKeyNotifier.presets[seedKey];
    final appLocale = ref.watch(localeProvider);
    // 確保 IRS 背景自動偵測與上課提醒服務在 App 啟動後自動依設定恢復
    // 使用 ref.listen 避免背景監控每分鐘更新狀態時觸發整棵 MaterialApp.router 重建
    ref.listen<Object?>(irsBackgroundMonitorProvider, (_, __) {});
    ref.listen<ClassReminderState>(classReminderProvider, (_, __) {
      _flushDeferredNavigation();
    });

    // 冷啟動自動登入或初次設定完成後，自動跳轉至待處理的通知／桌面小工具目標頁；
    // 登出時主動清除尚未消費的延遲導航目標，避免換帳號後自動跳往舊帳號的通知頁。
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (previous?.isLoggedIn == true && !next.isLoggedIn) {
        _entryCoordinator.clear();
        ref.read(irsPendingNotificationTargetProvider.notifier).state = null;
        return;
      }
      _flushDeferredNavigation();
    });
    
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      
      // 路由
      routerConfig: router,
      
      // 主題（Android 12+ 自動捕捉系統桌布 Material You 動態色，否則使用 Pixel Google Blue）
      theme: AppTheme.light(seedColor: effectiveSeedColor),
      darkTheme: AppTheme.dark(seedColor: effectiveSeedColor),
      themeMode: themeMode,
      
      // 本地化 (i18n) — 明確指定 zh_Hant_TW 與 en_US，避免 Flutter 內建文字選取工具列回退為簡體中文
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
          countryCode: 'TW',
        ),
        Locale('en', 'US'),
      ],
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale?.languageCode == 'en') {
          return const Locale('en', 'US');
        }
        return const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
          countryCode: 'TW',
        );
      },
      locale: appLocale,
      
      // Builder 可在此包裹全域 Provider、錯誤邊界等
      builder: (context, child) {
        return ResponsiveLayout(
          child: MediaQuery(
            // 限制文字縮放倍率（兼顧無障礙大字體需求）
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(
                MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.5),
              ),
            ),
            child: AppScaffold(
              router: router,
              shouldSkipStartupUpdate: () =>
                  NotificationService.instance.hasExternalEntry ||
                  _entryCoordinator.hasDeferred,
              child: child!,
            ),
          ),
        );
      },
    );
  }
}