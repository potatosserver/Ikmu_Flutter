import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/services/class_reminder_service.dart';
import 'package:ikmu_flutter/core/ui/responsive.dart';
import 'package:ikmu_flutter/features/auth/pages/auto_login_welcome_page.dart';
import 'package:ikmu_flutter/features/auth/pages/login_page.dart';
import 'package:ikmu_flutter/features/courses/pages/my_schedule_page.dart';
import 'package:ikmu_flutter/features/irs/pages/irs_list_page.dart';
import 'package:ikmu_flutter/features/irs/providers/irs_providers.dart';
import 'package:ikmu_flutter/features/irs/services/irs_background_monitor_service.dart';
import 'package:ikmu_flutter/features/mail/models/mail_models.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_cache_store.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_providers.dart';
import 'package:ikmu_flutter/features/mail/services/kmu_mail_service.dart';
import 'package:ikmu_flutter/routing/app_router.dart';
import 'package:ikmu_flutter/shared/widgets/offline_locked_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage([Map<String, String>? initial])
      : data = <String, String>{...?initial};

  final Map<String, String> data;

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
      data[key];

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
      data.remove(key);
    } else {
      data[key] = value;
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
    data.remove(key);
  }
}

class _PendingLoginCall {
  _PendingLoginCall({
    required this.userId,
    required this.password,
  });

  final String userId;
  final String password;
  final Completer<LoginResponse> completer = Completer<LoginResponse>();
}

class _FakeAuthEndpoint extends AuthEndpoint {
  _FakeAuthEndpoint(super.client);

  final List<_PendingLoginCall> loginCalls = <_PendingLoginCall>[];
  final List<String> logoutTokens = <String>[];

  @override
  Future<LoginResponse> login({
    required String userId,
    required String password,
    String? fcmToken,
  }) {
    final call = _PendingLoginCall(userId: userId, password: password);
    loginCalls.add(call);
    return call.completer.future;
  }

  @override
  Future<ApiResponse> logout(String token) async {
    logoutTokens.add(token);
    return const ApiResponse(success: true, message: '已登出');
  }
}

class _FakeIrsEndpoint extends IrsEndpoint {
  _FakeIrsEndpoint(super.client);

  String? recordedUserId;

  @override
  set userId(String value) {
    recordedUserId = value;
    super.userId = value;
  }

  @override
  Future<List<IrsQuestionnaire>> getQuestionnaires() async =>
      const <IrsQuestionnaire>[];

  @override
  Future<List<IrsStudentClass>> getStudentClasses({String? userId}) async =>
      const <IrsStudentClass>[];

  @override
  Future<List<IrsStudentClass>> getCurrentClasses({
    String? userId,
    String? userType,
  }) async =>
      const <IrsStudentClass>[];
}

class _FakeCourseEndpoint extends CourseEndpoint {
  _FakeCourseEndpoint(super.client);

  Future<List<SemesterInfo>> getAllSemesters() async => const <SemesterInfo>[];

  Future<ScheduleData> getMySchedule({String? semester}) async =>
      const ScheduleData(semester: '', courses: <Course>[]);
}

class _FakeEndpoints extends Endpoints {
  _FakeEndpoints(super.client)
      : fakeAuth = _FakeAuthEndpoint(client),
        fakeIrs = _FakeIrsEndpoint(client),
        fakeCourse = _FakeCourseEndpoint(client);

  final _FakeAuthEndpoint fakeAuth;
  final _FakeIrsEndpoint fakeIrs;
  final _FakeCourseEndpoint fakeCourse;

  @override
  AuthEndpoint get auth => fakeAuth;

  @override
  IrsEndpoint get irs => fakeIrs;

  CourseEndpoint get course => fakeCourse;
}

class _TestRouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

class _DelayedHttpAdapter implements HttpClientAdapter {
  final List<Completer<ResponseBody>> _pending = <Completer<ResponseBody>>[];
  Completer<Completer<ResponseBody>>? _waiter;

