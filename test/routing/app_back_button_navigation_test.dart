import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/campus_info/pages/news_detail_page.dart';
import 'package:ikmu_flutter/features/campus_info/providers/news_providers.dart';
import 'package:ikmu_flutter/features/irs/pages/irs_auto_detect_settings_page.dart';
import 'package:ikmu_flutter/features/irs/pages/irs_history_page.dart';
import 'package:ikmu_flutter/shared/widgets/app_back_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildTestRouter({String initialLocation = RoutePaths.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => Scaffold(
          body: Column(
            children: <Widget>[
              const Text('HOME_PAGE'),
              ElevatedButton(
                onPressed: () => context.push(RoutePaths.schedule),
                child: const Text('PUSH_SCHEDULE'),
              ),
              ElevatedButton(
                onPressed: () => context.push(RoutePaths.settings),
                child: const Text('PUSH_SETTINGS'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.schedule,
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: const Text('SCHEDULE_PAGE'),
          ),
          body: const Text('SCHEDULE_BODY'),
        ),
      ),
      GoRoute(
        path: RoutePaths.settings,
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: const Text('SETTINGS_PAGE'),
          ),
          body: ElevatedButton(
            onPressed: () => context.push(RoutePaths.settingsTheme),
            child: const Text('PUSH_THEME'),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.settingsTheme,
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: const Text('THEME_PAGE'),
          ),
          body: const Text('THEME_BODY'),
        ),
      ),
    ],
  );
}

