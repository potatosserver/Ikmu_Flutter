import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/config/app_environment.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/settings/pages/about_page.dart';
import 'package:package_info_plus/package_info_plus.dart';

Widget _wrapAboutPage(Widget page) {
  return MaterialApp(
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
    home: page,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppEnvironment.formatDisplayChannel 通道顯示對照', () {
    test('四個已知通道各自對應美觀化名稱', () {
      expect(AppEnvironment.formatDisplayChannel('github'), 'GitHub');
      expect(
        AppEnvironment.formatDisplayChannel('google_play'),
        'Google Play',
      );
      expect(AppEnvironment.formatDisplayChannel('web'), 'Web');
      expect(AppEnvironment.formatDisplayChannel('test'), 'Test');
    });

    test('忽略大小寫與前後空白', () {
      expect(AppEnvironment.formatDisplayChannel(' GITHUB '), 'GitHub');
      expect(
        AppEnvironment.formatDisplayChannel('Google_Play'),
        'Google Play',
      );
      expect(AppEnvironment.formatDisplayChannel('WEB'), 'Web');
      expect(AppEnvironment.formatDisplayChannel(' Test '), 'Test');
    });

    test('Web 模擬器旗標為 true 時一律顯示 Web（不受預設 github 影響）', () {
      expect(
        AppEnvironment.formatDisplayChannel('github', isWebSimulator: true),
        'Web',
      );
      expect(
        AppEnvironment.formatDisplayChannel(
          'google_play',
          isWebSimulator: true,
        ),
        'Web',
      );
      expect(
        AppEnvironment.formatDisplayChannel('web', isWebSimulator: true),
        'Web',
      );
    });

    test('自訂通道保留原字樣，空字串回傳佔位符號', () {
      expect(AppEnvironment.formatDisplayChannel('nightly'), 'nightly');
      expect(AppEnvironment.formatDisplayChannel('   '), '—');
      expect(AppEnvironment.formatDisplayChannel(''), '—');
    });
  });

  group('AboutBadgeResolver 架構與版本格式化', () {
    test('Web 模擬器分支固定顯示 Web Simulator', () {
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: true,
          supportedAbis: const <String>['arm64-v8a'],
        ),
        'Web Simulator',
      );
      expect(
        AboutBadgeResolver.formatArchitecture(isWebSimulator: true),
        'Web Simulator',
      );
    });

    test('Android 取 supportedAbis 第一個非空項目並轉大寫', () {
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: false,
          supportedAbis: const <String>['arm64-v8a', 'armeabi-v7a'],
        ),
        'ARM64-V8A',
      );
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: false,
          supportedAbis: const <String>['armeabi-v7a', 'armeabi'],
        ),
        'ARMEABI-V7A',
      );
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: false,
          supportedAbis: const <String>['x86_64', 'x86'],
        ),
        'X86_64',
      );
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: false,
          supportedAbis: const <String>['', '  ', ' arm64-v8a '],
        ),
        'ARM64-V8A',
      );
    });

    test('Android 無 ABI 資料時回傳佔位符號而非假值', () {
      expect(
        AboutBadgeResolver.formatArchitecture(
          isWebSimulator: false,
          supportedAbis: const <String>[],
        ),
        AboutBadgeResolver.unknownPlaceholder,
      );
      expect(
        AboutBadgeResolver.formatArchitecture(isWebSimulator: false),
        AboutBadgeResolver.unknownPlaceholder,
      );
    });

    test('版本格式化去除 build number 並防空值顯示過時版本', () {
      expect(AboutBadgeResolver.formatVersion('1.6.0'), '1.6.0');
      expect(AboutBadgeResolver.formatVersion('1.6.0+32'), '1.6.0');
      expect(AboutBadgeResolver.formatVersion('  1.7.0  '), '1.7.0');
      expect(
        AboutBadgeResolver.formatVersion(''),
        AboutBadgeResolver.unknownPlaceholder,
      );
      expect(
        AboutBadgeResolver.formatVersion(null),
        AboutBadgeResolver.unknownPlaceholder,
      );
    });
  });

  group('AboutPage 頂部三顆動態膠囊 Widget 測試', () {
    testWidgets('Web 模擬器顯示動態版本、Web Simulator、Web，不呼叫 Android ABI 且不顯示 Demo/Release',
        (tester) async {
      var abiLoaderCalled = false;

      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: true,
            rawChannelOverride: 'github',
            targetPlatformOverride: TargetPlatform.android,
            versionLoader: () async => '1.6.0',
            supportedAbisLoader: () async {
              abiLoaderCalled = true;
              return const <String>['arm64-v8a'];
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(abiLoaderCalled, isFalse);
      expect(find.text('1.6.0'), findsOneWidget);
      expect(find.text('Web Simulator'), findsOneWidget);
      expect(find.text('Web'), findsOneWidget);
      expect(find.text('Demo'), findsNothing);
      expect(find.text('Release'), findsNothing);
      expect(find.text('ARM64-V8A'), findsNothing);
    });

    testWidgets('Android github 通道顯示動態版本、實際 ABI 大寫與 GitHub',
        (tester) async {
      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: false,
            rawChannelOverride: 'github',
            targetPlatformOverride: TargetPlatform.android,
            versionLoader: () async => '1.6.0',
            supportedAbisLoader: () async =>
                const <String>['arm64-v8a', 'armeabi-v7a'],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('1.6.0'), findsOneWidget);
      expect(find.text('ARM64-V8A'), findsOneWidget);
      // 頁面上另有 GitHub 動作按鈕，因此至少 2 個（膠囊 + 動作按鈕）
      expect(find.text('GitHub'), findsNWidgets(2));
      expect(find.text('Release'), findsNothing);
      expect(find.text('Demo'), findsNothing);
    });

    testWidgets('Android google_play 通道顯示動態版本、實際 ABI（armeabi-v7a）與 Google Play',
        (tester) async {
      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: false,
            rawChannelOverride: 'google_play',
            targetPlatformOverride: TargetPlatform.android,
            versionLoader: () async => '1.6.0',
            supportedAbisLoader: () async =>
                const <String>['armeabi-v7a', 'armeabi'],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('1.6.0'), findsOneWidget);
      expect(find.text('ARMEABI-V7A'), findsOneWidget);
      // 頁面上另有 Google Play 動作按鈕，因此至少 2 個（膠囊 + 動作按鈕）
      expect(find.text('Google Play'), findsNWidgets(2));
      expect(find.text('ARM64-V8A'), findsNothing);
      expect(find.text('Release'), findsNothing);
    });

    testWidgets('Android test 通道顯示 X86_64 與 Test', (tester) async {
      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: false,
            rawChannelOverride: 'test',
            targetPlatformOverride: TargetPlatform.android,
            versionLoader: () async => '1.6.0-beta.1',
            supportedAbisLoader: () async => const <String>['x86_64', 'x86'],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('1.6.0-beta.1'), findsOneWidget);
      expect(find.text('X86_64'), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
      expect(find.text('Release'), findsNothing);
    });

    testWidgets('透過預設 PackageInfo.fromPlatform 讀取版本', (tester) async {
      PackageInfo.setMockInitialValues(
        appName: 'Ikmu Plus',
        packageName: 'com.potatossever.ikmuplus',
        version: '1.6.0',
        buildNumber: '32',
        buildSignature: '',
      );

      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: false,
            rawChannelOverride: 'github',
            targetPlatformOverride: TargetPlatform.android,
            supportedAbisLoader: () async => const <String>['arm64-v8a'],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('1.6.0'), findsOneWidget);
      expect(find.text('ARM64-V8A'), findsOneWidget);
    });

    testWidgets('版本與架構讀取失敗時不崩潰且不回退成過時 1.0.0 或寫死 ARM64-V8A',
        (tester) async {
      await tester.pumpWidget(
        _wrapAboutPage(
          AboutPage(
            isWebSimulatorOverride: false,
            rawChannelOverride: 'github',
            targetPlatformOverride: TargetPlatform.android,
            versionLoader: () async => throw Exception('platform error'),
            supportedAbisLoader: () async => throw Exception('abi error'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text(AboutBadgeResolver.unknownPlaceholder), findsNWidgets(2));
      expect(find.text('1.0.0'), findsNothing);
      expect(find.text('ARM64-V8A'), findsNothing);
      expect(find.text('Release'), findsNothing);
    });
  });
}