  Future<Completer<ResponseBody>> nextRequest() {
    if (_pending.isNotEmpty) {
      return Future<Completer<ResponseBody>>.value(_pending.removeAt(0));
    }
    _waiter = Completer<Completer<ResponseBody>>();
    return _waiter!.future;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final c = Completer<ResponseBody>();
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      _waiter = null;
      waiter.complete(c);
    } else {
      _pending.add(c);
    }
    return c.future;
  }

  @override
  void close({bool force = false}) {}
}

LoginResponse _successResponse({
  String userId = '112000123',
  String userName = '高醫小明',
  String token = 'formal_token_abc',
}) {
  return LoginResponse(
    success: true,
    message: '登入成功',
    token: token,
    userInfo: UserProfile(
      userId: userId,
      userName: userName,
      userType: '學生',
      deptName: '醫學系',
    ),
  );
}

class _NoopMailService extends KmuMailService {
  @override
  Future<List<MailFolder>> listFolders(MailAccountConfig config) async =>
      const <MailFolder>[];

  @override
  Future<void> disconnect() async {}
}

ProviderContainer _createTestContainer({
  required _InMemorySecureStorage storage,
  required _FakeEndpoints endpoints,
  required List<({String userId, String password})> prewarmCalls,
}) {
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(storage),
      endpointsProvider.overrideWithValue(endpoints),
      kmuMailServiceProvider.overrideWithValue(_NoopMailService()),
      wacPrewarmSessionProvider.overrideWithValue(({
        required String userId,
        required String password,
      }) {
        prewarmCalls.add((userId: userId, password: password));
      }),
    ],
  );
  // authControllerProvider 為 autoDispose；如同正式 App 的 routerProvider 持續訂閱，避免測試中無監聽者即刻回收
  container.listen<AuthState>(authControllerProvider, (_, __) {});
  return container;
}