void main() {
  group('AppBackButton 與 GoRouter 返回導覽', () {
    testWidgets('首頁 push 子頁後點擊 AppBackButton 導回首頁', (tester) async {
      final router = _buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      expect(find.text('HOME_PAGE'), findsOneWidget);

      await tester.tap(find.text('PUSH_SCHEDULE'));
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('多層 push 後點擊 AppBackButton 直接導回首頁，不回上一層', (tester) async {
      final router = _buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      await tester.tap(find.text('PUSH_SETTINGS'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      await tester.tap(find.text('PUSH_THEME'));
      await tester.pumpAndSettle();
      expect(find.text('THEME_PAGE'), findsOneWidget);

      // 點擊左上角 AppBackButton 應直接回到首頁
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
      expect(find.text('SETTINGS_PAGE'), findsNothing);
    });

    testWidgets('冷啟動直接 go 至子頁（無法 pop）時點擊 AppBackButton 導回首頁',
        (tester) async {
      final router = _buildTestRouter(initialLocation: RoutePaths.schedule);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('GoRouter 子頁上再 push 命令式 MaterialPageRoute 後點擊 AppBackButton 清除並回首頁',
        (tester) async {
      final router = _buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('PUSH_SETTINGS'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      final ctx = tester.element(find.text('SETTINGS_PAGE'));
      Navigator.of(ctx, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('IMPERATIVE_WEBVIEW'),
            ),
            body: const Text('IMPERATIVE_BODY'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('IMPERATIVE_WEBVIEW'), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
      expect(find.text('IMPERATIVE_WEBVIEW'), findsNothing);
      expect(find.text('SETTINGS_PAGE'), findsNothing);
    });

    testWidgets('GoRouter 子頁上再 push 命令式 MaterialPageRoute 後觸發系統返回應逐層 pop',
        (tester) async {
      final router = _buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('PUSH_SETTINGS'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      final ctx = tester.element(find.text('SETTINGS_PAGE'));
      Navigator.of(ctx, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('IMPERATIVE_WEBVIEW'),
            ),
            body: const Text('IMPERATIVE_BODY'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('IMPERATIVE_WEBVIEW'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);
      expect(find.text('IMPERATIVE_WEBVIEW'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets(
        '#14 白名單子頁（irs/auto-detect、irs/history、news 詳情）AppBar 皆使用 AppBackButton',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final container = ProviderContainer(
        overrides: [
          newsProvider.overrideWith(_NoopNewsNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      container.listen<AuthState>(authControllerProvider, (_, __) {});
      container.read(authControllerProvider.notifier).setAuthState(
            isLoggedIn: true,
            token: ReviewDemoAccount.demoToken,
            userId: ReviewDemoAccount.userId,
            password: ReviewDemoAccount.password,
            userProfile: ReviewDemoAccount.demoProfile,
          );

      Future<void> verifyPageHasAppBackButton(Widget page) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('zh', 'TW'),
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: page,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(AppBackButton), findsOneWidget);
      }

      await verifyPageHasAppBackButton(const IrsAutoDetectSettingsPage());
      await verifyPageHasAppBackButton(const IrsHistoryPage());
      await verifyPageHasAppBackButton(
        const NewsDetailPage(
          newsId: 'local_1',
          initialItem: NewsItem(
            id: 'local_1',
            title: '測試公告',
            publishDate: '2026-12-28',
          ),
        ),
      );
    });

    testWidgets('RouteHomeBackScope 不會攔截或覆蓋內層 PopScope(canPop: false) 的返回處理',
        (tester) async {
      var innerHistory = 2;
      final router = GoRouter(
        initialLocation: RoutePaths.home,
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => Scaffold(
              body: ElevatedButton(
                onPressed: () => context.push(RoutePaths.schedule),
                child: const Text('PUSH_INNER'),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.schedule,
            builder: (context, state) => RouteHomeBackScope(
              child: StatefulBuilder(
                builder: (context, setState) => PopScope(
                  canPop: innerHistory <= 1,
                  onPopInvokedWithResult: (didPop, _) {
                    if (didPop) return;
                    if (innerHistory > 1) {
                      setState(() => innerHistory--);
                    }
                  },
                  child: Scaffold(
                    body: Text('INNER_HISTORY_$innerHistory'),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('PUSH_INNER'));
      await tester.pumpAndSettle();
      expect(find.text('INNER_HISTORY_2'), findsOneWidget);

      // 第一次系統返回應由內層 PopScope 消費，外層 RouteHomeBackScope 不可搶先 pop
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('INNER_HISTORY_1'), findsOneWidget);
      expect(find.text('PUSH_INNER'), findsNothing);

      // 第二次系統返回內層放行，正常 pop 回首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('PUSH_INNER'), findsOneWidget);
    });

    testWidgets('多層 go_router push 堆疊系統返回逐層 pop，左上角 AppBackButton 直回首頁',
        (tester) async {
      final router = GoRouter(
        initialLocation: RoutePaths.home,
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => Scaffold(
              body: ElevatedButton(
                onPressed: () => context.push(RoutePaths.schedule),
                child: const Text('HOME_PAGE'),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.schedule,
            builder: (context, state) => RouteHomeBackScope(
              child: Scaffold(
                appBar: AppBar(leading: const AppBackButton()),
                body: ElevatedButton(
                  onPressed: () => context.push(RoutePaths.settings),
                  child: const Text('SCHEDULE_PAGE'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.settings,
            builder: (context, state) => RouteHomeBackScope(
              child: Scaffold(
                appBar: AppBar(leading: const AppBackButton()),
                body: ElevatedButton(
                  onPressed: () => context.push(RoutePaths.settingsTheme),
                  child: const Text('SETTINGS_PAGE'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.settingsTheme,
            builder: (context, state) => RouteHomeBackScope(
              child: Scaffold(
                appBar: AppBar(leading: const AppBackButton()),
                body: const Text('THEME_PAGE'),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('HOME_PAGE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SCHEDULE_PAGE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SETTINGS_PAGE'));
      await tester.pumpAndSettle();
      expect(find.text('THEME_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);

      // 再次多層 push，左上角 AppBackButton 應直接回到首頁
      await tester.tap(find.text('HOME_PAGE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SCHEDULE_PAGE'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('go() 單頁落點與混合 push 堆疊：先 pop 子頁，無法 pop 時回首頁',
        (tester) async {
      final router = GoRouter(
        initialLocation: RoutePaths.home,
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) =>
                const Scaffold(body: Text('HOME_PAGE')),
          ),
          GoRoute(
            path: RoutePaths.schedule,
            builder: (context, state) => RouteHomeBackScope(
              child: Scaffold(
                body: ElevatedButton(
                  onPressed: () => context.push(RoutePaths.settings),
                  child: const Text('SCHEDULE_PAGE'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.settings,
            builder: (context, state) => RouteHomeBackScope(
              child: const Scaffold(body: Text('SETTINGS_PAGE')),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      router.go(RoutePaths.schedule);
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      await tester.tap(find.text('SCHEDULE_PAGE'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      // 第一次返回先 pop 回 /schedule
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 第二次返回因 /schedule 為 go() 單頁落點無法 pop，由冷啟動保護導回 /home
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
  });
}

class _NoopNewsNotifier extends NewsNotifier {
  _NoopNewsNotifier(super.ref);

  @override
  Future<NewsItem?> fetchDetail(String newsId, {NewsItem? fallback}) async =>
      fallback;
}
