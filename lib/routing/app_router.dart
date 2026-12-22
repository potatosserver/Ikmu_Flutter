// 路由配置
// 使用 GoRouter 支援 Web 深層連結、重導向守衛

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/class_reminder_service.dart';
import '../../features/auth/pages/auto_login_welcome_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/welcome_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/calendar/pages/calendar_page.dart';
import '../../features/courses/pages/my_schedule_page.dart';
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

final ValueNotifier<String?> currentRootRouteNameNotifier = ValueNotifier<String?>(null);

MaterialPage<void> _materialPage(GoRouterState state, Widget child) =>
    MaterialPage<void>(
      key: state.pageKey,
      name: state.matchedLocation,
      child: child,
    );

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

class _RootNavigatorCoverObserver extends NavigatorObserver {
  void _sync(Route<dynamic>? topRoute) {
    rootNavigatorCoveredNotifier.value =
        topRoute != null && topRoute.settings.name == null;
    currentRootRouteNameNotifier.value = topRoute?.settings.name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _sync(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _sync(newRoute);
  }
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

  return GoRouter(
      initialLocation: RoutePaths.splash,
      refreshListenable: refreshNotifier,
      observers: [_RootNavigatorCoverObserver()],
      redirect: (context, state) {
        final auth = ref.read(authControllerProvider);
        final reminder = ref.read(classReminderProvider);
        final loc = state.matchedLocation;

        final isLoggedIn = auth.isLoggedIn;
        final isCheckingAutoLogin = auth.isCheckingAutoLogin;
        final isAuthRoute = loc == RoutePaths.login;
        final isSplashRoute = loc == RoutePaths.splash;
        final isWelcomeRoute = loc == RoutePaths.welcome;
        final isSetupRoute = loc == RoutePaths.postLoginSetup;

        // 1. 正在檢查或執行記住帳密自動登入 -> 留在動畫歡迎頁，不閃過登入表單
        if (isCheckingAutoLogin) {
          return isSplashRoute ? null : RoutePaths.splash;
        }

        // 2. 已登入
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
            if (isSetupRoute || loc == RoutePaths.permissions) {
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
      },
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
            return _materialPage(state, WelcomePage(fromSettings: fromSettings));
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

        // 主要功能頁面 (需登入，底部導航由外層 AppScaffold 固定提供)
        // 首頁
        GoRoute(
              path: RoutePaths.home,
              pageBuilder: (context, state) => _materialPage(state, const HomePage()),
            ),

            // 行事曆
            GoRoute(
              path: RoutePaths.calendar,
              pageBuilder: (context, state) => _materialPage(state, const CalendarPage()),
            ),

            // 成績查詢
            GoRoute(
              path: RoutePaths.grades,
              pageBuilder: (context, state) => _materialPage(state, const WacGradesPage()),
            ),

            // 校園信箱
            GoRoute(
              path: RoutePaths.mail,
              pageBuilder: (context, state) => _materialPage(state, const MailInboxPage()),
            ),

            // 課務
            GoRoute(
              path: RoutePaths.schedule,
              pageBuilder: (context, state) => _materialPage(state, const MySchedulePage()),
            ),

            // IRS 答題系統
            GoRoute(
              path: RoutePaths.irs,
              pageBuilder: (context, state) => _materialPage(state, const IrsListPage()),
            ),
            GoRoute(
              path: RoutePaths.irsHistory,
              pageBuilder: (context, state) => _materialPage(state, const IrsHistoryPage()),
            ),
            GoRoute(
              path: '${RoutePaths.irs}/detail',
              pageBuilder: (context, state) => _materialPage(state, const IrsDetailPage()),
            ),

            // 校園資訊
            GoRoute(
              path: RoutePaths.news,
              pageBuilder: (context, state) => _materialPage(state, const NewsPage()),
            ),
            GoRoute(
              path: RoutePaths.newsDetail,
              pageBuilder: (context, state) {
                final newsId = state.pathParameters['newsId'] ?? '';
                final initialItem =
                    state.extra is NewsItem ? state.extra as NewsItem : null;
                return _materialPage(state, NewsDetailPage(newsId: newsId, initialItem: initialItem));
              },
            ),
            // 常用網站（內建瀏覽器）
            GoRoute(
              path: RoutePaths.campusLinks,
              pageBuilder: (context, state) => _materialPage(state, const CampusLinksPage()),
            ),

            // 設定
            GoRoute(
              path: RoutePaths.settings,
              pageBuilder: (context, state) => _materialPage(state, const SettingsPage()),
            ),

      // 全螢幕 QR Code 掃描點名頁
      GoRoute(
        path: RoutePaths.qrScanner,
        pageBuilder: (context, state) => _materialPage(state, const QrScannerPage()),
      ),

      // 全螢幕權限授權引導頁（搬移自 YouBike-Flutter 設計）
      GoRoute(
        path: RoutePaths.permissions,
        pageBuilder: (context, state) {
          final step = state.uri.queryParameters['step'];
          final initialType = step == 'battery'
              ? AppPermissionType.batteryOptimization
              : AppPermissionType.notification;
          return _materialPage(state, PermissionHandlerPage(
            initialType: initialType,
            returnToPrevious: true,
          ));
        },
      ),

      // IRS 背景自動偵測設定頁
      GoRoute(
        path: RoutePaths.irsAutoDetect,
        pageBuilder: (context, state) => _materialPage(state, const IrsAutoDetectSettingsPage()),
      ),

      // 主題與語言選擇頁（YouBike-Flutter 風格）
      GoRoute(
        path: RoutePaths.settingsTheme,
        pageBuilder: (context, state) => _materialPage(state, const ThemeSelectionPage()),
      ),
      GoRoute(
        path: RoutePaths.settingsLanguage,
        pageBuilder: (context, state) => _materialPage(state, const LanguageSelectionPage()),
      ),
      GoRoute(
        path: RoutePaths.settingsClassReminders,
        pageBuilder: (context, state) => _materialPage(state, const ClassReminderSettingsPage()),
      ),
    ],
    errorBuilder: (context, state) => _ErrorPage(error: state.error.toString()),
  );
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