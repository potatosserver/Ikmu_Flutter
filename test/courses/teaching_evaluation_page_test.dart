import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/features/courses/pages/teaching_evaluation_page.dart';
import 'package:ikmu_flutter/routing/route_paths.dart';
import 'package:ikmu_flutter/shared/widgets/app_back_button.dart';

void main() {
  group('TeachingEvaluationPage URI helpers', () {
    test('resolveInitialUri returns direct URL when session exists', () {
      final uri = TeachingEvaluationPage.resolveInitialUri(
        hasWacSession: true,
        isEn: false,
      );
      expect(
        uri.toString(),
        'https://wac.kmu.edu.tw/stu/stuaca/stum0009_mobile.php',
      );
    });

    test('resolveInitialUri returns localized login redirect without session',
        () {
      expect(
        TeachingEvaluationPage.resolveInitialUri(
          hasWacSession: false,
          isEn: false,
        ).toString(),
        'https://wac.kmu.edu.tw/loginnew.php?usertype=stu&PNO=stum0009_mobile.php&lang=zh',
      );
      expect(
        TeachingEvaluationPage.resolveInitialUri(
          hasWacSession: false,
          isEn: true,
        ).toString(),
        'https://wac.kmu.edu.tw/loginnew.php?usertype=stu&PNO=stum0009_mobile.php&lang=en',
      );
    });

    test('isAuthUrl matches WAC login and check endpoints only', () {
      expect(
        TeachingEvaluationPage.isAuthUrl(
          'https://wac.kmu.edu.tw/loginnew.php?usertype=stu&PNO=stum0009_mobile.php',
        ),
        isTrue,
      );
      expect(
        TeachingEvaluationPage.isAuthUrl('https://wac.kmu.edu.tw/loginchk.php'),
        isTrue,
      );
      expect(
        TeachingEvaluationPage.isAuthUrl(
          'https://wac.kmu.edu.tw/stu/stuaca/stum0009_mobile.php',
        ),
        isFalse,
      );
      expect(
        TeachingEvaluationPage.isAuthUrl('https://example.com/loginnew.php'),
        isFalse,
      );
    });
  });

  testWidgets(
      'TeachingEvaluationPage shows only title, back button, and full WebView',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: TeachingEvaluationPage(
            webViewOverride: SizedBox(key: Key('mock-webview')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('教學評量'), findsOneWidget);
    expect(find.byType(AppBackButton), findsOneWidget);
    expect(find.byKey(const Key('mock-webview')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(TextField), findsNothing);

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.actions ?? const <Widget>[], isEmpty);
  });

  testWidgets(
      'TeachingEvaluationPage top-left back button navigates directly to home',
      (tester) async {
    final router = GoRouter(
      initialLocation: RoutePaths.home,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => const Scaffold(body: Text('HOME_PAGE')),
        ),
        GoRoute(
          path: RoutePaths.schedule,
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push(RoutePaths.evaluation),
              child: const Text('OPEN_EVAL'),
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => const TeachingEvaluationPage(
            webViewOverride: SizedBox(key: Key('mock-webview')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(router.push(RoutePaths.schedule));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN_EVAL'));
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.text('HOME_PAGE'), findsOneWidget);
    expect(find.text('教學評量'), findsNothing);
  });

  testWidgets(
      'TeachingEvaluationPage system back pops to previous route instead of home',
      (tester) async {
    final router = GoRouter(
      initialLocation: RoutePaths.home,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => const Scaffold(body: Text('HOME_PAGE')),
        ),
        GoRoute(
          path: RoutePaths.schedule,
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push(RoutePaths.evaluation),
              child: const Text('OPEN_EVAL'),
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => const TeachingEvaluationPage(
            webViewOverride: SizedBox(key: Key('mock-webview')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(router.push(RoutePaths.schedule));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN_EVAL'));
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('OPEN_EVAL'), findsOneWidget);
    expect(find.text('教學評量'), findsNothing);
    expect(find.text('HOME_PAGE'), findsNothing);
  });

  testWidgets(
      'TeachingEvaluationPage system back walks WebView history before popping to home',
      (tester) async {
    var webViewBackSteps = 1;
    final router = GoRouter(
      initialLocation: RoutePaths.home,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push(RoutePaths.evaluation),
              child: const Text('OPEN_EVAL'),
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => RouteHomeBackScope(
            child: TeachingEvaluationPage(
              webViewOverride: const SizedBox(key: Key('mock-webview')),
              canGoBackOverride: () => webViewBackSteps > 0,
              goBackOverride: () async {
                webViewBackSteps--;
              },
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN_EVAL'));
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    // 第一次手勢：先走 WebView 上一頁，留在教學評量頁
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(webViewBackSteps, 0);
    expect(find.text('教學評量'), findsOneWidget);

    // 第二次手勢：無 WebView 歷史，pop 回首頁
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('OPEN_EVAL'), findsOneWidget);
    expect(find.text('教學評量'), findsNothing);
  });

  testWidgets(
      'TeachingEvaluationPage from schedule walks WebView history, pops to schedule, then home',
      (tester) async {
    var webViewBackSteps = 1;
    final router = GoRouter(
      initialLocation: RoutePaths.home,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push(RoutePaths.schedule),
              child: const Text('HOME_PAGE'),
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.schedule,
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push(RoutePaths.evaluation),
              child: const Text('SCHEDULE_PAGE'),
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => TeachingEvaluationPage(
            webViewOverride: const SizedBox(key: Key('mock-webview')),
            canGoBackOverride: () => webViewBackSteps > 0,
            goBackOverride: () async {
              webViewBackSteps--;
            },
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('HOME_PAGE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SCHEDULE_PAGE'));
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(webViewBackSteps, 0);
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('SCHEDULE_PAGE'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('HOME_PAGE'), findsOneWidget);
  });

  testWidgets(
      'TeachingEvaluationPage cold-start falls back to home after WebView history ends',
      (tester) async {
    var webViewBackSteps = 1;
    final router = GoRouter(
      initialLocation: RoutePaths.evaluation,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => const Scaffold(body: Text('HOME_PAGE')),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => TeachingEvaluationPage(
            webViewOverride: const SizedBox(key: Key('mock-webview')),
            canGoBackOverride: () => webViewBackSteps > 0,
            goBackOverride: () async {
              webViewBackSteps--;
            },
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(webViewBackSteps, 0);
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('HOME_PAGE'), findsOneWidget);
  });

  testWidgets(
      'TeachingEvaluationPage cold-start offline mode falls back to home on system back',
      (tester) async {
    final router = GoRouter(
      initialLocation: RoutePaths.evaluation,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) => const Scaffold(body: Text('HOME_PAGE')),
        ),
        GoRoute(
          path: RoutePaths.evaluation,
          builder: (context, state) => const TeachingEvaluationPage(
            webViewOverride: SizedBox(key: Key('mock-webview')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOfflineBypassProvider.overrideWithValue(true),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('教學評量'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('HOME_PAGE'), findsOneWidget);
  });
}
