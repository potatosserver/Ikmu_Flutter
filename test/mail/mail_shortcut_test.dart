import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/mail/pages/mail_inbox_page.dart';
import 'package:ikmu_flutter/features/mail/services/mail_shortcut_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DemoAuthController extends AuthController {
  @override
  AuthState build() {
    return const AuthState(
      isLoading: false,
      isCheckingAutoLogin: false,
      isLoggedIn: true,
      token: ReviewDemoAccount.demoToken,
      userProfile: ReviewDemoAccount.demoProfile,
      cachedProfile: ReviewDemoAccount.demoProfile,
      rememberMe: true,
      userId: ReviewDemoAccount.userId,
      password: ReviewDemoAccount.password,
    );
  }
}

Widget _buildMailTestApp({
  required bool shortcutSupported,
  Locale locale = const Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
    countryCode: 'TW',
  ),
}) {
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_DemoAuthController.new),
      mailShortcutSupportedProvider.overrideWithValue(shortcutSupported),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MailInboxPage(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_TW');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('isMailShortcutSupported 平台與 Web 模擬器判斷', () {
    test('僅在 Android 非 Web 環境回傳 true', () {
      expect(
        isMailShortcutSupported(
          isWeb: false,
          isWebSimulator: false,
          platform: TargetPlatform.android,
        ),
        isTrue,
      );
      expect(
        isMailShortcutSupported(
          isWeb: true,
          isWebSimulator: false,
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
      expect(
        isMailShortcutSupported(
          isWeb: false,
          isWebSimulator: true,
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
      expect(
        isMailShortcutSupported(
          isWeb: false,
          isWebSimulator: false,
          platform: TargetPlatform.iOS,
        ),
        isFalse,
      );
    });

    test('不支援時 requestPinMailShortcut 不呼叫 MethodChannel 直接回傳 false', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mailShortcutMethodChannel, (call) async {
        calls.add(call);
        return true;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mailShortcutMethodChannel, null),
      );

      final result = await requestPinMailShortcut(supportedOverride: false);
      expect(result, isFalse);
      expect(calls, isEmpty);
    });
  });

  group('信箱抽屜建立桌面圖示按鈕', () {
    testWidgets('Android 環境下顯示按鈕，點擊呼叫 pinMailShortcut 並顯示已送出請求提示',
        (tester) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mailShortcutMethodChannel, (call) async {
        calls.add(call);
        if (call.method == 'pinMailShortcut') return true;
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mailShortcutMethodChannel, null),
      );

      await tester.pumpWidget(_buildMailTestApp(shortcutSupported: true));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(find.text('建立桌面圖示'), findsOneWidget);
      expect(find.byIcon(Icons.add_to_home_screen_rounded), findsOneWidget);

      await tester.tap(find.text('建立桌面圖示'));
      await tester.pumpAndSettle();

      expect(calls.map((c) => c.method), contains('pinMailShortcut'));
      expect(find.text('已送出「高醫信箱」桌面圖示請求，請在桌面確認'), findsOneWidget);
    });

    testWidgets('英文語系下顯示 Add to Home Screen 與 KMU Mail 提示', (tester) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mailShortcutMethodChannel, (call) async {
        calls.add(call);
        if (call.method == 'pinMailShortcut') return true;
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mailShortcutMethodChannel, null),
      );

      await tester.pumpWidget(
        _buildMailTestApp(
          shortcutSupported: true,
          locale: const Locale('en', 'US'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Add to Home Screen'), findsOneWidget);
      await tester.tap(find.text('Add to Home Screen'));
      await tester.pumpAndSettle();

      expect(calls.map((c) => c.method), contains('pinMailShortcut'));
      expect(
        find.text(
          'KMU Mail shortcut request sent. Please confirm on your home screen.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('桌面不支援或原生回傳 false 時顯示不支援提示', (tester) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mailShortcutMethodChannel, (call) async {
        calls.add(call);
        if (call.method == 'pinMailShortcut') return false;
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mailShortcutMethodChannel, null),
      );

      await tester.pumpWidget(_buildMailTestApp(shortcutSupported: true));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('建立桌面圖示'));
      await tester.pumpAndSettle();

      expect(calls.map((c) => c.method), contains('pinMailShortcut'));
      expect(find.text('此桌面不支援建立圖示'), findsOneWidget);
    });

    testWidgets('MethodChannel 拋出例外時不崩潰並顯示不支援提示', (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mailShortcutMethodChannel, (call) async {
        if (call.method == 'pinMailShortcut') {
          throw PlatformException(code: 'UNAVAILABLE', message: 'no launcher');
        }
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mailShortcutMethodChannel, null),
      );

      await tester.pumpWidget(_buildMailTestApp(shortcutSupported: true));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('建立桌面圖示'));
      await tester.pumpAndSettle();

      expect(find.text('此桌面不支援建立圖示'), findsOneWidget);
    });

    testWidgets('Web 與 Web 模擬器環境下隱藏建立桌面圖示按鈕', (tester) async {
      await tester.pumpWidget(_buildMailTestApp(shortcutSupported: false));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();

      expect(find.text('建立桌面圖示'), findsNothing);
      expect(find.byIcon(Icons.add_to_home_screen_rounded), findsNothing);
      expect(find.text('信箱帳號設定'), findsOneWidget);
    });
  });

  group('Android 高醫信箱專屬 Adaptive Icon 與多語系標籤資源', () {
    test('adaptive-icon XML 宣告 background、foreground 與 monochrome 向量層', () {
      final adaptiveIcon = File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_mail_shortcut.xml',
      );
      expect(adaptiveIcon.existsSync(), isTrue);
      final xml = adaptiveIcon.readAsStringSync();
      expect(xml, contains('<adaptive-icon'));
      expect(xml, contains('@drawable/ic_mail_shortcut_background'));
      expect(xml, contains('@drawable/ic_mail_shortcut_foreground'));
      expect(xml, contains('@drawable/ic_mail_shortcut_monochrome'));

      final bgFile = File(
        'android/app/src/main/res/drawable/ic_mail_shortcut_background.xml',
      );
      final fgFile = File(
        'android/app/src/main/res/drawable/ic_mail_shortcut_foreground.xml',
      );
      final monoFile = File(
        'android/app/src/main/res/drawable/ic_mail_shortcut_monochrome.xml',
      );
      expect(bgFile.existsSync(), isTrue);
      expect(fgFile.existsSync(), isTrue);
      expect(monoFile.existsSync(), isTrue);

      final bgXml = bgFile.readAsStringSync();
      final fgXml = fgFile.readAsStringSync();
      final monoXml = monoFile.readAsStringSync();
      expect(bgXml, contains('android:width="108dp"'));
      expect(bgXml, contains('android:height="108dp"'));
      expect(bgXml, contains('#FFFFFFFF'));
      expect(bgXml, isNot(contains('<gradient')));

      expect(fgXml, contains('android:width="108dp"'));
      expect(fgXml, contains('android:height="108dp"'));
      expect(fgXml, contains('android:viewportWidth="1024"'));
      expect(fgXml, contains('android:viewportHeight="1024"'));
      expect(fgXml, contains('#FF2B3AB5'));
      expect(fgXml, contains('android:strokeWidth="42"'));
      expect(fgXml, contains('android:strokeLineCap="round"'));
      expect(fgXml, contains('M300,372 L512,552 L724,372'));

      expect(monoXml, contains('android:width="108dp"'));
      expect(monoXml, contains('android:height="108dp"'));
      expect(monoXml, contains('android:viewportWidth="1024"'));
      expect(monoXml, contains('android:viewportHeight="1024"'));
      expect(monoXml, contains('#FF000000'));
      expect(monoXml, contains('android:strokeWidth="42"'));
      expect(monoXml, contains('android:strokeLineCap="round"'));
      expect(monoXml, contains('M300,372 L512,552 L724,372'));
    });

    test('中英文 shortcut_strings 資源符合高醫信箱與 KMU Mail 命名', () {
      final zhStrings = File(
        'android/app/src/main/res/values/shortcut_strings.xml',
      );
      final enStrings = File(
        'android/app/src/main/res/values-en/shortcut_strings.xml',
      );
      expect(zhStrings.existsSync(), isTrue);
      expect(enStrings.existsSync(), isTrue);

      final zhXml = zhStrings.readAsStringSync();
      expect(
        zhXml,
        contains('<string name="mail_shortcut_short_label">高醫信箱</string>'),
      );
      expect(
        zhXml,
        contains('<string name="mail_shortcut_long_label">高醫信箱</string>'),
      );

      final enXml = enStrings.readAsStringSync();
      expect(
        enXml,
        contains('<string name="mail_shortcut_short_label">KMU Mail</string>'),
      );
      expect(
        enXml,
        contains('<string name="mail_shortcut_long_label">KMU Mail</string>'),
      );
    });

    test('MainActivity 使用專屬 ic_mail_shortcut、多語系標籤且支援更新既有圖示', () {
      final mainActivity = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/MainActivity.kt',
      );
      expect(mainActivity.existsSync(), isTrue);
      final kt = mainActivity.readAsStringSync();
      expect(kt, contains('MAIL_SHORTCUT_ID = "mail_shortcut"'));
      expect(kt, contains('R.mipmap.ic_mail_shortcut'));
      expect(kt, isNot(contains('R.mipmap.ic_launcher')));
      expect(kt, contains('R.string.mail_shortcut_short_label'));
      expect(kt, contains('R.string.mail_shortcut_long_label'));
      expect(kt, contains('shortcutManager.updateShortcuts('));
    });
  });
}
