import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core/auth/auth_controller.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/core/services/class_reminder_service.dart';
import 'package:ikmu_flutter/core/services/notification_service.dart';
import 'package:ikmu_flutter/features/auth/pages/auto_login_welcome_page.dart';
import 'package:ikmu_flutter/routing/app_router.dart';
import 'package:ikmu_flutter/routing/entry_navigation.dart';
import 'package:ikmu_flutter/routing/route_paths.dart';
import 'package:ikmu_flutter/shared/widgets/app_back_button.dart';

class _ControlledAuthController extends AuthController {
  _ControlledAuthController(this._initial);
  final AuthState _initial;

  @override
  AuthState build() => _initial;

  void setStateForTest(AuthState next) => state = next;
}

class _StaticReminderNotifier extends ClassReminderNotifier {
  _StaticReminderNotifier(this._initial);
  final ClassReminderState _initial;

  @override
  ClassReminderState build() => _initial;
}

GoRouter _buildGuardedRouter({
  String initialLocation = RoutePaths.home,
  ValueNotifier<bool>? isLoggedIn,
  ValueNotifier<bool>? setupDone,
  VoidCallback? onHomeBack,
}) {
  final refresh = Listenable.merge(<Listenable>[
    if (isLoggedIn != null) isLoggedIn,
    if (setupDone != null) setupDone,
  ]);

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      if (isLoggedIn == null || setupDone == null) return null;
      final loc = state.matchedLocation;
      if (!isLoggedIn.value) {
        return loc == RoutePaths.login ? null : RoutePaths.login;
      }
      if (!setupDone.value) {
        return loc == RoutePaths.postLoginSetup
            ? null
            : RoutePaths.postLoginSetup;
      }
      if (loc == RoutePaths.splash ||
          loc == RoutePaths.login ||
          loc == RoutePaths.postLoginSetup) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const Scaffold(body: Text('SPLASH_PAGE')),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const Scaffold(body: Text('LOGIN_PAGE')),
      ),
      GoRoute(
        path: RoutePaths.postLoginSetup,
        builder: (context, state) => const Scaffold(body: Text('SETUP_PAGE')),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) onHomeBack?.call();
          },
          child: Scaffold(
            body: Column(
              children: <Widget>[
                const Text('HOME_PAGE'),
                ElevatedButton(
                  onPressed: () => context.push(RoutePaths.schedule),
                  child: const Text('PUSH_SCHEDULE'),
                ),
                ElevatedButton(
                  onPressed: () => context.push(RoutePaths.news),
                  child: const Text('PUSH_NEWS'),
                ),
                ElevatedButton(
                  onPressed: () => context.push(RoutePaths.settings),
                  child: const Text('PUSH_SETTINGS'),
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.schedule,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('SCHEDULE_PAGE'),
            ),
            body: const Text('SCHEDULE_BODY'),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.irs,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('IRS_PAGE'),
            ),
            body: const Text('IRS_BODY'),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.mail,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
            drawer: const Drawer(child: Text('MAIL_DRAWER')),
            body: Builder(
              builder: (ctx) => Column(
                children: <Widget>[
                  const Text('MAIL_PAGE'),
                  ElevatedButton(
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                    child: const Text('OPEN_DRAWER'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.news,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('NEWS_PAGE'),
            ),
            body: const Text('NEWS_BODY'),
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.settings,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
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
      ),
      GoRoute(
        path: RoutePaths.settingsTheme,
        builder: (context, state) => RouteHomeBackScope(
          child: Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('THEME_PAGE'),
            ),
            body: const Text('THEME_BODY'),
          ),
        ),
      ),
    ],
  );
}

