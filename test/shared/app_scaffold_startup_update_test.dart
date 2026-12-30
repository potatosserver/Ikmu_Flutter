import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core/services/notification_service.dart';
import 'package:ikmu_flutter/core/services/update_checker_service.dart';
import 'package:ikmu_flutter/shared/widgets/app_scaffold.dart';

GoRouter _createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('HOME')),
      ),
    ],
  );
}

Widget _buildTestApp({
  required GoRouter router,
  required Future<void> Function() onRunStartupUpdate,
  bool Function()? shouldSkipStartupUpdate,
  Duration delay = const Duration(milliseconds: 50),
}) {
  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => AppScaffold(
        router: router,
        shouldSkipStartupUpdate: shouldSkipStartupUpdate,
        startupUpdateDelay: delay,
        onRunStartupUpdateForTesting: onRunStartupUpdate,
        child: child!,
      ),
    ),
  );
}

void main() {
  setUp(() {
    UpdateCheckerService.resetStartupCheckForTesting();
    NotificationService.instance.resetExternalEntryForTesting();
  });

  tearDown(() {
    UpdateCheckerService.resetStartupCheckForTesting();
    NotificationService.instance.resetExternalEntryForTesting();
  });

  testWidgets('正常啟動時會執行一次啟動更新檢查', (tester) async {
    var calls = 0;
    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        router: router,
        onRunStartupUpdate: () async {
          calls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(calls, 1);
  });

  testWidgets('從課表小工具或信箱捷徑啟動（即使 pending 已消費）時略過更新檢查', (tester) async {
    var calls = 0;
    NotificationService.instance.handleExternalRoute('/mail');
    expect(NotificationService.instance.consumePendingRoute(), '/mail');
    expect(NotificationService.instance.hasExternalEntry, isTrue);

    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        router: router,
        onRunStartupUpdate: () async {
          calls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(calls, 0);
  });

  testWidgets('從 IRS 通知目標啟動（即使 pending 已消費）時略過更新檢查', (tester) async {
    var calls = 0;
    NotificationService.instance.handleExternalIrsTarget(
      const IrsNotificationTarget(
        classId: 'C100',
        teacherNo: 'T001',
      ),
    );
    expect(NotificationService.instance.consumePendingTarget()?.isValid, isTrue);
    expect(NotificationService.instance.hasExternalEntry, isTrue);

    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        router: router,
        onRunStartupUpdate: () async {
          calls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(calls, 0);
  });

  testWidgets('啟動延遲期間才收到外部入口（如非同步 FCM）時略過更新檢查', (tester) async {
    var calls = 0;
    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        router: router,
        delay: const Duration(milliseconds: 100),
        onRunStartupUpdate: () async {
          calls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    NotificationService.instance.markExternalLaunch();
    await tester.pump(const Duration(milliseconds: 80));

    expect(calls, 0);
  });

  testWidgets('shouldSkipStartupUpdate 回傳 true（如延遲導航待處理）時略過更新檢查',
      (tester) async {
    var calls = 0;
    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        router: router,
        shouldSkipStartupUpdate: () => true,
        onRunStartupUpdate: () async {
          calls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(calls, 0);
  });
}
