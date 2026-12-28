import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/settings/pages/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildSettingsTestApp(Widget child) {
  return ProviderScope(
    child: MaterialApp(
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
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('#12 設定頁版本初值與 Web 模擬器更新列條件', () {
    testWidgets('版本尚未載入或失敗時顯示 —（非 1.0.0），載入後顯示實際版本號',
        (tester) async {
      final versionCompleter = Completer<String?>();
      await tester.pumpWidget(
        _buildSettingsTestApp(
          SettingsPage(
            versionLoader: () => versionCompleter.future,
            isWebSimulatorOverride: false,
          ),
        ),
      );
      await tester.pump();

      // 初值為 —，絕不顯示寫死的 v1.0.0
      expect(find.text('—'), findsOneWidget);
      expect(find.text('v1.0.0'), findsNothing);

      versionCompleter.complete('1.7.0+170');
      await tester.pumpAndSettle();
      expect(find.text('v1.7.0'), findsOneWidget);
    });

    testWidgets('isWebSimulator 為 true 時隱藏檢查更新列並顯示 Google Play 項目；為 false 時顯示檢查更新列',
        (tester) async {
      // 1) Web 模擬器：隱藏檢查更新、顯示 Google Play
      await tester.pumpWidget(
        _buildSettingsTestApp(
          SettingsPage(
            versionLoader: () async => '1.7.0',
            isWebSimulatorOverride: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.system_update_outlined), findsNothing);
      expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);

      // 2) Android 非 Web 模擬器：顯示檢查更新列
      await tester.pumpWidget(
        _buildSettingsTestApp(
          SettingsPage(
            versionLoader: () async => '1.7.0',
            isWebSimulatorOverride: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.system_update_outlined), findsOneWidget);
    });
  });
}