void main() {
  group('外部入口路由白名單驗證', () {
    test('允許合法的靜態路由與新聞詳情路徑並正規化尾端斜線', () {
      expect(normalizeEntryRoute('/schedule'), RoutePaths.schedule);
      expect(normalizeEntryRoute(' /irs/ '), RoutePaths.irs);
      expect(normalizeEntryRoute('/grades'), RoutePaths.grades);
      expect(normalizeEntryRoute('/links'), RoutePaths.campusLinks);
      expect(normalizeEntryRoute('/mail'), RoutePaths.mail);
      expect(normalizeEntryRoute('/news/20260401'), '/news/20260401');
      expect(isAllowedEntryRoute('/settings/class-reminders'), isTrue);
    });

    test('拒絕非白名單、過時路徑、認證流程頁與惡意路徑', () {
      expect(normalizeEntryRoute(null), isNull);
      expect(normalizeEntryRoute(''), isNull);
      expect(normalizeEntryRoute('/'), isNull);
      expect(normalizeEntryRoute('/login'), isNull);
      expect(normalizeEntryRoute('/welcome'), isNull);
      expect(normalizeEntryRoute('/post-login-setup'), isNull);
      expect(normalizeEntryRoute('/permissions'), isNull);
      expect(normalizeEntryRoute('/scores'), isNull);
      expect(normalizeEntryRoute('/campus-links'), isNull);
      expect(normalizeEntryRoute('/irs/detail'), isNull);
      expect(normalizeEntryRoute('/schedule/../login'), isNull);
      expect(normalizeEntryRoute('https://evil.example/schedule'), isNull);
      expect(normalizeEntryRoute('/schedule?redirect=/login'), isNull);
      expect(normalizeEntryRoute('/news//'), isNull);
      expect(normalizeEntryRoute('/news/a/b'), isNull);
    });

    test('extractFcmEntryData 支援路由、IRS payload 並過濾非法值', () {
      final fromRoute = extractFcmEntryData(<String, dynamic>{
        'route': '/schedule',
      });
      expect(fromRoute.route, RoutePaths.schedule);
      expect(fromRoute.irsTarget, isNull);

      final fromTargetRoute = extractFcmEntryData(<String, dynamic>{
        'target_route': '/news/42',
      });
      expect(fromTargetRoute.route, '/news/42');

      final fromIrs = extractFcmEntryData(<String, dynamic>{
        'classId': 'C101',
        'teacherNo': 'T009',
        'className': '解剖學',
      });
      expect(fromIrs.irsTarget, isNotNull);
      expect(fromIrs.irsTarget!.classId, 'C101');
      expect(fromIrs.irsTarget!.teacherNo, 'T009');

      final invalid = extractFcmEntryData(<String, dynamic>{
        'route': '/login',
      });
      expect(invalid.isEmpty, isTrue);
    });
  });

  group('系統返回鍵／手勢保護（RouteHomeBackScope）', () {
    testWidgets('冷啟動落點於 /schedule（無法 pop）時按系統返回回首頁，不退出 App',
        (tester) async {
      var homeBackCount = 0;
      final router = _buildGuardedRouter(
        initialLocation: RoutePaths.schedule,
        onHomeBack: () => homeBackCount++,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
      expect(homeBackCount, 0);

      // 回到首頁後再按系統返回，由首頁自身返回處理（退出確認）接手
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(homeBackCount, 1);
    });

    testWidgets('冷啟動落點於 /irs 時按系統返回回首頁', (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.irs);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('IRS_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('冷啟動落點於無 AppBar 返回鍵的 /mail，開 Drawer 時先關 Drawer 再回首頁',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.mail);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      await tester.tap(find.text('OPEN_DRAWER'));
      await tester.pumpAndSettle();
      expect(find.text('MAIL_DRAWER'), findsOneWidget);

      // 第一次系統返回應關閉 Drawer，而非直接跳回首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('MAIL_DRAWER'), findsNothing);
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      // 第二次系統返回才導回首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('從首頁正常多層 push 後按系統返回逐層 pop，行為不變', (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('PUSH_SETTINGS'));
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      await tester.tap(find.text('PUSH_THEME'));
      await tester.pumpAndSettle();
      expect(find.text('THEME_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SETTINGS_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
  });

  group('熱啟動與冷啟動統一入口導航（navigateToEntryRoute）', () {
    testWidgets('熱啟動已在目標頁 /schedule 時不重複導航，按一次返回即回首頁',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('PUSH_SCHEDULE'));
      await tester.pumpAndSettle();
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 重複觸發同目標路由應被忽略
      final navigated = navigateToEntryRoute(router, RoutePaths.schedule);
      await tester.pumpAndSettle();
      expect(navigated, isFalse);
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 只按一次系統返回就應回到首頁，證明沒有重複堆疊兩層課表頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('熱啟動正在看 /news 時點課表小工具不清空堆疊，返回先回 /news 再回首頁',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('PUSH_NEWS'));
      await tester.pumpAndSettle();
      expect(find.text('NEWS_PAGE'), findsOneWidget);

      final navigated = navigateToEntryRoute(router, RoutePaths.schedule);
      await tester.pumpAndSettle();
      expect(navigated, isTrue);
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 按系統返回先回到原本正在看的新聞頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('NEWS_PAGE'), findsOneWidget);

      // 再按系統返回回到首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('冷啟動尚在啟動頁時導航至 /schedule 會先建立首頁底層再 push 目標頁',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.splash);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('SPLASH_PAGE'), findsOneWidget);

      final navigated = navigateToEntryRoute(router, RoutePaths.schedule);
      await tester.pumpAndSettle();
      expect(navigated, isTrue);
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 目標頁底下已有首頁，按返回直接 pop 回首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('桌面圖示冷啟動進入 /mail 會建立首頁底層，按返回回到首頁',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.splash);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('SPLASH_PAGE'), findsOneWidget);

      final navigated = navigateToEntryRoute(router, RoutePaths.mail);
      await tester.pumpAndSettle();
      expect(navigated, isTrue);
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('熱啟動已在 /mail 或正在看 /news 時點桌面圖示不洗堆疊且不重複導航',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      // 正在看 /news 時點高醫 Mail 圖示 -> push /mail，保留 /news 堆疊
      await tester.tap(find.text('PUSH_NEWS'));
      await tester.pumpAndSettle();
      expect(find.text('NEWS_PAGE'), findsOneWidget);

      expect(navigateToEntryRoute(router, RoutePaths.mail), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      // 已在 /mail 時重複點高醫 Mail 圖示 -> 不重複導航
      expect(navigateToEntryRoute(router, RoutePaths.mail), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      // 返回先回 /news，再回首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('NEWS_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
  });

  group('未登入與初次設定延遲導航（EntryNavigationCoordinator）', () {
    testWidgets('未登入時點高醫 Mail 桌面圖示延遲導航，登入與設定完成後直達信箱且返回回首頁',
        (tester) async {
      final isLoggedIn = ValueNotifier<bool>(false);
      final setupDone = ValueNotifier<bool>(false);
      addTearDown(isLoggedIn.dispose);
      addTearDown(setupDone.dispose);

      final router = _buildGuardedRouter(
        initialLocation: RoutePaths.splash,
        isLoggedIn: isLoggedIn,
        setupDone: setupDone,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_PAGE'), findsOneWidget);

      final coordinator = EntryNavigationCoordinator();
      bool canDeepLinkNow() => isLoggedIn.value && setupDone.value;

      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.mail,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
      );
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_PAGE'), findsOneWidget);
      expect(coordinator.deferredRoute, RoutePaths.mail);

      isLoggedIn.value = true;
      setupDone.value = true;
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);

      final flushed = coordinator.flushDeferred(
        canNavigateNow: canDeepLinkNow,
        readRouter: () => router,
        onSetIrsPendingTarget: (_) {},
      );
      await tester.pumpAndSettle();
      expect(flushed, isTrue);
      expect(find.text('MAIL_PAGE'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
    testWidgets('未登入時點小工具不繞過守衛，待登入與初次設定完成後自動導航至目標頁且可返回首頁',
        (tester) async {
      final isLoggedIn = ValueNotifier<bool>(false);
      final setupDone = ValueNotifier<bool>(false);
      addTearDown(isLoggedIn.dispose);
      addTearDown(setupDone.dispose);

      final router = _buildGuardedRouter(
        initialLocation: RoutePaths.splash,
        isLoggedIn: isLoggedIn,
        setupDone: setupDone,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_PAGE'), findsOneWidget);

      final coordinator = EntryNavigationCoordinator();
      bool canDeepLinkNow() => isLoggedIn.value && setupDone.value;

      // 1. 未登入點擊課表小工具 -> 暫存，不繞過登入頁
      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.schedule,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
      );
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_PAGE'), findsOneWidget);
      expect(coordinator.deferredRoute, RoutePaths.schedule);

      // 2. 登入成功但尚未完成初次設定 -> 留在設定引導頁，不繞過守衛
      isLoggedIn.value = true;
      await tester.pumpAndSettle();
      expect(find.text('SETUP_PAGE'), findsOneWidget);
      final flushedTooEarly = coordinator.flushDeferred(
        canNavigateNow: canDeepLinkNow,
        readRouter: () => router,
        onSetIrsPendingTarget: (_) {},
      );
      expect(flushedTooEarly, isFalse);
      expect(find.text('SETUP_PAGE'), findsOneWidget);
      expect(coordinator.deferredRoute, RoutePaths.schedule);

      // 3. 完成初次設定 -> 補發導航至 /schedule
      setupDone.value = true;
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);

      final flushed = coordinator.flushDeferred(
        canNavigateNow: canDeepLinkNow,
        readRouter: () => router,
        onSetIrsPendingTarget: (_) {},
      );
      await tester.pumpAndSettle();
      expect(flushed, isTrue);
      expect(coordinator.hasDeferred, isFalse);
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

      // 4. 在延遲導航落點按系統返回 -> 回到首頁
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('未完成設定時點 IRS 通知先暫存不提前寫入，且最新入口會覆蓋舊延遲入口',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final coordinator = EntryNavigationCoordinator();
      IrsNotificationTarget? deliveredTarget;
      var ready = false;

      const irsTarget = IrsNotificationTarget(
        classId: 'C202',
        teacherNo: 'T010',
        className: '生理學',
      );

      // 先收到 IRS 通知（未就緒）
      coordinator.handleIrsTarget(
        target: irsTarget,
        canNavigateNow: ready,
        readRouter: () => router,
        onSetIrsPendingTarget: (t) => deliveredTarget = t,
      );
      expect(deliveredTarget, isNull);
      expect(coordinator.deferredIrsTarget, irsTarget);

      // 收到非法路由應被拒且不覆蓋原本合法延遲目標
      final acceptedInvalid = coordinator.handleTargetRoute(
        rawRoute: '/scores',
        canNavigateNow: ready,
        readRouter: () => router,
      );
      expect(acceptedInvalid, isFalse);
      expect(coordinator.deferredIrsTarget, irsTarget);

      // 接著收到較新的合法路由 /schedule -> 覆蓋舊延遲目標
      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.schedule,
        canNavigateNow: ready,
        readRouter: () => router,
      );
      expect(coordinator.deferredIrsTarget, isNull);
      expect(coordinator.deferredRoute, RoutePaths.schedule);

      // 就緒後只導航至最新入口 /schedule
      ready = true;
      coordinator.flushDeferred(
        canNavigateNow: () => ready,
        readRouter: () => router,
        onSetIrsPendingTarget: (t) => deliveredTarget = t,
      );
      await tester.pumpAndSettle();
      expect(deliveredTarget, isNull);
      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);
    });

    testWidgets('熱啟動已在 /irs 時收到新 IRS 通知：更新目標但不重複 push /irs',
        (tester) async {
      final router = _buildGuardedRouter(initialLocation: RoutePaths.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      navigateToEntryRoute(router, RoutePaths.irs);
      await tester.pumpAndSettle();
      expect(find.text('IRS_PAGE'), findsOneWidget);

      final coordinator = EntryNavigationCoordinator();
      IrsNotificationTarget? deliveredTarget;
      const target = IrsNotificationTarget(
        classId: 'C303',
        teacherNo: 'T011',
        quid: 'Q99',
      );

      coordinator.handleIrsTarget(
        target: target,
        canNavigateNow: true,
        readRouter: () => router,
        onSetIrsPendingTarget: (t) => deliveredTarget = t,
      );
      await tester.pumpAndSettle();
      expect(deliveredTarget, target);
      expect(find.text('IRS_PAGE'), findsOneWidget);

      // 按一次返回即回首頁，確認沒有重複推入 /irs
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('#14 登出清除延遲導航目標，換帳號登入後不會跳往舊使用者的通知目標',
        (tester) async {
      final isLoggedIn = ValueNotifier<bool>(true);
      final setupDone = ValueNotifier<bool>(false);
      addTearDown(isLoggedIn.dispose);
      addTearDown(setupDone.dispose);

      final router = _buildGuardedRouter(
        initialLocation: RoutePaths.postLoginSetup,
        isLoggedIn: isLoggedIn,
        setupDone: setupDone,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('SETUP_PAGE'), findsOneWidget);

      final coordinator = EntryNavigationCoordinator();
      bool canDeepLinkNow() => isLoggedIn.value && setupDone.value;

      // 帳號 A 尚未完成初次設定時點了通知，延遲目標暫存於 coordinator
      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.mail,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
      );
      expect(coordinator.deferredRoute, RoutePaths.mail);

      // 帳號 A 登出 -> main.dart 監聽登出呼叫 coordinator.clear()
      isLoggedIn.value = false;
      coordinator.clear();
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_PAGE'), findsOneWidget);
      expect(coordinator.hasDeferred, isFalse);

      // 帳號 B 登入並完成初次設定 -> 應留在首頁，不得被導向舊目標 /mail
      isLoggedIn.value = true;
      setupDone.value = true;
      await tester.pumpAndSettle();
      final flushed = coordinator.flushDeferred(
        canNavigateNow: canDeepLinkNow,
        readRouter: () => router,
        onSetIrsPendingTarget: (_) {},
      );
      await tester.pumpAndSettle();
      expect(flushed, isFalse);
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
  });

  group('NotificationService 統一 payload 分派', () {
    setUp(() {
      NotificationService.instance.consumePendingRoute();
      NotificationService.instance.consumePendingTarget();
    });

    test('無監聽者（冷啟動）時可同時支援純路由 /irs 與 IRS JSON payload', () {
      NotificationService.instance.dispatchNotificationPayload('/irs');
      expect(NotificationService.instance.consumePendingRoute(), '/irs');
      expect(NotificationService.instance.consumePendingRoute(), isNull);

      final jsonPayload = jsonEncode(
        const IrsNotificationTarget(
          classId: 'C501',
          teacherNo: 'T021',
        ).toJson(),
      );
      NotificationService.instance.dispatchNotificationPayload(jsonPayload);
      final target = NotificationService.instance.consumePendingTarget();
      expect(target, isNotNull);
      expect(target!.classId, 'C501');
      expect(target.teacherNo, 'T021');
    });

    test('有監聽者（熱啟動）時透過串流派發且不殘留 pending 導致重複觸發', () async {
      final routes = <String>[];
      final targets = <IrsNotificationTarget>[];
      final routeSub = NotificationService.instance.onRouteTap.listen(routes.add);
      final tapSub = NotificationService.instance.onTap.listen(targets.add);
      addTearDown(() async {
        await routeSub.cancel();
        await tapSub.cancel();
      });

      NotificationService.instance.dispatchNotificationPayload('/irs');
      await Future<void>.delayed(Duration.zero);
      expect(routes, <String>['/irs']);
      expect(NotificationService.instance.consumePendingRoute(), isNull);

      final jsonPayload = jsonEncode(
        const IrsNotificationTarget(
          classId: 'C502',
          teacherNo: 'T022',
        ).toJson(),
      );
      NotificationService.instance.dispatchNotificationPayload(jsonPayload);
      await Future<void>.delayed(Duration.zero);
      expect(targets.length, 1);
      expect(targets.first.classId, 'C502');
      expect(NotificationService.instance.consumePendingTarget(), isNull);
    });
  });

  group('AutoLoginWelcomePage 冷啟動外部入口不應被自我修復導航覆蓋', () {
    Widget wrapSplashApp(ProviderContainer container, GoRouter router) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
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
        ),
      );
    }

    GoRouter buildSplashRouter(ProviderContainer container) {
      final refresh = ChangeNotifier();
      container.listen<AuthState>(
        authControllerProvider,
        (_, __) => refresh.notifyListeners(),
      );
      container.listen<ClassReminderState>(
        classReminderProvider,
        (_, __) => refresh.notifyListeners(),
      );

      final router = GoRouter(
        initialLocation: RoutePaths.splash,
        refreshListenable: refresh,
        redirect: (context, state) => resolveAuthRedirect(
          auth: container.read(authControllerProvider),
          reminder: container.read(classReminderProvider),
          location: state.matchedLocation,
        ),
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.splash,
            builder: (context, state) => const AutoLoginWelcomePage(),
          ),
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) =>
                const Scaffold(body: Text('HOME_PAGE')),
          ),
          GoRoute(
            path: RoutePaths.mail,
            builder: (context, state) =>
                const Scaffold(body: Text('MAIL_PAGE')),
          ),
          GoRoute(
            path: RoutePaths.schedule,
            builder: (context, state) =>
                const Scaffold(body: Text('SCHEDULE_PAGE')),
          ),
          GoRoute(
            path: RoutePaths.irs,
            builder: (context, state) => const Scaffold(body: Text('IRS_PAGE')),
          ),
        ],
      );
      addTearDown(refresh.dispose);
      addTearDown(router.dispose);
      return router;
    }

    testWidgets('冷啟動點信箱捷徑：自動登入完成後直達 /mail 且不被覆蓋回首頁',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ControlledAuthController(
              const AuthState(isCheckingAutoLogin: true, isLoggedIn: false),
            ),
          ),
          classReminderProvider.overrideWith(
            () => _StaticReminderNotifier(
              const ClassReminderState(
                loaded: true,
                hasSeenWelcome: true,
                postLoginSetupDone: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = buildSplashRouter(container);
      final coordinator = EntryNavigationCoordinator();
      bool canDeepLinkNow() {
        final auth = container.read(authControllerProvider);
        final reminder = container.read(classReminderProvider);
        return auth.isLoggedIn &&
            !auth.isCheckingAutoLogin &&
            reminder.loaded &&
            reminder.postLoginSetupDone;
      }

      container.listen<AuthState>(authControllerProvider, (_, __) {
        coordinator.flushDeferred(
          canNavigateNow: canDeepLinkNow,
          readRouter: () => router,
          onSetIrsPendingTarget: (_) {},
          schedule: (action) {
            WidgetsBinding.instance.addPostFrameCallback((_) => action());
          },
        );
      });

      await tester.pumpWidget(wrapSplashApp(container, router));
      await tester.pump();
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);

      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.mail,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
      );
      expect(coordinator.deferredRoute, RoutePaths.mail);

      (container.read(authControllerProvider.notifier)
              as _ControlledAuthController)
          .setStateForTest(
        const AuthState(isCheckingAutoLogin: false, isLoggedIn: true),
      );
      await tester.pumpAndSettle();

      expect(find.text('MAIL_PAGE'), findsOneWidget);
      expect(find.text('HOME_PAGE'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('冷啟動點 IRS 通知：自動登入完成後交付目標並直達 /irs 且不被覆蓋回首頁',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ControlledAuthController(
              const AuthState(isCheckingAutoLogin: true, isLoggedIn: false),
            ),
          ),
          classReminderProvider.overrideWith(
            () => _StaticReminderNotifier(
              const ClassReminderState(
                loaded: true,
                hasSeenWelcome: true,
                postLoginSetupDone: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = buildSplashRouter(container);
      final coordinator = EntryNavigationCoordinator();
      IrsNotificationTarget? deliveredTarget;

      bool canDeepLinkNow() {
        final auth = container.read(authControllerProvider);
        final reminder = container.read(classReminderProvider);
        return auth.isLoggedIn &&
            !auth.isCheckingAutoLogin &&
            reminder.loaded &&
            reminder.postLoginSetupDone;
      }

      container.listen<AuthState>(authControllerProvider, (_, __) {
        coordinator.flushDeferred(
          canNavigateNow: canDeepLinkNow,
          readRouter: () => router,
          onSetIrsPendingTarget: (t) => deliveredTarget = t,
          schedule: (action) {
            WidgetsBinding.instance.addPostFrameCallback((_) => action());
          },
        );
      });

      await tester.pumpWidget(wrapSplashApp(container, router));
      await tester.pump();
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);

      const target = IrsNotificationTarget(
        classId: 'C777',
        teacherNo: 'T077',
      );
      coordinator.handleIrsTarget(
        target: target,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
        onSetIrsPendingTarget: (t) => deliveredTarget = t,
      );
      expect(coordinator.deferredIrsTarget, target);

      (container.read(authControllerProvider.notifier)
              as _ControlledAuthController)
          .setStateForTest(
        const AuthState(isCheckingAutoLogin: false, isLoggedIn: true),
      );
      await tester.pumpAndSettle();

      expect(deliveredTarget, target);
      expect(find.text('IRS_PAGE'), findsOneWidget);
      expect(find.text('HOME_PAGE'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });

    testWidgets('冷啟動點課表小工具：自動登入完成後直達 /schedule 且不被覆蓋回首頁',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ControlledAuthController(
              const AuthState(isCheckingAutoLogin: true, isLoggedIn: false),
            ),
          ),
          classReminderProvider.overrideWith(
            () => _StaticReminderNotifier(
              const ClassReminderState(
                loaded: true,
                hasSeenWelcome: true,
                postLoginSetupDone: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = buildSplashRouter(container);
      final coordinator = EntryNavigationCoordinator();
      bool canDeepLinkNow() {
        final auth = container.read(authControllerProvider);
        final reminder = container.read(classReminderProvider);
        return auth.isLoggedIn &&
            !auth.isCheckingAutoLogin &&
            reminder.loaded &&
            reminder.postLoginSetupDone;
      }

      container.listen<AuthState>(authControllerProvider, (_, __) {
        coordinator.flushDeferred(
          canNavigateNow: canDeepLinkNow,
          readRouter: () => router,
          onSetIrsPendingTarget: (_) {},
          schedule: (action) {
            WidgetsBinding.instance.addPostFrameCallback((_) => action());
            WidgetsBinding.instance.ensureVisualUpdate();
          },
        );
      });

      await tester.pumpWidget(wrapSplashApp(container, router));
      await tester.pump();
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);

      coordinator.handleTargetRoute(
        rawRoute: RoutePaths.schedule,
        canNavigateNow: canDeepLinkNow(),
        readRouter: () => router,
      );
      expect(coordinator.deferredRoute, RoutePaths.schedule);

      (container.read(authControllerProvider.notifier)
              as _ControlledAuthController)
          .setStateForTest(
        const AuthState(isCheckingAutoLogin: false, isLoggedIn: true),
      );
      await tester.pumpAndSettle();

      expect(find.text('SCHEDULE_PAGE'), findsOneWidget);
      expect(find.text('HOME_PAGE'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('HOME_PAGE'), findsOneWidget);
    });
  });
}
