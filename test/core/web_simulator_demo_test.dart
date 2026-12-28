import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/api/services/wac_gate_qr_service.dart';
import 'package:ikmu_flutter/core/api/services/wac_grades_service.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/calendar/pages/calendar_page.dart';
import 'package:ikmu_flutter/features/campus_info/pages/news_page.dart';
import 'package:ikmu_flutter/features/campus_info/providers/news_providers.dart';
import 'package:ikmu_flutter/features/courses/pages/my_schedule_page.dart';
import 'package:ikmu_flutter/features/courses/pages/wac_grades_page.dart';
import 'package:ikmu_flutter/features/home/pages/home_page.dart';
import 'package:ikmu_flutter/features/home/widgets/digital_student_id_dialog.dart';
import 'package:ikmu_flutter/features/irs/pages/irs_history_page.dart';
import 'package:ikmu_flutter/features/irs/providers/irs_providers.dart';
import 'package:ikmu_flutter/features/mail/models/mail_models.dart';
import 'package:ikmu_flutter/features/mail/pages/mail_inbox_page.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_demo_data.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_providers.dart';
import 'package:ikmu_flutter/features/settings/pages/account_center_page.dart';
import 'package:ikmu_flutter/shared/pages/in_app_webview_page.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ForbidNetworkAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    throw StateError('示範模式不得發送真實網路請求: ${options.method} ${options.uri}');
  }

  @override
  void close({bool force = false}) {}
}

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

Widget _wrapTestApp({
  required ProviderContainer container,
  required Widget home,
}) {
  return UncontrolledProviderScope(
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
      home: home,
    ),
  );
}

