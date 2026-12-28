import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/features/settings/pages/appearance_settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeSeedKeyNotifier 上次色票記憶與動態取色切換', () {
    test('選色票 → 開動態不覆蓋上次色票 → 關動態回到原色票', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(themeSeedKeyProvider.notifier);
      expect(container.read(themeSeedKeyProvider), 'dynamic');

      // 依序選取色票，最後一個選的應成為上次色票
      await notifier.setSeedKey('warm_amber');
      expect(container.read(themeSeedKeyProvider), 'warm_amber');

      await notifier.setSeedKey('sage_green');
      expect(container.read(themeSeedKeyProvider), 'sage_green');
      expect(notifier.lastPresetKey, 'sage_green');

      // 開啟動態取色不覆蓋上次色票
      await notifier.setDynamicEnabled(enabled: true);
      expect(container.read(themeSeedKeyProvider), 'dynamic');
      expect(notifier.lastPresetKey, 'sage_green');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_seed_color_mode'), 'dynamic');
      expect(prefs.getString('theme_seed_last_preset'), 'sage_green');

      // 關閉動態取色應回到鼠尾草綠
      await notifier.setDynamicEnabled(enabled: false);
      expect(container.read(themeSeedKeyProvider), 'sage_green');
      expect(prefs.getString('theme_seed_color_mode'), 'sage_green');
      expect(prefs.getString('theme_seed_last_preset'), 'sage_green');
    });

    test('全新安裝無色票紀錄時，關閉動態取色回退 kmu_blue', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeSeedKeyProvider), 'dynamic');

      await container
          .read(themeSeedKeyProvider.notifier)
          .setDynamicEnabled(enabled: false);
      expect(container.read(themeSeedKeyProvider), 'kmu_blue');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_seed_color_mode'), 'kmu_blue');
      expect(prefs.getString('theme_seed_last_preset'), 'kmu_blue');
    });

    test('持久化重載後（選鼠尾草綠 → 開動態 → 重開 App → 關動態）仍回到鼠尾草綠', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final firstContainer = ProviderContainer();
      addTearDown(firstContainer.dispose);

      final firstNotifier = firstContainer.read(themeSeedKeyProvider.notifier);
      await firstNotifier.setSeedKey('sage_green');
      await firstNotifier.setDynamicEnabled(enabled: true);
      expect(firstContainer.read(themeSeedKeyProvider), 'dynamic');

      // 模擬重開 App：重建 ProviderContainer 並等 prefs 載入
      final reloaded = ProviderContainer();
      addTearDown(reloaded.dispose);
      reloaded.read(themeSeedKeyProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reloaded.read(themeSeedKeyProvider), 'dynamic');
      expect(
        reloaded.read(themeSeedKeyProvider.notifier).lastPresetKey,
        'sage_green',
      );

      // 關閉動態取色回到鼠尾草綠
      await reloaded
          .read(themeSeedKeyProvider.notifier)
          .setDynamicEnabled(enabled: false);
      expect(reloaded.read(themeSeedKeyProvider), 'sage_green');
    });

    test('重載後立即關閉動態取色（不等待延遲）仍可正確還原上次色票', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'theme_seed_color_mode': 'dynamic',
        'theme_seed_last_preset': 'rose',
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(themeSeedKeyProvider.notifier)
          .setDynamicEnabled(enabled: false);
      expect(container.read(themeSeedKeyProvider), 'rose');
    });

    test('舊版僅存有 theme_seed_color_mode 色票時，升級後開關動態仍記得原色票', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'theme_seed_color_mode': 'lavender',
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(themeSeedKeyProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(themeSeedKeyProvider), 'lavender');

      await container
          .read(themeSeedKeyProvider.notifier)
          .setDynamicEnabled(enabled: true);
      expect(container.read(themeSeedKeyProvider), 'dynamic');

      // 模擬重開 App 後再關閉動態取色
      final reloaded = ProviderContainer();
      addTearDown(reloaded.dispose);
      await reloaded
          .read(themeSeedKeyProvider.notifier)
          .setDynamicEnabled(enabled: false);
      expect(reloaded.read(themeSeedKeyProvider), 'lavender');
    });

    testWidgets('AppearanceSettingsPage 開關動態取色時還原上次選取色票',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final container = ProviderContainer();
      addTearDown(container.dispose);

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
            home: AppearanceSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 預設為動態取色
      final dynamicSwitch = find.byType(Switch);
      expect(dynamicSwitch, findsOneWidget);
      expect(tester.widget<Switch>(dynamicSwitch).value, isTrue);

      // 點選鼠尾草綠色票（同時自動關閉動態取色）
      final l10n = AppLocalizations.of(
        tester.element(find.byType(AppearanceSettingsPage)),
      );
      await tester.tap(find.text(l10n.l10nAuto_fc3520f3));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(dynamicSwitch).value, isFalse);
      expect(container.read(themeSeedKeyProvider), 'sage_green');

      // 點開關開啟桌布動態取色
      await tester.tap(dynamicSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(dynamicSwitch).value, isTrue);
      expect(container.read(themeSeedKeyProvider), 'dynamic');

      // 再點開關關閉桌布動態取色，應回到鼠尾草綠而非高醫藍
      await tester.tap(dynamicSwitch);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(dynamicSwitch).value, isFalse);
      expect(container.read(themeSeedKeyProvider), 'sage_green');
    });
  });
}