GoRouter _buildAuthFlowRouter(
  ProviderContainer container, {
  ClassReminderState reminder = const ClassReminderState(
    loaded: true,
    hasSeenWelcome: true,
    postLoginSetupDone: true,
  ),
}) {
  final refreshNotifier = _TestRouterRefreshNotifier();
  container.listen<AuthState>(authControllerProvider, (previous, next) {
    if (previous?.isLoggedIn != next.isLoggedIn ||
        previous?.isCheckingAutoLogin != next.isCheckingAutoLogin) {
      refreshNotifier.trigger();
    }
  });

  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => resolveAuthRedirect(
      auth: container.read(authControllerProvider),
      reminder: reminder,
      location: state.matchedLocation,
    ),
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const AutoLoginWelcomePage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final auth = ref.watch(authControllerProvider);
            return Scaffold(
              body: Column(
                children: <Widget>[
                  const Text('TEST_HOME_PAGE'),
                  Text('OFFLINE:${auth.isOfflineBypass}'),
                  Text('USER:${auth.userProfile?.userName ?? ''}'),
                  ElevatedButton(
                    onPressed: () => context.push(RoutePaths.schedule),
                    child: const Text('OPEN_SCHEDULE'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: RoutePaths.schedule,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final auth = ref.watch(authControllerProvider);
            return Scaffold(
              body: Column(
                children: <Widget>[
                  const Text('TEST_SCHEDULE_PAGE'),
                  Text('OFFLINE:${auth.isOfflineBypass}'),
                  Text('TOKEN:${auth.token ?? ''}'),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );
}

Widget _wrapRouterApp(ProviderContainer container, GoRouter router) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('zh', 'TW'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => ResponsiveLayout(child: child!),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('登入逾時與離線模式狀態機 (AuthController)', () {
    testWidgets('5 秒未回顯示離線選項，且底層登入請求不被取消', (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      // 讓初始 _tryAutoLogin 完成
      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);
      final loginFuture = notifier.login(
        userId: '112000123',
        password: 'secret',
        rememberMe: true,
      );
      await tester.pump();

      expect(endpoints.fakeAuth.loginCalls.length, 1);
      expect(container.read(authControllerProvider).isLoading, isTrue);
      expect(container.read(authControllerProvider).canEnterOffline, isFalse);
      expect(container.read(authControllerProvider).error, isNull);

      // 4 秒時尚未出現離線選項
      await tester.pump(const Duration(seconds: 4));
      expect(container.read(authControllerProvider).canEnterOffline, isFalse);
      expect(container.read(authControllerProvider).isLoading, isTrue);
      expect(container.read(authControllerProvider).error, isNull);

      // 滿 5 秒：顯示離線選項，但仍處於登入中、不進錯誤畫面
      await tester.pump(const Duration(seconds: 1));
      final at5s = container.read(authControllerProvider);
      expect(at5s.canEnterOffline, isTrue);
      expect(at5s.isLoading, isTrue);
      expect(at5s.isLoggedIn, isFalse);
      expect(at5s.error, isNull);

      // 等到第 12 秒才回應成功，證明原請求沒在 5 秒被放棄
      await tester.pump(const Duration(seconds: 7));
      expect(container.read(authControllerProvider).isLoading, isTrue);
      expect(container.read(authControllerProvider).error, isNull);

      endpoints.fakeAuth.loginCalls.single.completer
          .complete(_successResponse());
      expect(await loginFuture, isTrue);
      await tester.pump();

      final loggedIn = container.read(authControllerProvider);
      expect(loggedIn.isLoggedIn, isTrue);
      expect(loggedIn.isOfflineBypass, isFalse);
      expect(loggedIn.isLoading, isFalse);
      expect(loggedIn.canEnterOffline, isFalse);
      expect(loggedIn.token, 'formal_token_abc');
      expect(loggedIn.userProfile?.userName, '高醫小明');
      expect(endpoints.fakeIrs.recordedUserId, '112000123');
      expect(prewarmCalls.length, 1);
      expect(storage.data['kmutoken'], 'formal_token_abc');
    });

    testWidgets('5 秒後按離線進入，背景登入成功時自動升級為正式登入（含儲存、IRS userId、WAC 預熱）',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);
      final loginFuture = notifier.login(
        userId: '112000123',
        password: 'secret',
        rememberMe: true,
      );
      await tester.pump(const Duration(seconds: 5));
      expect(container.read(authControllerProvider).canEnterOffline, isTrue);

      // 按離線進入
      await notifier.enterOfflineBypass();
      await tester.pump();

      final offline = container.read(authControllerProvider);
      expect(offline.isLoggedIn, isTrue);
      expect(offline.isOfflineBypass, isTrue);
      expect(offline.isBackgroundLoginPending, isTrue);
      expect(offline.isLoading, isFalse);
      expect(offline.canEnterOffline, isFalse);
      expect(offline.token, isNull);
      expect(offline.userProfile?.userName, '離線模式');
      expect(container.read(isOfflineBypassProvider), isTrue);

      // 第 15 秒背景登入成功
      await tester.pump(const Duration(seconds: 10));
      endpoints.fakeAuth.loginCalls.single.completer
          .complete(_successResponse());
      expect(await loginFuture, isTrue);
      await tester.pump();

      final upgraded = container.read(authControllerProvider);
      expect(upgraded.isLoggedIn, isTrue);
      expect(upgraded.isOfflineBypass, isFalse);
      expect(upgraded.isBackgroundLoginPending, isFalse);
      expect(upgraded.backgroundLoginError, isNull);
      expect(upgraded.error, isNull);
      expect(upgraded.token, 'formal_token_abc');
      expect(upgraded.userProfile?.userName, '高醫小明');
      expect(upgraded.cachedProfile?.userName, '高醫小明');
      expect(container.read(isOfflineBypassProvider), isFalse);
      expect(endpoints.fakeIrs.recordedUserId, '112000123');
      expect(storage.data['kmutoken'], 'formal_token_abc');
      expect(storage.data['saved_user_id'], '112000123');
      expect(storage.data['saved_password'], 'secret');
      expect(storage.data['user_profile'], isNotNull);
      expect(prewarmCalls, hasLength(1));
      expect(prewarmCalls.single.userId, '112000123');
      expect(prewarmCalls.single.password, 'secret');
    });

    testWidgets('按離線進入後背景登入最終失敗，靜默留在離線模式不跳錯誤打斷', (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);
      final loginFuture = notifier.login(
        userId: '112000123',
        password: 'secret',
        rememberMe: false,
      );
      await tester.pump(const Duration(seconds: 5));
      await notifier.enterOfflineBypass();
      await tester.pump();

      expect(container.read(authControllerProvider).isOfflineBypass, isTrue);
      expect(
        container.read(authControllerProvider).isBackgroundLoginPending,
        isTrue,
      );

      // 背景登入在第 30 秒逾時失敗
      await tester.pump(const Duration(seconds: 25));
      endpoints.fakeAuth.loginCalls.single.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(await loginFuture, isFalse);
      await tester.pump();

      final afterFail = container.read(authControllerProvider);
      expect(afterFail.isLoggedIn, isTrue);
      expect(afterFail.isOfflineBypass, isTrue);
      expect(afterFail.isBackgroundLoginPending, isFalse);
      expect(afterFail.error, isNull);
      expect(afterFail.backgroundLoginError, contains('連線逾時'));
      expect(prewarmCalls, isEmpty);
    });

    testWidgets('沒按離線且真的逾時／連線錯誤才進錯誤並顯示離線入口；帳密錯誤(401)不誤導成逾時也不顯示離線入口',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);

      // 1) Dio receiveTimeout -> 顯示逾時錯誤 + 允許離線進入
      final timeoutFuture = notifier.login(
        userId: '112000123',
        password: 'secret',
      );
      await tester.pump(const Duration(seconds: 5));
      expect(container.read(authControllerProvider).canEnterOffline, isTrue);

      endpoints.fakeAuth.loginCalls.last.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(await timeoutFuture, isFalse);
      await tester.pump();

      final timeoutState = container.read(authControllerProvider);
      expect(timeoutState.isLoading, isFalse);
      expect(timeoutState.isLoggedIn, isFalse);
      expect(timeoutState.error, contains('學校伺服器連線逾時'));
      expect(timeoutState.canEnterOffline, isTrue);

      // 2) HTTP 401 帳密錯誤（就算超過 5 秒才回來，也要收起離線選項、不誤導成逾時）
      final authErrFuture = notifier.login(
        userId: '112000123',
        password: 'wrong',
      );
      await tester.pump(const Duration(seconds: 6));
      expect(container.read(authControllerProvider).canEnterOffline, isTrue);

      endpoints.fakeAuth.loginCalls.last.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: 'verify'),
            statusCode: 401,
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(await authErrFuture, isFalse);
      await tester.pump();

      final authErrState = container.read(authControllerProvider);
      expect(authErrState.isLoading, isFalse);
      expect(authErrState.isLoggedIn, isFalse);
      expect(authErrState.error, '帳號或密碼錯誤');
      expect(authErrState.canEnterOffline, isFalse);

      // 3) 校方 API 回傳 200 + result=false 密碼錯誤 -> 同樣不顯示離線選項
      final apiRejectFuture = notifier.login(
        userId: '112000123',
        password: 'wrong2',
      );
      await tester.pump();
      endpoints.fakeAuth.loginCalls.last.completer.complete(
        const LoginResponse(success: false, message: '帳號或密碼錯誤'),
      );
      expect(await apiRejectFuture, isFalse);
      await tester.pump();

      final apiRejectState = container.read(authControllerProvider);
      expect(apiRejectState.error, '帳號或密碼錯誤');
      expect(apiRejectState.canEnterOffline, isFalse);
    });

    testWidgets('競態防護：在背景登入未完成時登出，舊背景登入成功不得覆蓋登出狀態',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);
      final oldLoginFuture = notifier.login(
        userId: '112000123',
        password: 'secret',
        rememberMe: true,
      );
      await tester.pump(const Duration(seconds: 5));
      await notifier.enterOfflineBypass();
      await tester.pump();

      // 使用者在背景登入還沒回來時按下登出
      await notifier.logout();
      await tester.pump();
      expect(container.read(authControllerProvider).isLoggedIn, isFalse);
      expect(container.read(authControllerProvider).isOfflineBypass, isFalse);

      // 舊的背景登入此時才成功回應
      endpoints.fakeAuth.loginCalls.single.completer
          .complete(_successResponse(token: 'stale_token'));
      expect(await oldLoginFuture, isFalse);
      await tester.pump();

      final afterStale = container.read(authControllerProvider);
      expect(afterStale.isLoggedIn, isFalse);
      expect(afterStale.isOfflineBypass, isFalse);
      expect(afterStale.token, isNull);
      expect(afterStale.userProfile, isNull);
      expect(storage.data['kmutoken'], isNull);
      expect(prewarmCalls, isEmpty);
    });

    testWidgets('競態防護：離開離線並切換帳號重新登入，舊登入結果不得覆蓋新帳號狀態',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      container.read(authControllerProvider);
      await tester.pump();

      final notifier = container.read(authControllerProvider.notifier);

      // 帳號 A 登入中，5 秒後進離線
      final loginAFuture = notifier.login(
        userId: 'account_A',
        password: 'pwA',
        rememberMe: true,
      );
      await tester.pump(const Duration(seconds: 5));
      await notifier.enterOfflineBypass();
      await tester.pump();

      // 離開離線，改用帳號 B 重新登入
      notifier.exitOfflineBypass();
      final loginBFuture = notifier.login(
        userId: 'account_B',
        password: 'pwB',
        rememberMe: true,
      );
      await tester.pump();
      expect(endpoints.fakeAuth.loginCalls.length, 2);

      // 舊的帳號 A 請求先回來成功 -> 必須被忽略
      endpoints.fakeAuth.loginCalls[0].completer.complete(
        _successResponse(
          userId: 'account_A',
          userName: '舊帳號A',
          token: 'token_A',
        ),
      );
      expect(await loginAFuture, isFalse);
      await tester.pump();

      // 狀態必須仍停在帳號 B 登入中
      final midState = container.read(authControllerProvider);
      expect(midState.isLoading, isTrue);
      expect(midState.isLoggedIn, isFalse);
      expect(midState.userId, 'account_B');
      expect(midState.token, isNull);

      // 帳號 B 成功 -> 成為最終狀態
      endpoints.fakeAuth.loginCalls[1].completer.complete(
        _successResponse(
          userId: 'account_B',
          userName: '新帳號B',
          token: 'token_B',
        ),
      );
      expect(await loginBFuture, isTrue);
      await tester.pump();

      final finalState = container.read(authControllerProvider);
      expect(finalState.isLoggedIn, isTrue);
      expect(finalState.isOfflineBypass, isFalse);
      expect(finalState.userId, 'account_B');
      expect(finalState.userProfile?.userName, '新帳號B');
      expect(finalState.token, 'token_B');
      expect(endpoints.fakeIrs.recordedUserId, 'account_B');
      expect(prewarmCalls.map((c) => c.userId).toList(), <String>['account_B']);
    });

    test('KmuClient 競態與 HTTP 狀態碼：舊登入不覆寫 clearCredentials 後的標頭，401/503 分類正確',
        () async {
      final adapter = _DelayedHttpAdapter();
      final dio = Dio(
        BaseOptions(
          baseUrl: kKmuApiBaseUrl,
          validateStatus: (_) => true,
        ),
      )..httpClientAdapter = adapter;
      final client = KmuClient(dio);

      // 1) 舊登入未回前呼叫 clearCredentials -> 舊登入完成不得寫回 kmutoken
      final staleFuture = client.login(userId: '112000123', password: 'pw');
      final req1 = await adapter.nextRequest();
      client.clearCredentials();
      req1.complete(
        ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'result': 'true',
            'reason': 'ok',
            'items': <String, dynamic>{
              'token': 'stale_header_token',
              'userId': '112000123',
              'userName': '測試',
              'userType': '學生',
            },
          }),
          200,
        ),
      );
      await staleFuture;
      expect(dio.options.headers['kmutoken'], isNull);

      // 2) HTTP 401 -> 帳號或密碼錯誤（不可誤導為伺服器逾時或離線）
      final f401 = client.login(userId: '112000123', password: 'bad');
      final req401 = await adapter.nextRequest();
      req401.complete(
        ResponseBody.fromString('Unauthorized', 401),
      );
      final res401 = await f401;
      expect(res401['success'], isFalse);
      expect(res401['message'], '帳號或密碼錯誤');
      expect(
        AuthController.isOfflineEligibleErrorMessage(
          res401['message'] as String,
        ),
        isFalse,
      );

      // 3) HTTP 503 -> 伺服器暫時異常（允許離線進入）
      final f503 = client.login(userId: '112000123', password: 'pw');
      final req503 = await adapter.nextRequest();
      req503.complete(
        ResponseBody.fromString('Service Unavailable', 503),
      );
      final res503 = await f503;
      expect(res503['success'], isFalse);
      expect(res503['message'], contains('學校伺服器暫時異常 (503)'));
      expect(
        AuthController.isOfflineEligibleErrorMessage(
          res503['message'] as String,
        ),
        isTrue,
      );
    });
  });

  group('UI 與 GoRouter 整合（LoginPage / AutoLoginWelcomePage / 路由守衛）', () {
    testWidgets('冷啟動自動登入 splash：5 秒未回出現離線按鈕、點擊繞過守衛進首頁與課表頁、背景升級不踢走',
        (tester) async {
      const cachedProfile = UserProfile(
        userId: '112000123',
        userName: '快取小明',
        userType: '學生',
        deptName: '醫學系',
      );
      final storage = _InMemorySecureStorage(<String, String>{
        'kmutoken': 'old_token',
        'remember_me': 'true',
        'saved_user_id': '112000123',
        'saved_password': 'secret',
        'user_profile': jsonEncode(cachedProfile.toJson()),
      });
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      final router = _buildAuthFlowRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(_wrapRouterApp(container, router));
      await tester.pump();
      await tester.pump();

      // 停留在 splash，顯示快取歡迎詞，尚未出現離線按鈕
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);
      expect(find.textContaining('快取小明'), findsOneWidget);
      expect(find.text('以離線模式進入'), findsNothing);
      expect(endpoints.fakeAuth.loginCalls.length, 1);

      // 4 秒時仍不顯示離線按鈕
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('以離線模式進入'), findsNothing);

      // 滿 5 秒：splash 出現慢連線提示與離線按鈕，進度條持續存在
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('以離線模式進入'), findsOneWidget);

      // 點擊離線按鈕 -> 守衛不再擋在 splash，直接進首頁
      await tester.tap(find.text('以離線模式進入'));
      await tester.pumpAndSettle();

      expect(find.text('TEST_HOME_PAGE'), findsOneWidget);
      expect(find.text('OFFLINE:true'), findsOneWidget);
      expect(find.text('USER:快取小明'), findsOneWidget);

      // 使用者進一步點進課表頁
      await tester.tap(find.text('OPEN_SCHEDULE'));
      await tester.pumpAndSettle();
      expect(find.text('TEST_SCHEDULE_PAGE'), findsOneWidget);
      expect(find.text('OFFLINE:true'), findsOneWidget);

      // 背景自動登入在第 12 秒成功 -> 升級為正式登入，使用者留在課表頁不被打斷
      await tester.pump(const Duration(seconds: 7));
      endpoints.fakeAuth.loginCalls.single.completer.complete(
        _successResponse(
          userId: '112000123',
          userName: '正式小明',
          token: 'fresh_auto_token',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TEST_SCHEDULE_PAGE'), findsOneWidget);
      expect(find.text('OFFLINE:false'), findsOneWidget);
      expect(find.text('TOKEN:fresh_auto_token'), findsOneWidget);
      expect(container.read(authControllerProvider).userProfile?.userName, '正式小明');
    });

    testWidgets('冷啟動自動登入未按離線且最終逾時，回到登入頁顯示逾時錯誤與離線按鈕',
        (tester) async {
      final storage = _InMemorySecureStorage(<String, String>{
        'kmutoken': 'old_token',
        'remember_me': 'true',
        'saved_user_id': '112000123',
        'saved_password': 'secret',
      });
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      final router = _buildAuthFlowRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(_wrapRouterApp(container, router));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(AutoLoginWelcomePage), findsOneWidget);

      // 沒按離線，最終真的逾時
      endpoints.fakeAuth.loginCalls.single.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.textContaining('學校伺服器連線逾時'), findsOneWidget);
      expect(find.text('以離線模式進入'), findsOneWidget);
    });

    testWidgets('LoginPage 手動登入：滿 5 秒顯示離線按鈕、點擊進離線且背景失敗不打斷；401 不顯示離線按鈕',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      final router = _buildAuthFlowRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(_wrapRouterApp(container, router));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);

      // 填入帳密並送出
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '112000123');
      await tester.enterText(fields.at(1), 'wrong_pw');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      // 1) 401 帳密錯誤：顯示錯誤、不顯示離線按鈕
      endpoints.fakeAuth.loginCalls.last.completer.complete(
        const LoginResponse(success: false, message: '帳號或密碼錯誤'),
      );
      await tester.pumpAndSettle();
      expect(find.text('帳號或密碼錯誤'), findsOneWidget);
      expect(find.text('以離線模式進入'), findsNothing);

      // 2) 重試登入，等待 5 秒 -> 出現慢連線提示與離線按鈕
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.text('以離線模式進入'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      expect(find.text('以離線模式進入'), findsOneWidget);
      expect(find.textContaining('背景將繼續嘗試登入'), findsOneWidget);

      // 點擊離線進入 -> 進首頁
      await tester.ensureVisible(find.text('以離線模式進入'));
      await tester.tap(find.text('以離線模式進入'));
      await tester.pumpAndSettle();
      expect(find.text('TEST_HOME_PAGE'), findsOneWidget);
      expect(find.text('OFFLINE:true'), findsOneWidget);

      // 背景登入最終連線失敗 -> 留在首頁離線模式，不跳回登入頁
      endpoints.fakeAuth.loginCalls.last.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          type: DioExceptionType.connectionError,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TEST_HOME_PAGE'), findsOneWidget);
      expect(find.text('OFFLINE:true'), findsOneWidget);
      expect(container.read(authControllerProvider).error, isNull);
      expect(
        container.read(authControllerProvider).backgroundLoginError,
        contains('無法連線至學校伺服器'),
      );
    });
  });

  group('登出清理與靜默續簽回歸測試 (#1 / #2)', () {
    testWidgets(
        '#1 登出在所有子 Provider 活躍時無 CircularDependencyError，並清除信箱憑證、IRS 監控與課表',
        (tester) async {
      final storage = _InMemorySecureStorage(<String, String>{
        'kmu_mail_custom_email': 'custom@kmu.edu.tw',
        'kmu_mail_custom_password': 'custom_mail_password',
        'kmu_mail_imap_host': 'imap.kmu.edu.tw',
      });
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      // 同時掛載依賴 authControllerProvider 的三個子 Provider（重現原本 CircularDependencyError 條件）
      container.listen<IrsBackgroundMonitorState>(
        irsBackgroundMonitorProvider,
        (_, __) {},
      );
      container.listen<ScheduleState>(scheduleProvider, (_, __) {});
      container.listen<MailState>(mailProvider, (_, __) {});

      // 先登入正式帳號並設定 IRS 監控與信箱狀態
      final authNotifier = container.read(authControllerProvider.notifier);
      authNotifier.setAuthState(
        isLoggedIn: true,
        token: 'formal_token_1',
        userId: '112000123',
        password: 'secret',
        userProfile: const UserProfile(
          userId: '112000123',
          userName: '高醫小明',
          userType: '學生',
        ),
      );
      await tester.pump();

      final irsBg = container.read(irsBackgroundMonitorProvider.notifier);
      await irsBg.toggleCourse(
        const WatchedIrsCourse(
          classId: 'C101',
          className: '解剖學',
          teacherNo: 'T01',
          teacherName: '林教授',
        ),
      );
      await irsBg.setEnabled(enabled: true);
      expect(container.read(irsBackgroundMonitorProvider).enabled, isTrue);
      expect(
        container.read(irsBackgroundMonitorProvider).watchedCourses,
        hasLength(1),
      );

      // 儲存自訂信箱憑證
      final mailStore = MailCacheStore(storage: storage);
      await mailStore.saveCustomConfig(
        const MailAccountConfig(
          email: 'custom@kmu.edu.tw',
          password: 'custom_mail_password',
          displayName: '高醫小明',
        ),
      );
      expect(storage.data['kmu_mail_custom_email'], 'custom@kmu.edu.tw');

      // 執行登出：不得拋出 CircularDependencyError，且各項資料皆須清乾淨
      await authNotifier.logout();
      await tester.pump();
      await tester.pump(Duration.zero);

      expect(container.read(authControllerProvider).isLoggedIn, isFalse);
      expect(storage.data['kmu_mail_custom_email'], isNull);
      expect(storage.data['kmu_mail_custom_password'], isNull);
      expect(storage.data['kmu_mail_imap_host'], isNull);
      expect(container.read(mailProvider).config, isNull);
      expect(container.read(mailProvider).messages, isEmpty);
      expect(container.read(irsBackgroundMonitorProvider).enabled, isFalse);
      expect(
        container.read(irsBackgroundMonitorProvider).watchedCourses,
        isEmpty,
      );
      expect(container.read(scheduleProvider).courses, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('irs_bg_monitor_enabled'), isFalse);
      expect(prefs.getString('irs_bg_monitor_courses'), '[]');
    });

    testWidgets(
        '#2 refreshSession 靜默續簽與無課進 IRS 不得將 isLoggedIn 改為 false 踢回登入頁',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      final loggedInHistory = <bool>[];
      container.listen<AuthState>(authControllerProvider, (_, next) {
        loggedInHistory.add(next.isLoggedIn);
      });

      final authNotifier = container.read(authControllerProvider.notifier);
      authNotifier.setAuthState(
        isLoggedIn: true,
        token: 'initial_token',
        userId: '112000123',
        password: 'secret',
        userProfile: const UserProfile(
          userId: '112000123',
          userName: '高醫小明',
          userType: '學生',
        ),
      );
      loggedInHistory.clear();

      // 無課時 loadStudentClasses 會觸發靜默 refreshSession
      final loadFuture = container.read(irsProvider.notifier).loadStudentClasses();
      await tester.pump();
      expect(endpoints.fakeAuth.loginCalls, hasLength(1));
      // 刷新進行中 isLoggedIn 仍維持 true，不得被踢回登入頁
      expect(container.read(authControllerProvider).isLoggedIn, isTrue);

      endpoints.fakeAuth.loginCalls.single.completer.complete(
        _successResponse(token: 'refreshed_token_xyz'),
      );
      await loadFuture;
      await tester.pump();

      expect(loggedInHistory.every((v) => v == true), isTrue);
      expect(container.read(authControllerProvider).isLoggedIn, isTrue);
      expect(container.read(authControllerProvider).token, 'refreshed_token_xyz');

      // 即使靜默續簽失敗，也不得改寫 isLoggedIn 踢人
      final failFuture = authNotifier.refreshSession();
      await tester.pump();
      endpoints.fakeAuth.loginCalls.last.completer.completeError(
        DioException(
          requestOptions: RequestOptions(path: 'verify'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(await failFuture, isFalse);
      await tester.pump();
      expect(container.read(authControllerProvider).isLoggedIn, isTrue);
      expect(container.read(authControllerProvider).error, isNull);
    });

    testWidgets('#2 離線繞過模式開啟 IrsListPage 顯示 OfflineLockedView 且絕不呼叫 login 踢人',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final endpoints = _FakeEndpoints(KmuClient(Dio()));
      final prewarmCalls = <({String userId, String password})>[];
      final container = _createTestContainer(
        storage: storage,
        endpoints: endpoints,
        prewarmCalls: prewarmCalls,
      );
      addTearDown(container.dispose);

      final authNotifier = container.read(authControllerProvider.notifier);
      authNotifier.setAuthState(
        isLoggedIn: false,
        userId: '112000123',
        password: 'secret',
      );
      await authNotifier.enterOfflineBypass();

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
            home: ResponsiveLayout(child: IrsListPage()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(OfflineLockedView), findsOneWidget);
      expect(endpoints.fakeAuth.loginCalls, isEmpty);
      expect(container.read(authControllerProvider).isLoggedIn, isTrue);
      expect(container.read(authControllerProvider).isOfflineBypass, isTrue);
    });
  });
}
