import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/config/app_environment.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/core/services/exam_suite_script_service.dart';
import 'package:ikmu_flutter/features/settings/pages/features_settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExamSuite 跨通道開關行為 (channel=${AppEnvironment.channel})', () {
    test('ExamSuiteEnabledNotifier 在目前通道下可啟用、寫入並重載偏好設定', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 預設停用
      expect(container.read(examSuiteEnabledProvider), isFalse);

      // 啟用應直接生效並持久化，不受 UPDATE_CHANNEL 限制
      await container.read(examSuiteEnabledProvider.notifier).setEnabled(true);
      expect(container.read(examSuiteEnabledProvider), isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('elearning_exam_suite_enabled'), isTrue);

      // 重新建立 Notifier 時應從 SharedPreferences 還原為 true
      final reloaded = ProviderContainer();
      addTearDown(reloaded.dispose);
      reloaded.read(examSuiteEnabledProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reloaded.read(examSuiteEnabledProvider), isTrue);

      // 關閉應同步還原為 false
      await reloaded.read(examSuiteEnabledProvider.notifier).setEnabled(false);
      expect(reloaded.read(examSuiteEnabledProvider), isFalse);
      expect(prefs.getBool('elearning_exam_suite_enabled'), isFalse);
    });

    testWidgets('FeaturesSettingsPage 在目前通道下顯示並可切換 Exam Suite 開關',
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
            home: FeaturesSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 驗證 Exam Suite 設定列未被通道條件隱藏
      final examSuiteTile = find.ancestor(
        of: find.byIcon(Icons.extension_outlined),
        matching: find.byType(ListTile),
      );
      expect(examSuiteTile, findsOneWidget);

      final examSuiteSwitch = find.descendant(
        of: examSuiteTile,
        matching: find.byType(Switch),
      );
      expect(examSuiteSwitch, findsOneWidget);
      expect(tester.widget<Switch>(examSuiteSwitch).value, isFalse);

      // 點擊開關應啟用 Exam Suite
      await tester.tap(examSuiteSwitch);
      await tester.pumpAndSettle();

      expect(container.read(examSuiteEnabledProvider), isTrue);
      expect(tester.widget<Switch>(examSuiteSwitch).value, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('elearning_exam_suite_enabled'), isTrue);
    });

    test('ExamSuiteScriptService.wrapInjectScript 在 DOM 未就緒時不提前立旗標，並於執行成功後才標記已載入', () {
      const payload = 'window.__demoPayloadRan = true;';
      final wrapped = ExamSuiteScriptService.wrapInjectScript(payload);

      final domGuardIdx = wrapped.indexOf(
        "if (document.readyState === 'loading' || !document.body) return;",
      );
      final payloadIdx = wrapped.indexOf(payload);
      final setTrueIdx = wrapped.indexOf('window.__kmuExamSuiteLoaded = true;');
      final resetOnCatchIdx =
          wrapped.indexOf('window.__kmuExamSuiteLoaded = false;');

      expect(domGuardIdx, greaterThan(-1));
      expect(payloadIdx, greaterThan(domGuardIdx));
      expect(setTrueIdx, greaterThan(payloadIdx));
      expect(resetOnCatchIdx, greaterThan(setTrueIdx));
    });
  });
}
