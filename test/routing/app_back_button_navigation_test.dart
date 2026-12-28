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
    testWidgets('首頁 push 子頁後點擊 AppBackButton 正常 pop 回首頁', (tester) async {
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

    testWidgets('多層 push 後點擊 AppBackButton 逐層 pop，而非直接跳回首頁', (tester) async {
      final router = _buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      await tester.tap(find.text('PUSH_SETTINGS'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      await tester.tap(find.text('PUSH_THEME'));
      await tester.pumpAndSettle();
      expect(find.text('THEME_PAGE'), findsOneWidget);

      // 第一層返回應回到設定頁
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      // 第二層返回回到首頁
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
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
  });
}

class _NoopNewsNotifier extends NewsNotifier {
  _NoopNewsNotifier(super.ref);

  @override
  Future<NewsItem?> fetchDetail(String newsId, {NewsItem? fallback}) async =>
      fallback;
}
