import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/courses/pages/wac_grades_page.dart';
import 'package:ikmu_flutter/shared/widgets/offline_locked_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage();

  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _data.remove(key);
    } else {
      _data[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.remove(key);
  }
}

void main() {
  group('離線繞過模式 (Offline Bypass)', () {
    test('AuthState.== 與 hashCode 正確區分 isOfflineBypass', () {
      const online = AuthState(isLoggedIn: true, isOfflineBypass: false);
      const offline = AuthState(isLoggedIn: true, isOfflineBypass: true);
      const offlineCopy = AuthState(isLoggedIn: true, isOfflineBypass: true);

      expect(online == offline, isFalse);
      expect(offline == offlineCopy, isTrue);
      expect(offline.hashCode, offlineCopy.hashCode);
    });

    test('enterOfflineBypass / exitOfflineBypass 正確切換 isOfflineBypassProvider',
        () async {
      final storage = _InMemorySecureStorage();
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      // 等初始 _tryAutoLogin microtask 結束
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(isOfflineBypassProvider), isFalse);
      expect(container.read(isLoggedInProvider), isFalse);

      // 進入離線模式
      final notifier = container.read(authControllerProvider.notifier);
      notifier.setAuthState(
        isLoggedIn: false,
        userId: '112000123',
        password: 'secret',
      );
      await notifier.enterOfflineBypass();

      final offlineState = container.read(authControllerProvider);
      expect(offlineState.isLoggedIn, isTrue);
      expect(offlineState.isOfflineBypass, isTrue);
      expect(container.read(isOfflineBypassProvider), isTrue);
      expect(offlineState.userProfile?.userName, '離線模式');
      expect(offlineState.userProfile?.userId, '112000123');

      // 離開離線模式回到登入頁，保留已輸入帳密
      notifier.exitOfflineBypass();
      final exitedState = container.read(authControllerProvider);
      expect(exitedState.isLoggedIn, isFalse);
      expect(exitedState.isOfflineBypass, isFalse);
      expect(container.read(isOfflineBypassProvider), isFalse);
      expect(exitedState.userId, '112000123');
      expect(exitedState.password, 'secret');
    });

    testWidgets('OfflineLockedView 顯示功能名稱，點擊返回登入可離開離線模式',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      await container.read(authControllerProvider.notifier).enterOfflineBypass();
      expect(container.read(isOfflineBypassProvider), isTrue);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('zh', 'TW'),
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OfflineLockedView(featureName: '即時答題'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('即時答題'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(container.read(isOfflineBypassProvider), isFalse);
      expect(container.read(isLoggedInProvider), isFalse);
    });

    testWidgets('WacGradesPage 離線模式顯示 OfflineLockedView，背景登入升級後自動重載成績',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final storage = _InMemorySecureStorage();
      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);
      container.listen<AuthState>(authControllerProvider, (_, __) {});

      await container.read(authControllerProvider.notifier).enterOfflineBypass();
      expect(container.read(isOfflineBypassProvider), isTrue);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('zh', 'TW'),
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: WacGradesPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 離線繞過模式應顯示 OfflineLockedView，而非「請先登入高醫帳號後再查詢成績」錯誤頁
      expect(find.byType(OfflineLockedView), findsOneWidget);
      expect(find.textContaining('請先登入高醫帳號'), findsNothing);

      // 模擬背景登入升級為正式帳號（使用示範帳號避免真實網路請求）
      container.read(authControllerProvider.notifier).setAuthState(
            isLoggedIn: true,
            token: ReviewDemoAccount.demoToken,
            userId: ReviewDemoAccount.userId,
            password: ReviewDemoAccount.password,
            userProfile: ReviewDemoAccount.demoProfile,
          );
      await tester.pumpAndSettle();

      // 升級後自動重載成績並移除 OfflineLockedView
      expect(find.byType(OfflineLockedView), findsNothing);
      expect(find.textContaining('88.67'), findsOneWidget);
    });
  });
}
