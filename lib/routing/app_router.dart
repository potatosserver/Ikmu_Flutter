// 路由配置
// 使用 GoRouter 管理宣告式 push 導覽、深層連結與登入重導向守衛

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/class_reminder_service.dart';
import '../../features/auth/pages/auto_login_welcome_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/welcome_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/calendar/pages/calendar_page.dart';
import '../../features/courses/pages/my_schedule_page.dart';
import '../../features/courses/pages/teaching_evaluation_page.dart';
import '../../features/courses/pages/wac_grades_page.dart';
import '../../features/campus_info/pages/campus_links_page.dart';
import '../../features/campus_info/pages/qr_scanner_page.dart';
import '../../features/campus_info/pages/news_detail_page.dart';
import '../../features/campus_info/pages/news_page.dart';
import '../../features/irs/pages/irs_auto_detect_settings_page.dart';
import '../../features/irs/pages/irs_detail_page.dart';
import '../../features/irs/pages/irs_history_page.dart';
import '../../features/irs/pages/irs_list_page.dart' show IrsListPage;
import '../../features/mail/pages/mail_inbox_page.dart';
import '../../features/settings/pages/class_reminder_settings_page.dart';
import '../../features/settings/pages/language_selection_page.dart';
import '../../features/settings/pages/permission_handler_page.dart';
import '../../features/settings/pages/post_login_setup_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/settings/pages/theme_selection_page.dart';
import '../../shared/widgets/app_back_button.dart';

MaterialPage<void> _materialPage(
  GoRouterState state,
  Widget child, {
  bool fallbackToHomeOnBack = false,
}) =>
    MaterialPage<void>(
      key: state.pageKey,
      name: state.matchedLocation,
      child: fallbackToHomeOnBack ? RouteHomeBackScope(child: child) : child,
    );

class _RouterRefreshNotifier extends ChangeNotifier {
  bool _disposed = false;
  bool _scheduled = false;

  void trigger() {
    if (_disposed) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      if (_scheduled) return;
      _scheduled = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _scheduled = false;
        if (!_disposed) {
          notifyListeners();
        }
      });
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// 依目前認證狀態與初次設定進度決定 GoRouter 重導目標
String? resolveAuthRedirect({
  required AuthState auth,
  required ClassReminderState reminder,
  required String location,
}) {
  final isLoggedIn = auth.isLoggedIn;
  final isCheckingAutoLogin = auth.isCheckingAutoLogin;
  final isAuthRoute = location == RoutePaths.login;
  final isSplashRoute = location.isEmpty ||
      location == RoutePaths.splash ||
      location == '/index.html';
  final isWelcomeRoute = location == RoutePaths.welcome;
  final isSetupRoute = location == RoutePaths.postLoginSetup;

  // 1. 正在檢查或執行記住帳密自動登入（尚未登入也未進入離線模式）-> 留在動畫歡迎頁，不閃過登入表單
  if (isCheckingAutoLogin && !isLoggedIn) {
    return isSplashRoute ? null : RoutePaths.splash;
  }

  // 2. 已登入（含正式登入與離線繞過模式；背景升級為正式登入時維持在目前頁面不打斷）
  if (isLoggedIn) {
    if (!reminder.loaded) {
      return isSplashRoute ? null : RoutePaths.splash;
    }
    // 允許從設定頁手動開啟查看歡迎頁
    if (isWelcomeRoute) {
      return null;
    }
    // 尚未完成或略過初次設定引導 -> 導向一站式設定引導頁
    if (!reminder.postLoginSetupDone) {
      if (isSetupRoute || location == RoutePaths.permissions) {
        return null;
      }
      return RoutePaths.postLoginSetup;
    }
    if (isAuthRoute || isSplashRoute || isSetupRoute) {
      return RoutePaths.home;
    }
    return null;
  }

  // 3. 未登入：首次開啟先顯示歡迎頁，看過後再進登入頁
  if (!reminder.loaded) {
    return isSplashRoute ? null : RoutePaths.splash;
  }
  if (!reminder.hasSeenWelcome) {
    return isWelcomeRoute ? null : RoutePaths.welcome;
  }
  if (isAuthRoute || isWelcomeRoute) {
    return null;
  }
  return RoutePaths.login;
}

