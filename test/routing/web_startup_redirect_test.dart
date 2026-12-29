import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core/auth/auth_controller.dart';
import 'package:ikmu_flutter/core/cache/cache_service.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/core/services/class_reminder_service.dart';
import 'package:ikmu_flutter/features/auth/pages/auto_login_welcome_page.dart';
import 'package:ikmu_flutter/routing/app_router.dart';
import 'package:ikmu_flutter/routing/route_paths.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StallingSecureStorage extends FlutterSecureStorage {
  _StallingSecureStorage();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) =>
      Completer<String?>().future;
}

class _StaticAuthController extends AuthController {
  _StaticAuthController(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _StaticClassReminderNotifier extends ClassReminderNotifier {
  _StaticClassReminderNotifier(this._initial);

  final ClassReminderState _initial;

  @override
  ClassReminderState build() => _initial;
}

Widget _wrapRouterApp(ProviderContainer container, GoRouter router) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
        countryCode: 'TW',
      ),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  tearDown(() {
    CacheService.instance.setPrefsForTesting(null);
  });

  group('resolveAuthRedirect Web 啟動路徑邊界', () {
    test('已登入且設定完成時，/、空字串與 /index.html 皆導向 /home', () {
      const auth = AuthState(
        isCheckingAutoLogin: false,
        isLoggedIn: true,
      );
      const reminder = ClassReminderState(
        loaded: true,
        hasSeenWelcome: true,
        postLoginSetupDone: true,
      );

      for (final loc in <String>[RoutePaths.splash, '', '/index.html']) {
        expect(
          resolveAuthRedirect(auth: auth, reminder: reminder, location: loc),
          RoutePaths.home,
          reason: 'location="$loc" should redirect to /home',
        );
      }
    });

    test('未登入時，/、空字串與 /index.html 依 hasSeenWelcome 導向 /welcome 或 /login', () {
      const auth = AuthState(
        isCheckingAutoLogin: false,
        isLoggedIn: false,
      );
      const unseen = ClassReminderState(loaded: true, hasSeenWelcome: false);
      const seen = ClassReminderState(loaded: true, hasSeenWelcome: true);

      for (final loc in <String>[RoutePaths.splash, '', '/index.html']) {
        expect(
          resolveAuthRedirect(auth: auth, reminder: unseen, location: loc),
          RoutePaths.welcome,
        );
        expect(
          resolveAuthRedirect(auth: auth, reminder: seen, location: loc),
          RoutePaths.login,
        );
      }
    });
  });

  group('ClassReminderNotifier 同步水合與壞掉的偏好設定容錯', () {
    test('CacheService 已快取 SharedPreferences 時同步回傳 loaded=true', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'has_seen_welcome_v1': true,
        'post_login_setup_done_v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      CacheService.instance.setPrefsForTesting(prefs);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(classReminderProvider);
      expect(state.loaded, isTrue);
      expect(state.hasSeenWelcome, isTrue);
      expect(state.postLoginSetupDone, isTrue);
    });

    test('個別偏好鍵型別毀損時不中斷其餘設定讀取，仍完成 loaded=true', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'class_reminder_pre_countdown': 'not_a_bool',
        'has_seen_welcome_v1': true,
        'post_login_setup_done_v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      CacheService.instance.setPrefsForTesting(prefs);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(classReminderProvider);
      expect(state.loaded, isTrue);
      expect(state.showPreClassCountdown, isTrue);
      expect(state.hasSeenWelcome, isTrue);
      expect(state.postLoginSetupDone, isTrue);
    });
  });

  group('AutoLoginWelcomePage 自我修復導航與 storage 逾時保護', () {
    testWidgets('即使 GoRouter 漏掉 refreshListenable，就緒後仍自動離開 splash 到 /home',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _StaticAuthController(
              const AuthState(isCheckingAutoLogin: false, isLoggedIn: true),
            ),
          ),
          classReminderProvider.overrideWith(
            () => _StaticClassReminderNotifier(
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

      // 刻意不提供 refreshListenable 與 redirect，模擬 Web 啟動 refresh 被丟棄的極端狀況
      final router = GoRouter(
        initialLocation: RoutePaths.splash,
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.splash,
            builder: (context, state) => const AutoLoginWelcomePage(),
          ),
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => const Scaffold(
              body: Text('SELF_HEALED_HOME'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_wrapRouterApp(container, router));
      await tester.pumpAndSettle();

      expect(find.text('SELF_HEALED_HOME'), findsOneWidget);
      expect(find.byType(AutoLoginWelcomePage), findsNothing);
    });

    testWidgets('FlutterSecureStorage.read 永久卡住時，5 秒逾時後仍清除 isCheckingAutoLogin',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(_StallingSecureStorage()),
          wacPrewarmSessionProvider.overrideWithValue(({
            required String userId,
            required String password,
          }) {}),
        ],
      );
      addTearDown(container.dispose);

      container.listen<AuthState>(authControllerProvider, (_, __) {});
      expect(container.read(authControllerProvider).isCheckingAutoLogin, isTrue);

      await tester.pump(const Duration(seconds: 6));
      await tester.pump();

      final auth = container.read(authControllerProvider);
      expect(auth.isCheckingAutoLogin, isFalse);
      expect(auth.isLoading, isFalse);
    });
  });
}