ProviderContainer _createDemoContainer(_ForbidNetworkAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: kKmuApiBaseUrl))
    ..httpClientAdapter = adapter;
  final weatherDio = Dio()..httpClientAdapter = adapter;
  final storage = _InMemorySecureStorage();

  return ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(dio),
      weatherServiceProvider.overrideWithValue(WeatherService(dio: weatherDio)),
      secureStorageProvider.overrideWithValue(storage),
      authControllerProvider.overrideWith(_DemoAuthController.new),
      wacPrewarmSessionProvider.overrideWithValue(({
        required String userId,
        required String password,
      }) {}),
    ],
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_TW');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('ReviewDemoAccount 與 MailDemoData 完整性與跨頁一致性', () {
    test('示範個人資料、顯示學號與天氣資料欄位齊全', () {
      expect(ReviewDemoAccount.isDemoUser(ReviewDemoAccount.userId), isTrue);
      expect(
        ReviewDemoAccount.isDemoUser(ReviewDemoAccount.demoStudentId),
        isTrue,
      );
      expect(
        ReviewDemoAccount.displayStudentId(
          ReviewDemoAccount.userId,
          ReviewDemoAccount.demoProfile,
        ),
        ReviewDemoAccount.demoStudentId,
      );
      expect(ReviewDemoAccount.demoProfile.userName, isNotEmpty);
      expect(ReviewDemoAccount.demoProfile.deptName, isNotEmpty);
      expect(ReviewDemoAccount.demoProfile.grade, isNotEmpty);
      expect(ReviewDemoAccount.demoProfile.email, 'u115000001@kmu.edu.tw');

      final dayWeather = ReviewDemoAccount.demoWeatherData(
        now: DateTime(2026, 12, 28, 10, 0),
      );
      final nightWeather = ReviewDemoAccount.demoWeatherData(
        now: DateTime(2026, 12, 28, 22, 0),
      );
      expect(dayWeather.isDay, isTrue);
      expect(nightWeather.isDay, isFalse);
      expect(dayWeather.temperature, greaterThan(0));
    });

    test('示範課表、課程詳情與歷年成績（115-1 / 114-2 / 114-1）互相一致', () {
      const schedule = ReviewDemoAccount.demoScheduleData;
      expect(schedule.semester, ReviewDemoAccount.currentSemesterId);
      expect(schedule.courses.length, greaterThanOrEqualTo(7));
      // 週一至週五皆有排課
      final weekdays = schedule.courses.map((c) => c.weekday).toSet();
      expect(weekdays, containsAll(<int>[1, 2, 3, 4, 5]));

      for (final course in schedule.courses) {
        final detail = ReviewDemoAccount.demoCourseDetail(course);
        expect(detail['cono'], isNotEmpty);
        expect(detail['teafnam'], isNotEmpty);
        expect(detail['outline'], isA<List>());
        expect(detail['outline'] as List, isNotEmpty);
        expect(detail['textbook'], isA<List>());
        expect(detail['textbook'] as List, isNotEmpty);
      }

      final report = ReviewDemoAccount.demoGradesReport();
      expect(report.semesters.length, greaterThanOrEqualTo(3));
      expect(report.courses.length, greaterThanOrEqualTo(15));

      final currentSemGrades = report.courses
          .where((c) => c.semester == ReviewDemoAccount.currentSemesterId)
          .toList();
      expect(currentSemGrades.length, schedule.courses.length);
      for (final c in schedule.courses) {
        expect(
          currentSemGrades.any((g) => g.courseName == c.name),
          isTrue,
          reason: '115-1 成績應包含課表課程：${c.name}',
        );
      }
      // 應涵蓋必修、選修、通識三類
      final categories = currentSemGrades.map((c) => c.category).toSet();
      expect(categories, containsAll(<String>['必修', '選修', '通識']));
    });

    test('示範新聞涵蓋三大分類、使用相對日期，且詳情查找涵蓋全部分類', () {
      final fakeNow = DateTime(2026, 12, 28, 12, 0);
      for (final code in NewsCategoryCode.all) {
        final items = ReviewDemoAccount.demoNewsByCategory(code, now: fakeNow);
        expect(items, isNotEmpty, reason: '分類 $code 不得為空');
        for (final item in items) {
          expect(item.id, isNotEmpty);
          expect(item.title, isNotEmpty);
          expect(item.content, isNotNull);
          expect(item.content!.trim(), isNotEmpty);
          final parsedDate = DateTime.tryParse(item.publishDate);
          expect(parsedDate, isNotNull);
          expect(
            fakeNow.difference(parsedDate!).inDays,
            inInclusiveRange(0, 14),
            reason: '新聞日期應相對於今天產生',
          );

          final detail = ReviewDemoAccount.demoNewsDetail(
            item.id,
            now: fakeNow,
          );
          expect(detail.id, item.id);
          expect(detail.title, item.title);
        }
      }
    });

    test('示範行事曆當月必含今日事件，且其他月份亦有活動', () {
      final fakeNow = DateTime(2026, 12, 28, 12, 0);
      final currentMonthEvents = ReviewDemoAccount.demoCalendarEvents(
        DateTime(2026, 12, 1),
        now: fakeNow,
      );
      expect(
        currentMonthEvents.any((e) => e.date == '2026-12-28'),
        isTrue,
        reason: '當月示範行事曆應包含今日（2026-12-28）活動',
      );

      final nextMonthEvents = ReviewDemoAccount.demoCalendarEvents(
        DateTime(2027, 1, 1),
        now: fakeNow,
      );
      expect(nextMonthEvents.length, greaterThanOrEqualTo(4));
    });

    test('示範 IRS 課程、即時題、歷史作答／提問與試卷詳情欄位齊全且日期相對今天', () {
      final fakeNow = DateTime(2026, 12, 28, 12, 0);
      expect(ReviewDemoAccount.demoIrsClasses.length, greaterThanOrEqualTo(3));

      for (final cls in ReviewDemoAccount.demoIrsClasses) {
        final liveQ = ReviewDemoAccount.demoIrsRealtimeQuestion(cls.id);
        expect(liveQ.id, isNotEmpty);
        expect(liveQ.content, isNotEmpty);
        expect(liveQ.options, isNotEmpty);

        final answers = ReviewDemoAccount.demoIrsAnswerRecords(
          cls.id,
          now: fakeNow,
        );
        expect(answers.length, greaterThanOrEqualTo(3));
        for (final rec in answers) {
          expect(rec.questionId, isNotEmpty);
          expect(rec.cono, cls.id);
          expect(rec.ansTime, isNotNull);
          expect(rec.ansTime, isNotEmpty);
          expect(rec.totalScore, greaterThan(0));
        }
        final examRecord = answers.firstWhere((r) => r.isExamPaper);
        final examDetail = ReviewDemoAccount.demoIrsExamDetail(examRecord);
        expect(examDetail.subquList.length, greaterThanOrEqualTo(2));

        final asks = ReviewDemoAccount.demoIrsAskRecords(cls.id, now: fakeNow);
        expect(asks, isNotEmpty);
        for (final ask in asks) {
          expect(ask.isAskRecord, isTrue);
          expect(ask.askDesc, isNotEmpty);
          expect(ask.askTime, isNotEmpty);
        }
      }
    });

    test('示範信箱各資料夾徽章數量與信件庫一致，且帳號與 demoProfile 一致', () {
      final now = DateTime(2026, 12, 28, 12, 0);
      final messages = MailDemoData.initialMessages(now);
      final folders = MailDemoData.buildFoldersFromMessages(messages);

      expect(MailDemoData.demoEmail, ReviewDemoAccount.demoProfile.email);
      expect(MailDemoData.demoDisplayName, ReviewDemoAccount.demoProfile.userName);

      final inbox = folders.firstWhere((f) => f.type == MailFolderType.inbox);
      final inboxMsgs = messages.where((m) => m.mailboxPath == 'INBOX').toList();
      expect(inbox.totalCount, inboxMsgs.length);
      expect(
        inbox.unreadCount,
        inboxMsgs.where((m) => !m.isRead).length,
      );
      expect(inbox.unreadCount, greaterThan(0));

      final drafts = folders.firstWhere((f) => f.type == MailFolderType.drafts);
      expect(
        drafts.totalCount,
        messages.where((m) => m.mailboxPath == 'Drafts').length,
      );
      expect(drafts.totalCount, greaterThan(0));

      final sent = folders.firstWhere((f) => f.type == MailFolderType.sent);
      expect(
        sent.totalCount,
        messages.where((m) => m.mailboxPath == 'Sent').length,
      );
      expect(sent.totalCount, greaterThan(0));

      final trash = folders.firstWhere((f) => f.type == MailFolderType.trash);
      expect(
        trash.totalCount,
        messages.where((m) => m.mailboxPath == 'Trash').length,
      );
      expect(trash.totalCount, greaterThan(0));
    });
  });

  group('示範模式不呼叫任何真實校方或外部 API', () {
    test('KmuClient、Endpoints、Weather、WAC、News、IRS、Mail 皆零真實請求', () async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      // 1. KmuClient 在示範帳號下透過 login() 自動設定 _currentUserId，並攔截 GET / POST / postWithOptions
      final client = container.read(kmuClientProvider);
      final loginRes = await client.login(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
      );
      expect(loginRes['success'], isTrue);
      final getRes = await client.get(ApiEndpoints.newsList);
      expect(getRes['success'], isFalse);
      final postRes = await client.post(ApiEndpoints.myClass);
      expect(postRes['success'], isFalse);
      final postOptRes = await client.postWithOptions(
        ApiEndpoints.irsMqttSend,
        data: const <String, dynamic>{'topic': 'test'},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      expect(postOptRes['success'], isFalse);
      await client.logout();

      // 1b. AuthController.login 走示範分支也會同步設定 KmuClient 憑證，攔截後續請求
      final authContainer = ProviderContainer(
        overrides: [
          dioProvider.overrideWithValue(
            Dio(BaseOptions(baseUrl: kKmuApiBaseUrl))..httpClientAdapter = adapter,
          ),
          secureStorageProvider.overrideWithValue(_InMemorySecureStorage()),
          wacPrewarmSessionProvider.overrideWithValue(({
            required String userId,
            required String password,
          }) {}),
        ],
      );
      addTearDown(authContainer.dispose);
      authContainer.listen<AuthState>(authControllerProvider, (_, __) {});
      final demoLoginOk = await authContainer.read(authControllerProvider.notifier).login(
            userId: ReviewDemoAccount.userId,
            password: ReviewDemoAccount.password,
          );
      expect(demoLoginOk, isTrue);
      final authClientPostOpt = await authContainer
          .read(kmuClientProvider)
          .postWithOptions(ApiEndpoints.irsMqttSend);
      expect(authClientPostOpt['success'], isFalse);

      // 1c. InAppWebViewPage 自動登入守衛：示範帳號與 Web 模擬器絕不送出假帳密到校方網站
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: 'https://wac.kmu.edu.tw/loginnew.php',
          credentials: const <String, String>{
            'userId': ReviewDemoAccount.userId,
            'password': ReviewDemoAccount.password,
          },
          isWebSimulatorOverride: false,
        ),
        isNull,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: 'https://wm.kmu.edu.tw/moocs/index.php',
          credentials: const <String, String>{
            'userId': ReviewDemoAccount.demoStudentId,
            'password': ReviewDemoAccount.password,
          },
          isWebSimulatorOverride: false,
        ),
        isNull,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: 'https://wac.kmu.edu.tw/loginnew.php',
          explicit: const WebAutoLoginConfig(
            allowedHost: 'wac.kmu.edu.tw',
            requiredPathPrefix: '/loginnew.php',
            userId: ReviewDemoAccount.userId,
            password: ReviewDemoAccount.password,
          ),
          isWebSimulatorOverride: false,
        ),
        isNull,
      );
      expect(
        InAppWebViewPage.resolveAutoLoginConfig(
          rawUrl: 'https://wac.kmu.edu.tw/loginnew.php',
          credentials: const <String, String>{
            'userId': '112000123',
            'password': 'real_password',
          },
          isWebSimulatorOverride: true,
        ),
        isNull,
      );
      final realWacCfg = InAppWebViewPage.resolveAutoLoginConfig(
        rawUrl: 'https://wac.kmu.edu.tw/loginnew.php',
        credentials: const <String, String>{
          'userId': '112000123',
          'password': 'real_password',
        },
        isWebSimulatorOverride: false,
      );
      expect(realWacCfg, isNotNull);
      expect(realWacCfg!.strategy, WebAutoLoginStrategy.wac);
      expect(realWacCfg.userId, '112000123');

      // 2. 密碼重設在示範帳號下不打 MyKMU
      final resetRes = await container
          .read(endpointsProvider)
          .auth
          .requestPasswordReset(esno: ReviewDemoAccount.demoStudentId);
      expect(resetRes.success, isTrue);

      // 3. WeatherService / WeatherNotifier 不打 Open-Meteo
      await container.read(weatherProvider.notifier).fetchWeather();
      expect(container.read(weatherProvider).data, isNotNull);

      // 4. WAC 成績與門禁 QR／系級不打 wac.kmu.edu.tw
      final grades = await WacGradesService.instance.fetchGrades(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
        forceRefresh: true,
      );
      expect(grades.semesters, isNotEmpty);
      expect(grades.courses, isNotEmpty);

      final qr = await WacGateQrService.instance.fetchGateQr(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
      );
      expect(qr.qrData, isNotEmpty);

      final deptGrade = await WacGateQrService.instance.fetchStudentDeptGrade(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
      );
      expect(deptGrade, ReviewDemoAccount.demoDeptGrade);

      final cookies = await WacGateQrService.instance.ensureSessionCookieHeader(
        userId: ReviewDemoAccount.userId,
        password: ReviewDemoAccount.password,
      );
      expect(cookies, isEmpty);

      // 5. NewsNotifier 不打 mbms
      final newsNotifier = container.read(newsProvider.notifier);
      for (final code in NewsCategoryCode.all) {
        await newsNotifier.loadCategory(code, forceRefresh: true);
        expect(
          container.read(newsProvider).categoryState(code).items,
          isNotEmpty,
        );
      }
      final detail = await newsNotifier.fetchDetail('demo_aa_1');
      expect(detail?.id, 'demo_aa_1');

      // 6. IrsNotifier 全部操作不打 mbms
      final irsNotifier = container.read(irsProvider.notifier);
      await irsNotifier.loadQuestionnaires();
      await irsNotifier.loadQuestionnaireDetail('demo_q_python_quiz');
      await irsNotifier.loadStudentClasses();
      await irsNotifier.loadCurrentClasses();
      await irsNotifier.loadAnswerRecords('DEMO_PY202');
      await irsNotifier.loadAskRecords('DEMO_PY202');
      final examRec = container
          .read(irsProvider)
          .answerRecords
          .firstWhere((r) => r.isExamPaper);
      await irsNotifier.loadExamDetail(examRec);
      expect(container.read(irsProvider).examDetail?.subquList, isNotEmpty);
      expect(
        await irsNotifier.submitPaperFill(
          classId: 'DEMO_PY202',
          studentId: ReviewDemoAccount.demoStudentId,
          teacherNo: 'T002',
          secno: '1004',
          username: ReviewDemoAccount.demoProfile.userName,
          answers: const <String>['A'],
        ),
        isTrue,
      );
      expect(
        await irsNotifier.sendMqttMessage(
          topic: 'demo',
          msg: '{}',
          quid: 'q1',
        ),
        isTrue,
      );
      expect(
        await irsNotifier.sendAbnormal(
          quid: 'q1',
          status: '1',
          studentId: ReviewDemoAccount.demoStudentId,
        ),
        isTrue,
      );

      // 7. MailNotifier 離線示範操作與未讀數同步
      final mailNotifier = container.read(mailProvider.notifier);
      await mailNotifier.initialize(forceReload: true);
      final initialUnread = container.read(mailProvider).inboxUnreadCount;
      expect(initialUnread, 2);
      final firstUnread =
          container.read(mailProvider).messages.firstWhere((m) => !m.isRead);
      await mailNotifier.setReadStatus(<int>[firstUnread.uid], isRead: true);
      expect(container.read(mailProvider).inboxUnreadCount, initialUnread - 1);
      // 再次 initialize 不應把已讀狀態重置成舊數字
      await mailNotifier.initialize();
      expect(container.read(mailProvider).inboxUnreadCount, initialUnread - 1);

      // 確認整個過程零網路請求
      expect(adapter.requests, isEmpty);
    });
  });

  group('主要頁面在示範模式下可正確渲染且不拋錯', () {
    testWidgets('HomePage 顯示示範姓名、示範學號 115000001、天氣與信箱未讀數', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrapTestApp(container: container, home: const HomePage()));
      await tester.pumpAndSettle();

      expect(find.textContaining('高醫體驗生'), findsOneWidget);
      expect(find.textContaining('115000001'), findsOneWidget);
      expect(find.textContaining('27°C'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('WacGradesPage 渲染示範學期摘要與科目成績', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(container: container, home: const WacGradesPage()),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('88.67'), findsOneWidget);
      expect(find.textContaining('基礎醫學英文 (EAP)'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('NewsPage 渲染示範校園公告並可切換分類', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(container: container, home: const NewsPage()),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('智慧醫療與生成式 AI'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('MySchedulePage 渲染示範課表課程', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      // 測試環境 Ahem 字型為等寬方塊字，略縮文字比例以避免時間欄換行干擾
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(900, 1200),
            textScaler: TextScaler.linear(0.65),
          ),
          child: _wrapTestApp(
            container: container,
            home: const MySchedulePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(scheduleProvider).courses.length, 8);
      expect(find.textContaining('Python 程式設計 (II)'), findsWidgets);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('MailInboxPage 渲染示範收件匣信件', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(container: container, home: const MailInboxPage()),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.textContaining('115 學年度第 1 學期期中考週時程公告'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('AccountCenterPage 顯示一致的示範學號、系級與信箱', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(
          container: container,
          home: AccountCenterPage(
            onResetPassword: (_) {},
            onClearCache: (_) {},
            onClearAllData: (_) {},
            onLogout: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('高醫體驗生'), findsWidgets);
      expect(find.text('115000001'), findsOneWidget);
      expect(find.text('醫學資訊學系'), findsOneWidget);
      expect(find.text('u115000001@kmu.edu.tw'), findsWidgets);
      expect(find.text('u115000001@gap.kmu.edu.tw'), findsOneWidget);
      expect(find.textContaining('demo_reviewer'), findsNothing);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('showDigitalStudentIdDialog 在示範帳號含 grade 時正常開啟不拋錯',
        (tester) async {
      const channel = MethodChannel('com.potatossever.ikmuplus/irs_monitor');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => null);
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(
          container: container,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showDigitalStudentIdDialog(
                    ctx,
                    userId: ReviewDemoAccount.demoStudentId,
                    password: ReviewDemoAccount.password,
                    userName: ReviewDemoAccount.demoProfile.userName,
                    deptName: ReviewDemoAccount.demoProfile.deptName ?? '',
                    grade: ReviewDemoAccount.demoProfile.grade ?? '',
                    isEn: false,
                  ),
                  child: const Text('OPEN_ID'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OPEN_ID'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('高醫體驗生'), findsOneWidget);
      expect(find.text('醫學資訊學系'), findsOneWidget);
      expect(find.text('2 年級'), findsOneWidget);
      expect(find.textContaining('115000001'), findsOneWidget);
      expect(adapter.requests, isEmpty);

      // 關閉對話框以釋放 1 秒倒數計時器
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('CalendarPage 渲染當月示範活動且無網路請求', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(container: container, home: const CalendarPage()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CalendarPage), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('IrsHistoryPage 載入示範課程並可顯示作答與提問紀錄', (tester) async {
      final adapter = _ForbidNetworkAdapter();
      final container = _createDemoContainer(adapter);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapTestApp(container: container, home: const IrsHistoryPage()),
      );
      await tester.pumpAndSettle();

      final irsState = container.read(irsProvider);
      expect(irsState.studentClasses.length, greaterThanOrEqualTo(3));
      expect(adapter.requests, isEmpty);
    });
  });
}