/// 路由 Provider
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  // 初始化並監聽登入狀態與登入後初次設定狀態
  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (previous?.isLoggedIn != next.isLoggedIn ||
        previous?.isCheckingAutoLogin != next.isCheckingAutoLogin) {
      refreshNotifier.trigger();
    }
  });

  ref.listen<ClassReminderState>(classReminderProvider, (previous, next) {
    if (previous?.loaded != next.loaded ||
        previous?.hasSeenWelcome != next.hasSeenWelcome ||
        previous?.postLoginSetupDone != next.postLoginSetupDone) {
      refreshNotifier.trigger();
    }
  });

  // 確保啟動時即開始讀取設定旗標
  ref.read(classReminderProvider);
  ref.read(examSuiteEnabledProvider);

  final router = GoRouter(
      initialLocation: RoutePaths.splash,
      refreshListenable: refreshNotifier,
      redirect: (context, state) => resolveAuthRedirect(
        auth: ref.read(authControllerProvider),
        reminder: ref.read(classReminderProvider),
        location: state.matchedLocation,
      ),
      routes: [
        // 啟動頁 / 自動登入動畫歡迎頁
        GoRoute(
          path: RoutePaths.splash,
          pageBuilder: (context, state) => _materialPage(state, const AutoLoginWelcomePage()),
        ),

        // 歡迎頁（首次啟動或從設定頁手動查看）
        GoRoute(
          path: RoutePaths.welcome,
          pageBuilder: (context, state) {
            final fromSettings = state.uri.queryParameters['from'] == 'settings';
            return _materialPage(
              state,
              WelcomePage(fromSettings: fromSettings),
              fallbackToHomeOnBack: fromSettings,
            );
          },
        ),

        // 登入頁
        GoRoute(
          path: RoutePaths.login,
          pageBuilder: (context, state) => _materialPage(state, const LoginPage()),
        ),

        // 登入後初次設定引導頁（權限、上課提醒、IRS 監控與課程選擇）
        GoRoute(
          path: RoutePaths.postLoginSetup,
          pageBuilder: (context, state) => _materialPage(state, const PostLoginSetupPage()),
        ),

        // 主要功能頁面（需登入，由首頁以 push 導覽進入，子頁統一使用 AppBackButton 返回）
        // 首頁
        GoRoute(
              path: RoutePaths.home,
              pageBuilder: (context, state) => _materialPage(state, const HomePage()),
            ),

            // 行事曆
            GoRoute(
              path: RoutePaths.calendar,
              pageBuilder: (context, state) => _materialPage(
                state,
                const CalendarPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // 成績查詢
            GoRoute(
              path: RoutePaths.grades,
              pageBuilder: (context, state) => _materialPage(
                state,
                const WacGradesPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // 教學評量（由頁面自身 PopScope 統一處理 WebView 上一頁、pop 與冷啟動回首頁）
            GoRoute(
              path: RoutePaths.evaluation,
              pageBuilder: (context, state) => _materialPage(
                state,
                const TeachingEvaluationPage(),
              ),
            ),

            // 校園信箱
            GoRoute(
              path: RoutePaths.mail,
              pageBuilder: (context, state) => _materialPage(
                state,
                const MailInboxPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // 課務
            GoRoute(
              path: RoutePaths.schedule,
              pageBuilder: (context, state) => _materialPage(
                state,
                const MySchedulePage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // IRS 答題系統
            GoRoute(
              path: RoutePaths.irs,
              pageBuilder: (context, state) => _materialPage(
                state,
                const IrsListPage(),
                fallbackToHomeOnBack: true,
              ),
            ),
            GoRoute(
              path: RoutePaths.irsHistory,
              pageBuilder: (context, state) => _materialPage(
                state,
                const IrsHistoryPage(),
                fallbackToHomeOnBack: true,
              ),
            ),
            GoRoute(
              path: '${RoutePaths.irs}/detail',
              pageBuilder: (context, state) => _materialPage(
                state,
                const IrsDetailPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // 校園資訊
            GoRoute(
              path: RoutePaths.news,
              pageBuilder: (context, state) => _materialPage(
                state,
                const NewsPage(),
                fallbackToHomeOnBack: true,
              ),
            ),
            GoRoute(
              path: RoutePaths.newsDetail,
              pageBuilder: (context, state) {
                final newsId = state.pathParameters['newsId'] ?? '';
                final initialItem =
                    state.extra is NewsItem ? state.extra as NewsItem : null;
                return _materialPage(
                  state,
                  NewsDetailPage(newsId: newsId, initialItem: initialItem),
                  fallbackToHomeOnBack: true,
                );
              },
            ),
            // 常用網站（內建瀏覽器）
            GoRoute(
              path: RoutePaths.campusLinks,
              pageBuilder: (context, state) => _materialPage(
                state,
                const CampusLinksPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

            // 設定
            GoRoute(
              path: RoutePaths.settings,
              pageBuilder: (context, state) => _materialPage(
                state,
                const SettingsPage(),
                fallbackToHomeOnBack: true,
              ),
            ),

      // 全螢幕 QR Code 掃描點名頁
      GoRoute(
        path: RoutePaths.qrScanner,
        pageBuilder: (context, state) => _materialPage(
          state,
          const QrScannerPage(),
          fallbackToHomeOnBack: true,
        ),
      ),

      // 全螢幕權限授權引導頁（搬移自 YouBike-Flutter 設計）
      GoRoute(
        path: RoutePaths.permissions,
        pageBuilder: (context, state) {
          final step = state.uri.queryParameters['step'];
          final initialType = step == 'battery'
              ? AppPermissionType.batteryOptimization
              : AppPermissionType.notification;
          return _materialPage(
            state,
            PermissionHandlerPage(
              initialType: initialType,
              returnToPrevious: true,
            ),
            fallbackToHomeOnBack: true,
          );
        },
      ),

      // IRS 背景自動偵測設定頁
      GoRoute(
        path: RoutePaths.irsAutoDetect,
        pageBuilder: (context, state) => _materialPage(
          state,
          const IrsAutoDetectSettingsPage(),
          fallbackToHomeOnBack: true,
        ),
      ),

      // 主題與語言選擇頁（YouBike-Flutter 風格）
      GoRoute(
        path: RoutePaths.settingsTheme,
        pageBuilder: (context, state) => _materialPage(
          state,
          const ThemeSelectionPage(),
          fallbackToHomeOnBack: true,
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsLanguage,
        pageBuilder: (context, state) => _materialPage(
          state,
          const LanguageSelectionPage(),
          fallbackToHomeOnBack: true,
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsClassReminders,
        pageBuilder: (context, state) => _materialPage(
          state,
          const ClassReminderSettingsPage(),
          fallbackToHomeOnBack: true,
        ),
      ),
    ],
    errorBuilder: (context, state) => _ErrorPage(error: state.error.toString()),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// 錯誤頁
class _ErrorPage extends StatelessWidget {

  const _ErrorPage({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context).routeLoadFailed,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go(RoutePaths.home),
                icon: const Icon(Icons.home_outlined),
                label: Text(AppLocalizations.of(context).routeBackHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}