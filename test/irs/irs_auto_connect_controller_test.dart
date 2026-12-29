import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/core/auth/review_demo_account.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/services/notification_service.dart';
import 'package:ikmu_flutter/core/ui/responsive.dart';
import 'package:ikmu_flutter/features/irs/controllers/irs_auto_connect_controller.dart';
import 'package:ikmu_flutter/features/irs/pages/irs_list_page.dart';
import 'package:ikmu_flutter/features/irs/providers/irs_providers.dart';
import 'package:ikmu_flutter/features/irs/services/irs_background_monitor_service.dart';
import 'package:ikmu_flutter/features/irs/services/irs_live_session_manager.dart';
import 'package:ikmu_flutter/features/irs/widgets/irs_list_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  group('IrsAutoConnectController', () {
    test('背景監控命中現有課程與教師，正確帶出 seqno 並標記自動連線', () async {
      final controller = IrsAutoConnectController();
      final classes = <IrsStudentClass>[
        const IrsStudentClass(id: 'C101', name: '解剖學'),
      ];
      final teachers = <IrsRealtimeTeacher>[
        const IrsRealtimeTeacher(id: 'T01', name: '林教授', seqno: '0007788'),
        const IrsRealtimeTeacher(id: 'T02', name: '陳教授', seqno: '0009999'),
      ];

      final res = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': true,
          'isConnected': true,
          'activeClassId': 'C101',
          'activeTeacherNo': 'T01',
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: classes,
        loadTeachers: (classId) async {
          expect(classId, 'C101');
          return teachers;
        },
      );

      expect(res, isNotNull);
      expect(res!.selectedClassId, 'C101');
      expect(res.selectedTeacherNo, 'T01');
      expect(res.seqno, '0007788');
      expect(res.classes.length, 1);
      expect(res.teachers.length, 2);
      expect(res.shouldAutoConnect, isTrue);
    });

    test('activeClassId 與 activeTeacherNo 含前後空白時自動 trim；純空白或未啟用則略過', () async {
      final controller = IrsAutoConnectController();

      // 純空白 activeClassId 視為無效
      final blankRes = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': true,
          'activeClassId': '   ',
          'activeTeacherNo': ' T01 ',
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: const <IrsStudentClass>[],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[],
      );
      expect(blankRes, isNull);

      // 均未啟用則略過
      final inactiveRes = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': false,
          'isConnected': false,
          'manualActive': false,
          'activeClassId': 'C101',
          'activeTeacherNo': 'T01',
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: const <IrsStudentClass>[],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[],
      );
      expect(inactiveRes, isNull);

      // 前後空白正確 trim 並比對 watchedCourses
      final trimmedRes = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'manualActive': true,
          'activeClassId': '  C202  ',
          'activeTeacherNo': '  T22 ',
        },
        watchedCourses: const <WatchedIrsCourse>[
          WatchedIrsCourse(
            classId: ' C202 ',
            className: '  生理學  ',
            teacherNo: ' T22 ',
            teacherName: '  王教授  ',
          ),
        ],
        existingClasses: const <IrsStudentClass>[
          IrsStudentClass(id: 'C202', name: '生理學'),
        ],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[
          IrsRealtimeTeacher(id: 'T22', name: '王教授', seqno: 'SEQ22'),
        ],
      );

      expect(trimmedRes, isNotNull);
      expect(trimmedRes!.selectedClassId, 'C202');
      expect(trimmedRes.selectedTeacherNo, 'T22');
      expect(trimmedRes.seqno, 'SEQ22');
    });

    test('背景狀態缺少 teacherNo 時依序 fallback 至 watchedCourses 與已選教師', () async {
      final controller = IrsAutoConnectController();

      // 1. watchedCourses fallback
      final viaWatched = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': true,
          'activeClassId': 'C301',
          'activeTeacherNo': '   ',
        },
        watchedCourses: const <WatchedIrsCourse>[
          WatchedIrsCourse(
            classId: 'C301',
            className: '藥理學',
            teacherNo: ' T301 ',
            teacherName: '張教授',
          ),
        ],
        existingClasses: const <IrsStudentClass>[
          IrsStudentClass(id: 'C301', name: '藥理學'),
        ],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[
          IrsRealtimeTeacher(id: 'T300', name: '其他教授'),
          IrsRealtimeTeacher(id: 'T301', name: '張教授', seqno: 'SEQ301'),
        ],
      );
      expect(viaWatched?.selectedTeacherNo, 'T301');
      expect(viaWatched?.seqno, 'SEQ301');

      // 2. 已選同課程的 currentSelectedTeacherNo fallback
      final viaSelected = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isConnected': true,
          'activeClassId': 'C302',
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: const <IrsStudentClass>[
          IrsStudentClass(id: 'C302', name: '病理學'),
        ],
        currentSelectedClassId: 'C302',
        currentSelectedTeacherNo: 'T302',
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[
          IrsRealtimeTeacher(id: 'T302', name: '李教授', seqno: 'SEQ302'),
        ],
      );
      expect(viaSelected?.selectedTeacherNo, 'T302');
      expect(viaSelected?.seqno, 'SEQ302');
    });

    test('課程清單與教師清單缺漏時自動補課程／補教師 fallback（優先用 watched 名稱，否則用 ID）', () async {
      final controller = IrsAutoConnectController();
      List<IrsStudentClass>? callbackClasses;

      final withWatchedNames = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': true,
          'activeClassId': 'C401',
          'activeTeacherNo': 'T401',
        },
        watchedCourses: const <WatchedIrsCourse>[
          WatchedIrsCourse(
            classId: 'C401',
            className: '微免學',
            teacherNo: 'T401',
            teacherName: '周教授',
          ),
        ],
        existingClasses: const <IrsStudentClass>[
          IrsStudentClass(id: 'C999', name: '其他課程'),
        ],
        onFallbackClassesReady: (list) => callbackClasses = list,
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[],
      );

      expect(callbackClasses, isNotNull);
      expect(callbackClasses!.first.id, 'C401');
      expect(callbackClasses!.first.name, '微免學');
      expect(withWatchedNames, isNotNull);
      expect(withWatchedNames!.teachers.first.id, 'T401');
      expect(withWatchedNames.teachers.first.name, '周教授');
      expect(withWatchedNames.shouldAutoConnect, isTrue);

      // 無 watchedCourses 時退回 ID
      final idFallback = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async => <String, dynamic>{
          'isRunning': true,
          'activeClassId': 'C402',
          'activeTeacherNo': 'T402',
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: const <IrsStudentClass>[],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[],
      );

      expect(idFallback, isNotNull);
      expect(idFallback!.classes.first.name, 'C402');
      expect(idFallback.teachers.first.name, 'T402');
    });

    test('runAutoConnectGuarded 防重入：併發第二次被擋下，結束與例外後皆自動釋放鎖', () async {
      final controller = IrsAutoConnectController();
      final gate = Completer<void>();
      var runCount = 0;
      final transitions = <bool>[];

      final firstFuture = controller.runAutoConnectGuarded(
        () async {
          runCount++;
          await gate.future;
        },
        onStateChanged: ({required bool isAutoConnecting}) =>
            transitions.add(isAutoConnecting),
      );

      expect(controller.isAutoConnecting, isTrue);

      // 連線期間嘗試重入與背景同步都必須被擋下
      final secondAccepted = await controller.runAutoConnectGuarded(() async {
        runCount++;
      });
      expect(secondAccepted, isFalse);

      var statusFetched = false;
      final blockedSync = await controller.resolveBackgroundMonitorSync(
        isConnected: false,
        isSubscribed: false,
        fetchMonitorStatus: () async {
          statusFetched = true;
          return <String, dynamic>{'isRunning': true, 'activeClassId': 'C1'};
        },
        watchedCourses: const <WatchedIrsCourse>[],
        existingClasses: const <IrsStudentClass>[],
        loadTeachers: (_) async => const <IrsRealtimeTeacher>[],
      );
      expect(blockedSync, isNull);
      expect(statusFetched, isFalse);

      gate.complete();
      expect(await firstFuture, isTrue);
      expect(runCount, 1);
      expect(controller.isAutoConnecting, isFalse);
      expect(transitions, <bool>[true, false]);

      // 例外後仍須釋放鎖
      await expectLater(
        controller.runAutoConnectGuarded(() async {
          throw StateError('connect failed');
        }),
        throwsStateError,
      );
      expect(controller.isAutoConnecting, isFalse);
    });

    test('resolvePreferredTeacher 遵循 指定 > watchedCourses > 單一教師 優先順序', () {
      const teachers = <IrsRealtimeTeacher>[
        IrsRealtimeTeacher(id: 'T1', name: '甲'),
        IrsRealtimeTeacher(id: 'T2', name: '乙'),
      ];
      const watched = <WatchedIrsCourse>[
        WatchedIrsCourse(
          classId: 'C1',
          className: '課一',
          teacherNo: 'T2',
          teacherName: '乙',
        ),
      ];

      // 優先指定教師
      expect(
        IrsAutoConnectController.resolvePreferredTeacher(
          classId: 'C1',
          teachers: teachers,
          watchedCourses: watched,
          preferredTeacherNo: ' T1 ',
        ),
        'T1',
      );
      // 其次 watchedCourses
      expect(
        IrsAutoConnectController.resolvePreferredTeacher(
          classId: 'C1',
          teachers: teachers,
          watchedCourses: watched,
        ),
        'T2',
      );
      // 多位教師且無偏好 -> null
      expect(
        IrsAutoConnectController.resolvePreferredTeacher(
          classId: 'C2',
          teachers: teachers,
          watchedCourses: watched,
        ),
        isNull,
      );
      // 僅一位教師 -> 自動選取
      expect(
        IrsAutoConnectController.resolvePreferredTeacher(
          classId: 'C2',
          teachers: const <IrsRealtimeTeacher>[
            IrsRealtimeTeacher(id: 'T9', name: '唯一'),
          ],
          watchedCourses: const <WatchedIrsCourse>[],
        ),
        'T9',
      );
    });

    test('#11 ensureNotificationTargetClass 於清單缺漏時補上 fallback 課程且不重複', () {
      const target = IrsNotificationTarget(
        classId: 'C777',
        teacherNo: 'T77',
        className: '生物統計學',
        teacherName: '陳教授',
        seqno: '0077',
      );
      const existing = <IrsStudentClass>[
        IrsStudentClass(id: 'C101', name: '解剖學'),
      ];

      final added = IrsAutoConnectController.ensureNotificationTargetClass(
        classes: existing,
        target: target,
      );
      expect(added.length, 2);
      expect(added.first.id, 'C777');
      expect(added.first.name, '生物統計學');
      expect(added.first.seqno, '0077');

      // 已存在相同 classId 時不重複插入
      final unchanged = IrsAutoConnectController.ensureNotificationTargetClass(
        classes: added,
        target: target,
      );
      expect(unchanged.length, 2);

      // 缺少 className 時回退使用 classId
      final idFallback = IrsAutoConnectController.ensureNotificationTargetClass(
        classes: const <IrsStudentClass>[],
        target: const IrsNotificationTarget(
          classId: 'C888',
          teacherNo: 'T88',
        ),
      );
      expect(idFallback.single.name, 'C888');
    });

    testWidgets('#3 關閉 IRS 背景偵測與清空課程絕不呼叫 stopService 誤殺上課提醒',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final invokedMethods = <String>[];
      const channel = MethodChannel('com.potatossever.ikmuplus/irs_monitor');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        invokedMethods.add(call.method);
        return <String, dynamic>{
          'isRunning': false,
          'isConnected': false,
        };
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      final container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(_InMemorySecureStorage()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(irsBackgroundMonitorProvider.notifier);
      await notifier.toggleCourse(
        const WatchedIrsCourse(
          classId: 'C101',
          className: '解剖學',
          teacherNo: 'T01',
          teacherName: '林教授',
        ),
      );
      await notifier.setEnabled(enabled: false);
      await notifier.clearCourses();

      expect(invokedMethods.contains('stopService'), isFalse);
      expect(container.read(irsBackgroundMonitorProvider).enabled, isFalse);
      expect(
        container.read(irsBackgroundMonitorProvider).watchedCourses,
        isEmpty,
      );
    });

    testWidgets(
        '#4 IrsListPage 在 irsProvider 已被監聽時掛載，initState 不得同步修改 Provider',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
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
      // 預先監聽 irsProvider，模擬其他頁面已訂閱或再次進入 IrsListPage 的情境
      container.listen<IrsState>(irsProvider, (_, __) {});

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

      // 首幀 build 期間不應拋出 Tried to modify a provider while the widget tree was building
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    });

    testWidgets('#11 IrsConnectionBadge 還原連線中與未連線狀態圖示與文案一致',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                IrsConnectionBadge(
                  isConnected: false,
                  label: '連線中…',
                  color: Colors.blue,
                ),
                IrsConnectionBadge(
                  isConnected: true,
                  label: '已連線',
                  color: Colors.green,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.sync), findsOneWidget);
      expect(find.text('連線中…'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('已連線'), findsOneWidget);
    });

    test('isBackgroundMonitorActive 同時判斷 scheduledActive 與 manualActive', () {
      expect(IrsListPage.isBackgroundMonitorActive(null), isFalse);
      expect(IrsListPage.isBackgroundMonitorActive(const <String, dynamic>{}), isFalse);
      expect(
        IrsListPage.isBackgroundMonitorActive(const <String, dynamic>{
          'scheduledActive': false,
          'manualActive': false,
        }),
        isFalse,
      );
      expect(
        IrsListPage.isBackgroundMonitorActive(const <String, dynamic>{
          'scheduledActive': true,
          'manualActive': false,
        }),
        isTrue,
      );
      expect(
        IrsListPage.isBackgroundMonitorActive(const <String, dynamic>{
          'scheduledActive': false,
          'manualActive': true,
        }),
        isTrue,
      );
      expect(
        IrsListPage.isBackgroundMonitorActive(const <String, dynamic>{
          'scheduledActive': true,
          'manualActive': true,
        }),
        isTrue,
      );
    });

    testWidgets(
      '手動連線僅 manualActive=true 時按斷線仍跳出確認彈窗，取消不中斷、確認才停止背景監控',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final invokedMethods = <String>[];
        const channel = MethodChannel('com.potatossever.ikmuplus/irs_monitor');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          invokedMethods.add(call.method);
          if (call.method == 'getBackgroundMonitorStatus') {
            return <String, dynamic>{
              'scheduledActive': false,
              'manualActive': true,
            };
          }
          return true;
        });

        final session = IrsLiveSessionManager.instance;
        session
          ..classes = const <IrsStudentClass>[
            IrsStudentClass(id: 'C101', name: '解剖學'),
          ]
          ..teachers = const <IrsRealtimeTeacher>[
            IrsRealtimeTeacher(id: 'T01', name: '林教授'),
          ]
          ..selectedClassId = 'C101'
          ..selectedTeacherNo = 'T01'
          ..isConnected = true
          ..isSubscribed = true;

        final container = ProviderContainer();
        addTearDown(() async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
          await session.disconnectAndClear();
          container.dispose();
        });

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

        // 點擊斷線按鈕 -> 應跳出確認彈窗
        await tester.tap(find.byIcon(Icons.link_off_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(AlertDialog), findsOneWidget);

        // 點擊取消 -> 關閉彈窗、不呼叫 stopBackgroundMonitorForDisconnect、維持連線
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(AlertDialog), findsNothing);
        expect(
          invokedMethods.contains('stopBackgroundMonitorForDisconnect'),
          isFalse,
        );
        expect(session.isConnected, isTrue);

        // 再次點擊斷線並點擊確認 -> 呼叫 stopBackgroundMonitorForDisconnect、不呼叫 stopService、斷開連線
        await tester.tap(find.byIcon(Icons.link_off_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(FilledButton),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          invokedMethods.contains('stopBackgroundMonitorForDisconnect'),
          isTrue,
        );
        expect(invokedMethods.contains('stopService'), isFalse);
        expect(session.isConnected, isFalse);
      },
    );

    testWidgets(
      '背景監控皆未啟用時按斷線不跳出確認彈窗，直接斷線且不呼叫 stopBackgroundMonitorForDisconnect',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final invokedMethods = <String>[];
        const channel = MethodChannel('com.potatossever.ikmuplus/irs_monitor');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          invokedMethods.add(call.method);
          if (call.method == 'getBackgroundMonitorStatus') {
            return <String, dynamic>{
              'scheduledActive': false,
              'manualActive': false,
            };
          }
          return true;
        });

        final session = IrsLiveSessionManager.instance;
        session
          ..classes = const <IrsStudentClass>[
            IrsStudentClass(id: 'C101', name: '解剖學'),
          ]
          ..teachers = const <IrsRealtimeTeacher>[
            IrsRealtimeTeacher(id: 'T01', name: '林教授'),
          ]
          ..selectedClassId = 'C101'
          ..selectedTeacherNo = 'T01'
          ..isConnected = true
          ..isSubscribed = true;

        final container = ProviderContainer();
        addTearDown(() async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
          await session.disconnectAndClear();
          container.dispose();
        });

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

        await tester.tap(find.byIcon(Icons.link_off_rounded));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(AlertDialog), findsNothing);
        expect(
          invokedMethods.contains('stopBackgroundMonitorForDisconnect'),
          isFalse,
        );
        expect(session.isConnected, isFalse);
      },
    );
  });
}
