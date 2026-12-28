import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/campus_info/pages/qr_scanner_page.dart';
import 'package:ikmu_flutter/shared/widgets/app_back_button.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ThrowingScannerController extends MobileScannerController {
  _ThrowingScannerController() : super(autoStart: false);

  int stopCalls = 0;
  int startCalls = 0;

  @override
  Future<void> stop() async {
    stopCalls++;
    throw Exception('No camera available on Web');
  }

  @override
  Future<void> start({
    CameraFacing? cameraDirection,
    CameraLensType? cameraLensType,
  }) async {
    startCalls++;
    throw Exception('Camera permission denied');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets(
      '#9 / #14 QrScannerPage 無相機時 stop/start 拋錯不中斷模擬掃描示範，且 AppBar 含 AppBackButton',
      (tester) async {
    final fakeController = _ThrowingScannerController();
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.listen<AuthState>(authControllerProvider, (_, __) {});
    container.read(authControllerProvider.notifier).setAuthState(
          isLoggedIn: true,
          token: ReviewDemoAccount.demoToken,
          userId: ReviewDemoAccount.userId,
          password: ReviewDemoAccount.password,
          userProfile: ReviewDemoAccount.demoProfile,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
          home: QrScannerPage(
            controller: fakeController,
            showCameraPreview: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // #14: AppBar 須使用 AppBackButton
    expect(find.byType(AppBackButton), findsOneWidget);

    // #9: 第一次點擊「模擬掃描示範」，即使 stop() 拋錯也須彈出結果對話框
    final simBtn = find.widgetWithText(FilledButton, '模擬掃描示範');
    expect(simBtn, findsOneWidget);
    await tester.tap(simBtn);
    await tester.pumpAndSettle();

    expect(fakeController.stopCalls, 1);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('KMU-DEMO-CHECKIN'), findsOneWidget);

    // 關閉對話框時 start() 拋錯亦不得鎖死 _hasHandledScan
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(fakeController.startCalls, 1);
    expect(find.byType(AlertDialog), findsNothing);

    // 第二次點擊仍可正常開啟示範對話框
    await tester.tap(find.text('模擬掃描示範'));
    await tester.pumpAndSettle();
    expect(fakeController.stopCalls, 2);
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
