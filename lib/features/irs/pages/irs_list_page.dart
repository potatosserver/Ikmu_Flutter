// IRS 問卷列表頁面（IRS 首頁）
// 包含問卷列表 + 即時答題的課程/老師選擇與 MQTT 連線
// 完整對齊 KMU 原生 IRSActivity.java：
// - MQTT 發送使用 HTTP POST (URL_IRS_MQTTSEND) 由後端轉發
// - Client ID: android_<stuno>_<timestamp>
// - 訂閱主題: xnow_quick, xnow_normal
// - 即時題目流程: 選課程/老師 -> SendIRSLoginData -> GetIRSCurrentData -> MQTT Connect & Subscribe

import 'dart:async';
import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../shared/widgets/offline_locked_view.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../core/auth/review_demo_account.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../../../core/services/notification_service.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../providers/irs_providers.dart';
import '../services/irs_background_monitor_service.dart';
import '../services/irs_live_session_manager.dart';
import '../utils/irs_course_recommender.dart';
import '../../../core/api/services/irs_mqtt_service.dart';

class IrsListPage extends ConsumerStatefulWidget {
  const IrsListPage({super.key});

  @override
  ConsumerState<IrsListPage> createState() => _IrsListPageState();
}

class _IrsListPageState extends ConsumerState<IrsListPage>
    with WidgetsBindingObserver {
  static const String _irsImageBaseUrl =
      'https://mbms.kmu.edu.tw:443/KmuIrs/file.serv?fileID=';

  IrsMqttService? _mqttService;
  Timer? _autoSelectTimer;

  String? _selectedClassId;
  String? _selectedTeacherNo;
  List<IrsStudentClass> _classes = <IrsStudentClass>[];
  List<IrsRealtimeTeacher> _teachers = <IrsRealtimeTeacher>[];

  bool _isConnected = false;
  bool _isSubscribed = false;
  bool _isAutoConnecting = false;
  bool _isMultiQuestionExpanded = false;

  // 伺服器時間差 (秒) 與當前 secno
  int _phoneTimeDiffSeconds = 0;
  String _secno = '';

  // 當前課程 seqno (用於 seqList 過濾)
  String? _currentSeqno;

  // 當前即時題目狀態 (type: 1=快問快答, 2=單選, 3=多選, 4=填空, 99=試卷)
  IrsRealtimeQuestion? _currentQuestion;
  String? _activeQuid;
  String? _lastSnackBarQuestionKey;
  final Map<String, bool> _selectedOptions = <String, bool>{};
  String _textAnswer = '';

  bool _isSubmitting = false;
  bool _isLoadingClasses = false;
  bool _isLoadingTeachers = false;
  int _classesLoadSeq = 0;
  DateTime? _pausedAt;
  int _periodCount = 0;
  int _totalPeriod = 0;
  Timer? _countdownTimer;
  bool _hasAnswered = false;

  // 多題連答 (paperFill) 狀態
  int _ctPeriodCount = 0;
  Timer? _ctCountdownTimer;
  bool _canSubmitPaperFill = false;
  bool _canAskTeacher = false;
  String? _nonClassTimeMessage;
  final List<TextEditingController> _paperFillControllers =
      List<TextEditingController>.generate(5, (_) => TextEditingController());

  // 學生提問狀態
  final TextEditingController _askController = TextEditingController();
  bool _isAnonymousAsk = false;
  bool _isSendingAsk = false;

  String _cachedAppVersion = '1.0.0';
  String _cachedDeviceModel = 'Flutter';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final session = IrsLiveSessionManager.instance;
    session.attachUi(
      onMessage: _onMqttMessage,
      onConnectionChanged: _onMqttConnectionChanged,
      onError: _onMqttError,
      httpSender: ({
        required String topic,
        required String msg,
        required String quid,
        String? msgType,
      }) =>
          ref.read(irsProvider.notifier).sendMqttMessage(
                topic: topic,
                msg: msg,
                quid: quid,
                msgType: msgType,
              ),
    );

    // 優先還原跨分頁保留中的 IRS 連線工作階段，切換分頁回來不中斷、不丟題目
    if (session.hasActiveSession || session.selectedClassId != null) {
      if (session.classes.isNotEmpty) {
        _classes = _dedupeClasses(session.classes);
      }
      if (session.teachers.isNotEmpty) {
        _teachers = _dedupeTeachers(session.teachers);
      }
      _selectedClassId = session.selectedClassId;
      _selectedTeacherNo = session.selectedTeacherNo;
      _isConnected = session.isConnected;
      _isSubscribed = session.isSubscribed;
      _phoneTimeDiffSeconds = session.phoneTimeDiffSeconds;
      _secno = session.secno;
      _currentSeqno = session.currentSeqno;
      _canAskTeacher = session.canAskTeacher;
      _currentQuestion = session.currentQuestion;
      _activeQuid = session.activeQuid;
      _totalPeriod = session.totalPeriod;
      _hasAnswered = session.hasAnswered;
    } else {
      // 優先帶入記憶體中既有的課程清單，避免切換分頁回來時白等轉圈
      final cachedClasses = _dedupeClasses(ref.read(irsProvider).currentClasses);
      if (cachedClasses.isNotEmpty) {
        _classes = cachedClasses;
      }
    }

    unawaited(_initDeviceMetadata());
    // 延後至首幀繪製完成後再觸發 provider 更新與接續倒數，避免在 initState 內同步修改 Riverpod state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_syncBackgroundMonitorConnection());
      if (_currentQuestion != null && !_hasAnswered) {
        final left = session.remainingQuestionSeconds;
        if (left > 0) {
          _startCountdown(left);
        }
      }
      unawaited(_loadClasses());
    });
    _startAutoSelectCheck();
  }

  Future<void> _syncBackgroundMonitorConnection() async {
    if (_isConnected || _isSubscribed) return;
    try {
      final status = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
          .invokeMapMethod<String, dynamic>('getBackgroundMonitorStatus');
      final bgConnected = status?['isConnected'] == true;
      final activeClassId = status?['activeClassId'] as String?;
      if (!bgConnected || activeClassId == null || activeClassId.isEmpty) {
        return;
      }
      if (!mounted) return;
      final matched = _classes.where((c) => c.id == activeClassId).toList();
      if (matched.isNotEmpty) {
        setState(() {
          _selectedClassId = activeClassId;
          _isConnected = true;
          _isSubscribed = true;
        });
      }
    } catch (_) {}
  }

  Future<void> _handleDisconnectIrs() async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final bgState = ref.read(irsBackgroundMonitorProvider);
    bool bgConnected = false;
    try {
      final status = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
          .invokeMapMethod<String, dynamic>('getBackgroundMonitorStatus');
      bgConnected = status?['isConnected'] == true;
    } catch (_) {}

    final hasBgMonitor = bgState.enabled || bgConnected;
    if (hasBgMonitor && mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).l10nAuto_5edaa52b),
          content: Text(
            AppLocalizations.of(context).l10nAuto_cce4cce3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(AppLocalizations.of(context).commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              child: Text(AppLocalizations.of(context).l10nAuto_ac39608c),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await IrsLiveSessionManager.instance.disconnectAndClear();
    if (hasBgMonitor) {
      await ref.read(irsBackgroundMonitorProvider.notifier).setEnabled(enabled: false);
      try {
        await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
            .invokeMethod('stopBackgroundMonitorForDisconnect');
      } catch (_) {}
    }
    if (!mounted) return;
    _ctCountdownTimer?.cancel();
    setState(() {
      _isConnected = false;
      _isSubscribed = false;
      _selectedClassId = null;
      _selectedTeacherNo = null;
      _teachers = <IrsRealtimeTeacher>[];
      _currentSeqno = null;
      _currentQuestion = null;
      _activeQuid = null;
      _lastSnackBarQuestionKey = null;
      _hasAnswered = false;
      _canSubmitPaperFill = false;
      _canAskTeacher = false;
      _nonClassTimeMessage = null;
      _ctPeriodCount = 0;
      _isMultiQuestionExpanded = false;
    });
  }

  Future<void> _initDeviceMetadata() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _cachedAppVersion = info.version;
    } catch (_) {}
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        _cachedDeviceModel = android.model;
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        _cachedDeviceModel = ios.utsname.machine;
      }
    } catch (_) {}
  }

  String _getAnsUserId() {
    final auth = ref.read(authControllerProvider);
    final userId = auth.userId ?? '';
    final userType = auth.userProfile?.userType;
    return IrsMqttService.resolveAnsUserId(userId, userType);
  }

  String _getAnsUserName() {
    final auth = ref.read(authControllerProvider);
    final userName = auth.userProfile?.userName ?? auth.userId ?? '';
    final userType = auth.userProfile?.userType;
    return IrsMqttService.resolveAnsUserName(userName, userType);
  }

  bool _isStudentRole() {
    final userType = ref.read(authControllerProvider).userProfile?.userType;
    return userType == null || userType.isEmpty || userType == AppLocalizations.of(context).profileStudentRole;
  }

  IrsMqttService _getMqttService() {
    _mqttService = IrsLiveSessionManager.instance.ensureMqttService(
      httpSender: ({
        required String topic,
        required String msg,
        required String quid,
        String? msgType,
      }) =>
          ref.read(irsProvider.notifier).sendMqttMessage(
                topic: topic,
                msg: msg,
                quid: quid,
                msgType: msgType,
              ),
    );
    return _mqttService!;
  }

  void _onMqttConnectionChanged(bool connected) {
    if (!mounted) return;
    setState(() {
      _isConnected = connected;
      if (connected && _selectedClassId != null && _selectedTeacherNo != null) {
        _isSubscribed = true;
      } else if (!connected) {
        _isSubscribed = false;
      }
    });
  }

  void _onMqttError(String error) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).l10nUi_10848bf1(error))),
    );
  }

  void _startAutoSelectCheck() {
    _autoSelectTimer?.cancel();
    _autoSelectTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAndAutoConnect();
    });
    // 立即檢查一次
    _checkAndAutoConnect();
  }

  Future<void> _checkAndAutoConnect() async {
    final now = DateTime.now();
    final authState = ref.read(authControllerProvider);
    final userId = authState.userId;
    if (userId == null || userId.isEmpty) return;

    final notifier = ref.read(irsProvider.notifier);
    await notifier.loadCurrentClasses();
    if (!mounted) return;

    final classes = ref.read(irsProvider).currentClasses;
    if (classes.isEmpty) return;

    // 找出當前時間範圍內的課程
    IrsStudentClass? currentClass;
    for (final c in classes) {
      try {
        final start = DateTime.parse(c.startTime ?? '');
        final end = DateTime.parse(c.endTime ?? '');
        if (now.isAfter(start) && now.isBefore(end)) {
          currentClass = c;
          break;
        }
      } catch (_) {}
    }

    if (currentClass == null) return;

    // 若已選擇不同課程，不自動切換（尊重使用者手動選擇）
    if (_selectedClassId != null && _selectedClassId != currentClass.id) return;

    // 更新課程列表狀態
    setState(() => _classes = classes);

    // 自動選擇課程
    if (_selectedClassId != currentClass.id) {
      await _onClassChanged(currentClass.id);
    }

    // 自動連線 MQTT
    if (_selectedClassId != null && _selectedTeacherNo != null && !_isSubscribed) {
      await _autoConnectAndSubscribe();
    }
  }

  List<IrsStudentClass> _dedupeClasses(List<IrsStudentClass> raw) {
    final seen = <String>{};
    final result = <IrsStudentClass>[];
    for (final c in raw) {
      if (c.id.isNotEmpty && seen.add(c.id)) {
        result.add(c);
      }
    }
    return result;
  }

  List<IrsRealtimeTeacher> _dedupeTeachers(List<IrsRealtimeTeacher> raw) {
    final seen = <String>{};
    final result = <IrsRealtimeTeacher>[];
    for (final t in raw) {
      if (t.teacherNo.isNotEmpty && seen.add(t.teacherNo)) {
        result.add(t);
      }
    }
    return result;
  }

  /// 確保 irsProvider.notifier.userId 已同步自目前登入帳號（避免自動登入競態導致空清單）
  void _ensureIrsUserIdSynced() {
    final authUserId = ref.read(authControllerProvider).userId;
    if (authUserId != null && authUserId.isNotEmpty) {
      ref.read(irsProvider.notifier).userId = authUserId;
    }
  }

  Future<void> _handleRefresh() async {
    _ensureIrsUserIdSynced();
    final notifier = ref.read(irsProvider.notifier);
    await Future.wait<void>(<Future<void>>[
      notifier.refresh().timeout(
            const Duration(seconds: 12),
            onTimeout: () {},
          ),
      _loadClasses(),
    ]);
    if (!mounted) return;
    final selectedId = _selectedClassId;
    if (selectedId != null && selectedId.isNotEmpty) {
      await _reloadTeachersForSelectedClass(selectedId);
    }
  }

  Future<void> _reloadTeachersForSelectedClass(String classId) async {
    if (!mounted) return;
    setState(() => _isLoadingTeachers = true);
    try {
      _ensureIrsUserIdSynced();
      final notifier = ref.read(irsProvider.notifier);
      await notifier.loadTeacherClasses(classId);
      if (!mounted) return;
      final teachers = _dedupeTeachers(ref.read(irsProvider).availableTeachers);
      setState(() {
        _teachers = teachers;
        if (_selectedTeacherNo != null &&
            !teachers.any((t) => t.teacherNo == _selectedTeacherNo)) {
          _selectedTeacherNo = null;
        }
      });
    } catch (e) {
      debugPrint('[IRS] 重新載入老師清單失敗: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingTeachers = false);
      }
    }
  }

  Future<void> _loadClasses({bool silent = false}) async {
    final seq = ++_classesLoadSeq;
    if (mounted && (!silent || _classes.isEmpty)) {
      setState(() => _isLoadingClasses = true);
    }
    try {
      _ensureIrsUserIdSynced();
      final notifier = ref.read(irsProvider.notifier);
      var loadFailed = false;
      try {
        await notifier.loadCurrentClasses().timeout(const Duration(seconds: 12));
      } catch (e) {
        loadFailed = true;
        debugPrint('[IRS] 首次載入課程清單失敗，準備嘗試刷新憑證: $e');
      }
      if (!mounted || seq != _classesLoadSeq) return;
      var classes = _dedupeClasses(ref.read(irsProvider).currentClasses);

      // 若 App 從背景返回導致 kmutoken 過期（回傳空清單或失敗），自動靜默重新登入換取新 token 並重試一次
      if (classes.isEmpty || loadFailed) {
        final authState = ref.read(authControllerProvider);
        final uid = authState.userId?.trim() ?? '';
        final pwd = authState.password ?? '';
        if (uid.isNotEmpty &&
            pwd.isNotEmpty &&
            !ReviewDemoAccount.isDemoUser(uid)) {
          debugPrint('[IRS] 偵測到課程清單為空或憑證可能過期，嘗試背景刷新 kmutoken...');
          try {
            final ok = await ref
                .read(authControllerProvider.notifier)
                .login(
                  userId: uid,
                  password: pwd,
                  rememberMe: authState.rememberMe,
                )
                .timeout(const Duration(seconds: 12));
            if (ok && mounted && seq == _classesLoadSeq) {
              _ensureIrsUserIdSynced();
              await notifier
                  .loadCurrentClasses()
                  .timeout(const Duration(seconds: 12));
              if (!mounted || seq != _classesLoadSeq) return;
              classes = _dedupeClasses(ref.read(irsProvider).currentClasses);
            }
          } catch (e) {
            debugPrint('[IRS] 背景刷新 kmutoken 失敗: $e');
          }
        }
      }

      setState(() {
        _classes = classes;
        if (_selectedClassId != null &&
            !classes.any((c) => c.id == _selectedClassId)) {
          _selectedClassId = null;
          _selectedTeacherNo = null;
          _teachers = <IrsRealtimeTeacher>[];
        }
      });
      // 若使用者由 IRS 通知點擊進入，立即自動選取該課程與老師並載入題目
      final pendingTarget = ref.read(irsPendingNotificationTargetProvider);
      if (pendingTarget != null && pendingTarget.isValid) {
        unawaited(_applyNotificationTarget(pendingTarget));
      }
    } catch (e) {
      debugPrint('[IRS] 載入課程清單失敗或逾時: $e');
    } finally {
      if (mounted && seq == _classesLoadSeq) {
        setState(() => _isLoadingClasses = false);
      }
    }
  }

  /// 從背景偵測通知點擊進來時，自動選取對應課程／老師並立即載入當前題目
  Future<void> _applyNotificationTarget(IrsNotificationTarget target) async {
    ref.read(irsPendingNotificationTargetProvider.notifier).state = null;
    if (!mounted || !target.isValid) return;

    if (_classes.isEmpty) {
      await ref.read(irsProvider.notifier).loadCurrentClasses();
      if (!mounted) return;
      setState(() {
        _classes = ref.read(irsProvider).currentClasses;
      });
    }

    // 選取課程（若尚未選或不同）
    if (_selectedClassId != target.classId) {
      await _onClassChanged(target.classId);
      if (!mounted) return;
    }

    // 若目標老師不在 _teachers 中，仍補上該老師資料以確保可連線
    final hasTeacher = _teachers.any((t) => t.id == target.teacherNo);
    if (!hasTeacher) {
      setState(() {
        _teachers = <IrsRealtimeTeacher>[
          ..._teachers,
          IrsRealtimeTeacher(
            id: target.teacherNo,
            name: target.teacherName.isNotEmpty
                ? target.teacherName
                : target.teacherNo,
            seqno: target.seqno,
          ),
        ];
      });
    }

    if (target.seqno != null && target.seqno!.isNotEmpty) {
      _currentSeqno = target.seqno;
    }

    if (_selectedTeacherNo != target.teacherNo) {
      await _onTeacherChanged(target.teacherNo);
    } else {
      await _autoConnectAndSubscribe();
    }
  }

  Future<void> _onClassChanged(String? classId) async {
    debugPrint('[IRS] _onClassChanged: classId=$classId');
    if (_selectedClassId != null && _selectedClassId != classId) {
      try {
        await _unsubscribe().timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        );
      } catch (_) {}
    }

    String? seqno;
    for (final c in _classes) {
      if (c.id == classId) {
        seqno = c.seqno;
        break;
      }
    }

    setState(() {
      _selectedClassId = classId;
      _currentSeqno = seqno;
      _selectedTeacherNo = null;
      _teachers = <IrsRealtimeTeacher>[];
      _isLoadingTeachers = classId != null && classId.isNotEmpty;
      _clearQuestion();
    });

    if (classId != null && classId.isNotEmpty) {
      try {
        _ensureIrsUserIdSynced();
        final notifier = ref.read(irsProvider.notifier);
        debugPrint('[IRS] 正在載入老師列表...');
        await notifier.loadTeacherClasses(classId);
        if (!mounted) return;
        final teachers =
            _dedupeTeachers(ref.read(irsProvider).availableTeachers);
        debugPrint('[IRS] 載入老師完成: ${teachers.length} 位');
        for (final t in teachers) {
          debugPrint('[IRS]   老師: id=${t.id}, name=${t.name}');
        }
        setState(() {
          _teachers = teachers;
          _isLoadingTeachers = false;
        });

        // 自動選擇第一個老師並連線（如果只有一個老師）
        if (_teachers.length == 1) {
          debugPrint('[IRS] 單一老師自動選擇: ${_teachers.first.id}');
          await _onTeacherChanged(_teachers.first.id);
        }
      } catch (e) {
        debugPrint('[IRS] 載入老師失敗: $e');
        if (mounted) {
          setState(() => _isLoadingTeachers = false);
        }
      }
    }
  }

  Future<void> _onTeacherChanged(String? teacherNo) async {
    if (_selectedTeacherNo != null && _selectedTeacherNo != teacherNo) {
      try {
        await _unsubscribe().timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        );
      } catch (_) {}
    }
    // 對齊官方 MyKMUActivity.java:679：seqno 優先取選中教師項目的 seqno
    String? teacherSeqno;
    for (final t in _teachers) {
      if (t.id == teacherNo && (t.seqno ?? '').isNotEmpty) {
        teacherSeqno = t.seqno;
        break;
      }
    }
    setState(() {
      _selectedTeacherNo = teacherNo;
      if (teacherSeqno != null) {
        _currentSeqno = teacherSeqno;
      }
      _clearQuestion();
    });

    // 選擇老師後自動連線 MQTT
    if (teacherNo != null && teacherNo.isNotEmpty && _selectedClassId != null) {
      await _autoConnectAndSubscribe();
    }
  }

  void _clearQuestion() {
    _currentQuestion = null;
    _activeQuid = null;
    _selectedOptions.clear();
    _examSingleAnswers.clear();
    _examMultiAnswers.clear();
    _examTextAnswers.clear();
    _textAnswer = '';
    _hasAnswered = false;
    _periodCount = 0;
    _totalPeriod = 0;
    _countdownTimer?.cancel();
    IrsLiveSessionManager.instance.clearActiveQuestion();
  }

  /// 解析目前選中課程的下課時間（優先取 IRS 課程 endTime，否則比對今日課表）
  String? _resolveSelectedClassEndTime() {
    IrsStudentClass? cls;
    for (final c in _classes) {
      if (c.id == _selectedClassId) {
        cls = c;
        break;
      }
    }
    if (cls?.endTime != null && cls!.endTime!.trim().isNotEmpty) {
      return cls.endTime!.trim();
    }
    final courses = ref.read(scheduleProvider).courses;
    final todayWeekday = DateTime.now().weekday;
    for (final course in courses) {
      if (course.weekday != todayWeekday) continue;
      final idMatch =
          _selectedClassId != null && course.id == _selectedClassId;
      final nameMatch = cls != null &&
          cls.displayName.isNotEmpty &&
          (course.name.contains(cls.displayName) ||
              cls.displayName.contains(course.name));
      if ((idMatch || nameMatch) && course.endTime.trim().isNotEmpty) {
        return course.endTime.trim();
      }
    }
    return null;
  }

  Future<void> _autoConnectAndSubscribe() async {
    if (_isAutoConnecting) return;
    if (_selectedClassId == null || _selectedTeacherNo == null) return;

    final authState = ref.read(authControllerProvider);
    if (ReviewDemoAccount.isDemoUser(authState.userId)) {
      final demoQ = ReviewDemoAccount.demoIrsRealtimeQuestion(_selectedClassId);
      final periodSec = demoQ.period > 0 ? demoQ.period : 120;
      final deadline = DateTime.now().add(Duration(seconds: periodSec));
      final session = IrsLiveSessionManager.instance;
      session.classes = List<IrsStudentClass>.from(_classes);
      session.teachers = List<IrsRealtimeTeacher>.from(_teachers);
      session.isConnected = true;
      session.isSubscribed = true;
      session.currentQuestion = demoQ;
      session.activeQuid = demoQ.id;
      session.questionDeadline = deadline;
      session.totalPeriod = periodSec;
      session.hasAnswered = false;
      if (!mounted) return;
      setState(() {
        _isConnected = true;
        _isSubscribed = true;
        _isAutoConnecting = false;
        _currentQuestion = demoQ;
        _activeQuid = demoQ.id;
        _totalPeriod = periodSec;
        _hasAnswered = false;
        _selectedOptions.clear();
        _textAnswer = '';
      });
      _startCountdown(periodSec);
      return;
    }

    setState(() {
      _isAutoConnecting = true;
      _nonClassTimeMessage = null;
    });

    try {
      // 執行 IRS 登入與取得當前狀態 (對齊 IRSActivity.java SendIRSLoginData + GetIRSCurrentData)
      final canConnect =
          await _irsLoginAndGetCurrent().timeout(const Duration(seconds: 12));
      if (!canConnect || !mounted) return;

      final mqttService = _getMqttService();
      final authState = ref.read(authControllerProvider);
      final userId = authState.userId;
      if (userId == null || userId.isEmpty) {
        throw Exception('使用者 ID 為空');
      }
      final connected = await mqttService
          .connect(
            userId: userId,
            userType: authState.userProfile?.userType,
          )
          .timeout(const Duration(seconds: 12));
      if (!connected) {
        if (mounted) {
          setState(() {
            _isConnected = false;
            _isSubscribed = false;
          });
        }
        return;
      }

      await mqttService
          .subscribeToQuestion(
            classId: _selectedClassId!,
            teacherNo: _selectedTeacherNo!,
          )
          .timeout(const Duration(seconds: 12));
      // 同步連線資訊至持久化工作階段（跨分頁保持連線 + 下課後 5 分鐘自動斷線 + 收到題目即通知）
      String selectedClassName = _selectedClassId!;
      for (final c in _classes) {
        if (c.id == _selectedClassId) {
          selectedClassName = c.displayName;
          break;
        }
      }
      String selectedTeacherName = _selectedTeacherNo!;
      for (final t in _teachers) {
        if (t.id == _selectedTeacherNo) {
          selectedTeacherName = t.teacherName;
          break;
        }
      }
      final session = IrsLiveSessionManager.instance;
      session.classes = List<IrsStudentClass>.from(_classes);
      session.teachers = List<IrsRealtimeTeacher>.from(_teachers);
      session.phoneTimeDiffSeconds = _phoneTimeDiffSeconds;
      session.secno = _secno;
      session.currentSeqno = _currentSeqno;
      session.canAskTeacher = _canAskTeacher;
      session.isConnected = true;
      session.isSubscribed = true;
      session.updateConnectionContext(
        classId: _selectedClassId,
        teacherNo: _selectedTeacherNo,
        className: selectedClassName,
        teacherName: selectedTeacherName,
        endTime: _resolveSelectedClassEndTime(),
        ansUserId: _getAnsUserId(),
        isStudentRole: _isStudentRole(),
        seqno: _currentSeqno,
      );

      if (!mounted) return;
      setState(() {
        _isConnected = true;
        _isSubscribed = true;
        _isAutoConnecting = false;
      });
      // 對齊官方 IRSActivity.java GetIRSCurrentQu：訂閱完成後主動拉取目前進行中的題目，
      // 確保點擊背景通知進入或中途切入時不會漏接已發出的即時題目
      unawaited(_fetchCurrentQuestion(silent: true));
    } catch (e) {
      if (!mounted) return;
      debugPrint('[IRS] 自動連線失敗: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).l10nUi_c2f63eb3(e))),
      );
    } finally {
      if (mounted) {
        setState(() => _isAutoConnecting = false);
      }
    }
  }

  /// 步驟 1+2：SendIRSLoginData + GetIRSCurrentData (對齊 IRSActivity.java)
  /// 回傳 true 代表可繼續連線 MQTT；false 代表非上課時間，已中斷連線
  Future<bool> _irsLoginAndGetCurrent() async {
    final notifier = ref.read(irsProvider.notifier);
    final ansUserId = _getAnsUserId();

    if (_isStudentRole()) {
      final loginResult = await notifier.irsStuApplogin(
        classId: _selectedClassId!,
        studentId: ansUserId,
        teacherNo: _selectedTeacherNo!,
        bt: '',
      );
      if (!mounted) return false;
      debugPrint('[IRS] applogin 結果: $loginResult');
    }

    final currentData = await notifier.getIRSCurrentData(
      classId: _selectedClassId!,
      studentId: ansUserId,
      teacherNo: _selectedTeacherNo!,
    );
    if (!mounted) return false;
    debugPrint('[IRS] current 狀態: $currentData');

    if (currentData == null) return true;

    final isSuccess = currentData['success'] == true;
    final status = currentData['status']?.toString() ?? '';
    final reason = currentData['message']?.toString() ?? '';
    final serverTimeStr = currentData['currentServerTime']?.toString() ?? '';
    final endTimeStr = currentData['endTime']?.toString() ?? '';
    final secno = currentData['secno']?.toString() ?? '';

    final serverTime = _parseServerDateTime(serverTimeStr);
    if (serverTime != null) {
      _phoneTimeDiffSeconds = serverTime.difference(DateTime.now()).inSeconds;
    }

    if (isSuccess) {
      final endTime = _parseServerDateTime(endTimeStr);
      int ctSeconds = 0;
      if (serverTime != null && endTime != null) {
        ctSeconds = endTime.difference(serverTime).inSeconds;
      }
      setState(() {
        _secno = secno;
        _canSubmitPaperFill = ctSeconds > 0;
        _canAskTeacher = true;
        _nonClassTimeMessage = null;
      });
      if (ctSeconds > 0) {
        _startPaperFillCountdown(ctSeconds);
      }
      return true;
    } else {
      final isNonClassTime = status == '1' ||
          reason.contains('非上課時間') ||
          reason.toLowerCase().contains('not class time');
      if (isNonClassTime) {
        _countdownTimer?.cancel();
        _ctCountdownTimer?.cancel();
        await IrsLiveSessionManager.instance.disconnectAndClear();
        if (!mounted) return false;
        setState(() {
          _secno = secno;
          _isConnected = false;
          _isSubscribed = false;
          _currentQuestion = null;
          _activeQuid = null;
          _canSubmitPaperFill = false;
          _canAskTeacher = false;
          _ctPeriodCount = 0;
          _nonClassTimeMessage = reason.isNotEmpty ? reason : '非上課時間';
        });
        return false;
      }

      setState(() {
        _secno = secno;
        _canSubmitPaperFill = false;
        _canAskTeacher = status != '1';
      });
      return true;
    }
  }

  /// 對齊官方 IRSActivity.java GetIRSCurrentQu (POST irs/stu/currentQu)
  /// 拉取目前進行中的題目（quType == "99" 取 examData，其餘取 quData）
  Future<void> _fetchCurrentQuestion({bool silent = false}) async {
    if (_selectedClassId == null || _selectedTeacherNo == null) return;
    try {
      final data = await ref.read(endpointsProvider).irs.getCurrentQuestion(
            classId: _selectedClassId!,
            studentId: _getAnsUserId(),
            teacherNo: _selectedTeacherNo!,
          );
      if (!mounted) return;
      if (data == null) {
        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).l10nUi_2e0700c1)),
          );
        }
        return;
      }
      final quType = data['quType']?.toString() ?? '';
      final rawQuestion = quType == '99' ? data['examData'] : data['quData'];
      if (rawQuestion is Map) {
        await _processIncomingQuestion(Map<String, dynamic>.from(rawQuestion));
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_2e0700c1)),
        );
      }
    } catch (e) {
      debugPrint('[IRS] 拉取目前題目失敗: $e');
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_a0e0c370(e))),
        );
      }
    }
  }

  void _startPaperFillCountdown(int seconds) {
    _ctCountdownTimer?.cancel();
    setState(() => _ctPeriodCount = seconds);
    _ctCountdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_ctPeriodCount > 0) {
        setState(() => _ctPeriodCount--);
      } else {
        _ctCountdownTimer?.cancel();
        if (_canSubmitPaperFill) {
          unawaited(_submitPaperFillData(autoSubmit: true));
        }
      }
    });
  }

  /// 解析日期時間字串，支援：
  /// - yyyyMMddHHmmss (14 碼)
  /// - yyyy/MM/dd HH:mm:ss
  /// - ISO-8601
  /// - 民國年 yyyMMdd / yyy/MM/dd
  DateTime? _parseServerDateTime(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    if (RegExp(r'^\d{14}$').hasMatch(s)) {
      final y = int.parse(s.substring(0, 4));
      final m = int.parse(s.substring(4, 6));
      final d = int.parse(s.substring(6, 8));
      final hh = int.parse(s.substring(8, 10));
      final mm = int.parse(s.substring(10, 12));
      final ss = int.parse(s.substring(12, 14));
      return DateTime(y, m, d, hh, mm, ss);
    }

    final slashMatch = RegExp(
      r'^(\d{3,4})/(\d{1,2})/(\d{1,2})\s+(\d{1,2}):(\d{1,2}):(\d{1,2})$',
    ).firstMatch(s);
    if (slashMatch != null) {
      var year = int.parse(slashMatch.group(1)!);
      if (year < 1911) year += 1911;
      return DateTime(
        year,
        int.parse(slashMatch.group(2)!),
        int.parse(slashMatch.group(3)!),
        int.parse(slashMatch.group(4)!),
        int.parse(slashMatch.group(5)!),
        int.parse(slashMatch.group(6)!),
      );
    }

    if (RegExp(r'^\d{7}$').hasMatch(s)) {
      final y = int.parse(s.substring(0, 3)) + 1911;
      final m = int.parse(s.substring(3, 5));
      final d = int.parse(s.substring(5, 7));
      return DateTime(y, m, d);
    }

    return DateTime.tryParse(s.replaceAll('/', '-'));
  }

  Future<void> _unsubscribe() async {
    await IrsLiveSessionManager.instance.unsubscribeOnly();
    _countdownTimer?.cancel();
    _ctCountdownTimer?.cancel();
    if (mounted) setState(() => _isSubscribed = false);
  }

  void _onMqttMessage(IrsMqttMessage message) {
    if (!mounted) return;

    switch (message.msgType) {
      case IrsMqttMsgType.quickQuiz:
      case IrsMqttMsgType.examPaper:
        if (message.question != null) {
          unawaited(_processIncomingQuestion(message.question!));
        }
        break;
      case IrsMqttMsgType.answerCompleted:
        final ansUserId = _getAnsUserId();
        if (message.userId == null || message.userId == ansUserId) {
          _showAnswerConfirm();
        }
        break;
      case IrsMqttMsgType.answerConfirm:
        debugPrint('[IRS] 收到作答訊息確認');
        break;
      case IrsMqttMsgType.studentAsk:
        _showInfoDialog(AppLocalizations.of(context).l10nUi_10507b53, message.rawPayload);
        break;
      case IrsMqttMsgType.teacherReply:
        _showInfoDialog(AppLocalizations.of(context).l10nUi_5f62e562, message.rawPayload);
        break;
      case IrsMqttMsgType.heartbeat:
        debugPrint('[IRS] 收到心跳訊息 (98)');
        break;
      case IrsMqttMsgType.unknown:
        debugPrint('[IRS] 未知訊息類型: ${message.rawPayload}');
        break;
    }
  }

  Future<void> _processIncomingQuestion(Map<String, dynamic> q) async {
    final ansUserId = _getAnsUserId();
    final question = IrsRealtimeQuestion.fromJson(q);
    final questionId = question.id;
    final questionType = question.type.toString();

    // 1. seqList 過濾 (僅學生檢查)
    final seqList = question.seqList ?? '';
    if (_isStudentRole() &&
        _currentSeqno != null &&
        _currentSeqno!.isNotEmpty &&
        seqList.isNotEmpty &&
        !seqList.contains(_currentSeqno!)) {
      debugPrint('[IRS] seqList 不包含 $_currentSeqno，忽略題目');
      return;
    }

    // 2. assignStuList 權限檢查
    final assignStuList = q['assignStuList'];
    if (assignStuList is List && assignStuList.isNotEmpty) {
      final isAssigned = assignStuList.any((item) {
        if (item is Map) {
          final stuNo = item['stuNo']?.toString() ?? '';
          return stuNo.contains(ansUserId);
        }
        return false;
      });
      if (!isAssigned) {
        debugPrint('[IRS] 學生 $ansUserId 不在 assignStuList 內，忽略題目');
        return;
      }
    }

    // 3. 檢查題目結束時間 (endTime - now - phoneTimeDiff)
    int periodSeconds = question.period;
    final endTime = _parseServerDateTime(question.answerTime);
    if (endTime != null) {
      final diffSeconds =
          endTime.difference(DateTime.now()).inSeconds - _phoneTimeDiffSeconds;
      if (diffSeconds < 0) {
        debugPrint('[IRS] 題目已逾時 (diff=$diffSeconds)，忽略');
        return;
      }
      if (periodSeconds <= 0 || diffSeconds < periodSeconds) {
        periodSeconds = diffSeconds;
      }
    }

    // 4. 檢查 SharedPreferences 是否已作答過該 questionId
    try {
      final prefs = await SharedPreferences.getInstance();
      final answeredKey = '${ansUserId}_$questionId';
      final alreadyAnswered = prefs.getString(answeredKey) ?? '';
      if (alreadyAnswered.isNotEmpty) {
        debugPrint('[IRS] 題目 $questionId 已經作答過，忽略');
        return;
      }
    } catch (_) {}

    if (!mounted) return;

    if (questionId.isNotEmpty &&
        _activeQuid == questionId &&
        _currentQuestion != null) {
      debugPrint('[IRS] 題目 $questionId 已在畫面作答中，忽略重複推播');
      return;
    }

    // 5. 送出已讀回報 (msgType: "98") via HTTP POST URL_IRS_MQTTSEND
    if (_selectedClassId != null && _selectedTeacherNo != null) {
      unawaited(
        _getMqttService().sendQuestionReceipt(
          classId: _selectedClassId!,
          teacherNo: _selectedTeacherNo!,
          questionId: questionId,
          questionType: questionType,
          ansUserId: ansUserId,
          os: (!kIsWeb && Platform.isIOS) ? 'ios' : 'android',
          version: _cachedAppVersion,
          token: '',
          device: _cachedDeviceModel,
        ),
      );
    }

    setState(() {
      _currentQuestion = question;
      _activeQuid = questionId;
      _selectedOptions.clear();
      _examSingleAnswers.clear();
      _examMultiAnswers.clear();
      _examTextAnswers.clear();
      _textAnswer = '';
      _hasAnswered = false;
    });

    _startCountdown(periodSeconds);

    // 同步題目狀態至持久化工作階段並觸發新題目通知（同題目會自動去重，不在監控清單內也會跳通知）
    IrsLiveSessionManager.instance.recordActiveQuestion(
      question: question,
      remainingSeconds: periodSeconds,
      totalSeconds: question.period > 0 ? question.period : periodSeconds,
      answered: false,
    );
    unawaited(IrsLiveSessionManager.instance.notifyQuestionIfNew(question));

    final snackKey = '${questionId}_${question.content}';
    if (snackKey != _lastSnackBarQuestionKey) {
      _lastSnackBarQuestionKey = snackKey;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
              questionType == '1'
                  ? AppLocalizations.of(context).l10nUi_209696a1
                  : AppLocalizations.of(context).l10nUi_8c33a398(question.content),
            ),
          ),
        );
    }
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    if (seconds <= 0) {
      setState(() {
        _periodCount = 0;
        _totalPeriod = 0;
      });
      return;
    }
    setState(() {
      _periodCount = seconds;
      _totalPeriod = seconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_periodCount > 0) {
        setState(() => _periodCount--);
      } else {
        _countdownTimer?.cancel();
        unawaited(_handleQuestionTimeout());
      }
    });
  }

  Future<void> _handleQuestionTimeout() async {
    final quid = _activeQuid;
    if (quid != null && quid.isNotEmpty && !_hasAnswered) {
      unawaited(
        ref.read(irsProvider.notifier).sendAbnormal(
              quid: quid,
              status: '1',
              studentId: _getAnsUserId(),
            ),
      );
    }
    if (!mounted) return;
    final isQuick = _currentQuestion?.type == 1;
    setState(() {
      _activeQuid = null;
      _lastSnackBarQuestionKey = null;
      _currentQuestion = null;
    });
    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(isQuick ? AppLocalizations.of(context).l10nUi_0c6fad5f : AppLocalizations.of(context).l10nUi_39b4eae1),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).l10nUi_ba0fcf69),
          ),
        ],
      ),
    );
  }

  void _showAnswerConfirm() {
    unawaited(
      showDialog<void>(
        context: context,
        useRootNavigator: false,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).l10nUi_eb9bcb5e),
          content: Text(AppLocalizations.of(context).l10nUi_6fadade6),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).l10nUi_ba0fcf69),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(String title, String content) {
    unawaited(
      showDialog<void>(
        context: context,
        useRootNavigator: false,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).l10nUi_ba0fcf69),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleOption(String optionKey, {required bool isSingle}) {
    setState(() {
      if (isSingle) {
        _selectedOptions
          ..clear()
          ..[optionKey] = true;
      } else {
        _selectedOptions[optionKey] = !(_selectedOptions[optionKey] ?? false);
      }
    });
  }

  Future<void> _markQuestionAnswered(String questionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('${_getAnsUserId()}_$questionId', questionId);
    } catch (_) {}
  }

  Future<void> _submitQuickAnswer(String answer) async {
    final q = _currentQuestion;
    if (q == null ||
        answer.trim().isEmpty ||
        _selectedClassId == null ||
        _selectedTeacherNo == null) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final isDemo = ReviewDemoAccount.isDemoUser(ref.read(authControllerProvider).userId);
      final ok = isDemo
          ? true
          : await _getMqttService()
              .sendAnswer(
                classId: _selectedClassId!,
                teacherNo: _selectedTeacherNo!,
                questionId: q.id,
                questionType: '1',
                ansUserId: _getAnsUserId(),
                ansUserName: _getAnsUserName(),
                answer: answer.trim(),
              )
              .timeout(const Duration(seconds: 12));

      if (!mounted) return;
      if (ok) {
        await _markQuestionAnswered(q.id);
        _countdownTimer?.cancel();
        setState(() {
          _hasAnswered = true;
          _activeQuid = null;
      _lastSnackBarQuestionKey = null;
          _currentQuestion = null;
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_69a54f4b)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitAnswer() async {
    final q = _currentQuestion;
    if (q == null ||
        _selectedClassId == null ||
        _selectedTeacherNo == null) {
      return;
    }

    final ansUserId = _getAnsUserId();
    final ansUserName = _getAnsUserName();
    final isDemo = ReviewDemoAccount.isDemoUser(ref.read(authControllerProvider).userId);

    if (isDemo) {
      _countdownTimer?.cancel();
      IrsLiveSessionManager.instance.hasAnswered = true;
      setState(() {
        _hasAnswered = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_242c3083)),
        );
      }
      return;
    }

    final mqttService = _getMqttService();

    // 試卷題 (questionType == 99)
    if (q.type == 99) {
      final List<Map<String, dynamic>> ansList = <Map<String, dynamic>>[];
      for (int i = 0; i < q.subQuestions.length; i++) {
        final sub = q.subQuestions[i];
        String ans = '';
        if (sub.questionType == '2') {
          ans = _examSingleAnswers[sub.subQuOrder] ?? '';
        } else if (sub.questionType == '3') {
          final selectedSet = _examMultiAnswers[sub.subQuOrder] ?? <String>{};
          // 對齊官方 IRSActivity.java：依選項原順序輸出（如 1_3 而非 3_1）
          final orderedKeys = sub.options
              .map((o) => o.key)
              .where(selectedSet.contains)
              .toList();
          ans = orderedKeys.join('_');
        } else if (sub.questionType == '4') {
          ans = (_examTextAnswers[sub.subQuOrder] ?? '').trim();
        }
        if (ans.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).l10nUi_d95b05f9(i + 1))),
          );
          return;
        }
        ansList.add(<String, dynamic>{
          'order': sub.subQuOrder,
          'ans': ans,
        });
      }

      final confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).l10nUi_17a9f597),
          content: Text(AppLocalizations.of(context).l10nUi_db722863(ansList.length)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(context).commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppLocalizations.of(context).l10nUi_ba0fcf69),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      setState(() => _isSubmitting = true);
      try {
        final ok = await mqttService.sendExamPaperAnswers(
          questionId: q.id,
          ansUserId: ansUserId,
          ansUserName: ansUserName,
          ansList: ansList,
        );
        if (!mounted) return;
        if (ok) {
          await _markQuestionAnswered(q.id);
          _countdownTimer?.cancel();
          setState(() {
            _hasAnswered = true;
            _activeQuid = null;
      _lastSnackBarQuestionKey = null;
            _currentQuestion = null;
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).irsExamAnswersSent)),
          );
        }
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    // 單選 (2) / 多選 (3) / 文字 (4)
    final selectedKeys = q.options.isNotEmpty
        ? q.options
            .map((o) => o.key)
            .where((k) => _selectedOptions[k] == true)
            .toList()
        : _selectedOptions.entries
            .where((e) => e.value)
            .map((e) => e.key)
            .toList();

    final String answerText;
    if (q.type == 3) {
      // Java 多選以 "_" 連接
      answerText = selectedKeys.join('_');
    } else if (q.type == 4) {
      answerText = _textAnswer.trim();
    } else {
      answerText =
          selectedKeys.isNotEmpty ? selectedKeys.first : _textAnswer.trim();
    }

    if (answerText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).l10nUi_6ca95591)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).l10nUi_06dcba99),
        content: Text(
          '${q.content}\n\n${AppLocalizations.of(context).irsAnswerConfirmPrefix(answerText)}',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).l10nUi_ba0fcf69),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      final ok = await mqttService.sendAnswer(
        classId: _selectedClassId!,
        teacherNo: _selectedTeacherNo!,
        questionId: q.id,
        questionType: q.type.toString(),
        ansUserId: ansUserId,
        ansUserName: ansUserName,
        answer: answerText,
      );

      if (!mounted) return;
      if (ok) {
        await _markQuestionAnswered(q.id);
        _countdownTimer?.cancel();
        setState(() {
          _selectedOptions.clear();
          _textAnswer = '';
          _hasAnswered = true;
          _activeQuid = null;
      _lastSnackBarQuestionKey = null;
          _currentQuestion = null;
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_5ad48fcc)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// 送出多題連答 (irs/stu/paperFill)
  Future<void> _submitPaperFillData({bool autoSubmit = false}) async {
    if (_selectedClassId == null || _selectedTeacherNo == null || _isSubmitting) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final answers =
        _paperFillControllers.map((c) => c.text.trim()).toList();
    final filledCount = answers.where((a) => a.isNotEmpty).length;

    if (!autoSubmit) {
      final confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.irsPaperFillConfirmTitle),
          content: Text(
            l10n.irsPaperFillConfirmBody(_paperFillControllers.length, filledCount),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.irsPaperFillConfirmSubmit),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isSubmitting = true);
    try {
      final ok = await ref.read(irsProvider.notifier).submitPaperFill(
            classId: _selectedClassId!,
            studentId: _getAnsUserId(),
            teacherNo: _selectedTeacherNo!,
            secno: _secno,
            username: _getAnsUserName(),
            answers: answers,
          );

      if (!mounted) return;
      if (ok) {
        _ctCountdownTimer?.cancel();
        setState(() {
          _canSubmitPaperFill = false;
          _ctPeriodCount = 0;
        });
        if (autoSubmit) {
          await showDialog<void>(
            context: context,
            useRootNavigator: false,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.irsPaperFillTimeoutTitle),
              content: Text(l10n.irsPaperFillTimeoutBody),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.commonConfirm),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.irsPaperFillSubmitSuccess)),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(irsProvider).historyError ?? l10n.irsPaperFillSubmitFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _addPaperFillField() {
    setState(() {
      _paperFillControllers.add(TextEditingController());
    });
  }

  void _removePaperFillField() {
    if (_paperFillControllers.length <= 1) return;
    setState(() {
      final removed = _paperFillControllers.removeLast();
      removed.dispose();
    });
  }

  String _formatCountdown(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  /// 送出學生提問 (msgType: "3", topic: "stuask")
  Future<void> _sendStudentAsk() async {
    final text = _askController.text.trim();
    if (text.isEmpty ||
        _selectedClassId == null ||
        _selectedTeacherNo == null) {
      return;
    }

    setState(() => _isSendingAsk = true);
    try {
      final ok = await _getMqttService().sendStudentAsk(
        classId: _selectedClassId!,
        teacherNo: _selectedTeacherNo!,
        secno: _secno,
        ansUserId: _getAnsUserId(),
        ansUserName: _getAnsUserName(),
        content: text,
        anonymous: _isAnonymousAsk,
      );
      if (!mounted) return;
      if (ok) {
        _askController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).l10nUi_750fb373)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingAsk = false);
    }
  }

  @override
  void deactivate() {
    super.deactivate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_isLoadingClasses ||
          _isLoadingTeachers ||
          _isAutoConnecting ||
          _isSubmitting ||
          _isSendingAsk) {
        _classesLoadSeq++;
        if (mounted) {
          setState(() {
            _isLoadingClasses = false;
            _isLoadingTeachers = false;
            _isAutoConnecting = false;
            _isSubmitting = false;
            _isSendingAsk = false;
          });
        }
      }
      final pausedAt = _pausedAt;
      if (_classes.isEmpty ||
          (pausedAt != null &&
              DateTime.now().difference(pausedAt).inSeconds >= 30)) {
        unawaited(_loadClasses(silent: _classes.isNotEmpty));
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // 切換分頁離開 IRS 頁面時僅卸載前景 UI 回呼，保留 IrsLiveSessionManager 的 MQTT 連線不中斷
    IrsLiveSessionManager.instance.detachUi();
    _countdownTimer?.cancel();
    _ctCountdownTimer?.cancel();
    _autoSelectTimer?.cancel();
    for (final c in _paperFillControllers) {
      c.dispose();
    }
    _askController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgMonitor = ref.watch(irsBackgroundMonitorProvider);
    final theme = Theme.of(context);

    // 監聽通知點擊事件（即使已在 IRS 分頁也能即時切換至出題課程）
    ref.listen<IrsNotificationTarget?>(
      irsPendingNotificationTargetProvider,
      (previous, next) {
        if (next != null && next.isValid) {
          unawaited(_applyNotificationTarget(next));
        }
      },
    );

    final l10n = AppLocalizations.of(context);
    if (ref.watch(authControllerProvider).isOfflineBypass) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.irsTitle),
        ),
        body: OfflineLockedView(featureName: l10n.irsTitle),
      );
    }
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.irsTitle),
        actions: [
          IconButton(
            icon: Icon(
              bgMonitor.enabled && bgMonitor.watchedCourses.isNotEmpty
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: bgMonitor.enabled && bgMonitor.watchedCourses.isNotEmpty
                  ? theme.colorScheme.primary
                  : null,
            ),
            onPressed: () => context.push(RoutePaths.irsAutoDetect),
            tooltip: l10n.irsAutoDetectTooltip,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push(RoutePaths.irsHistory),
            tooltip: l10n.irsHistoryTooltip,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: context.isWideAspect
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildClassTeacherSelector(theme),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: CustomScrollView(
                      slivers: [
                        if (_nonClassTimeMessage != null)
                          SliverToBoxAdapter(
                            child: _buildNonClassTimeCard(theme),
                          )
                        else ...[
                          if (_isConnected ||
                              _isSubscribed ||
                              _isAutoConnecting ||
                              _currentQuestion != null)
                            SliverToBoxAdapter(
                              child: _buildRealtimeSection(theme),
                            ),
                          if (_canSubmitPaperFill || _ctPeriodCount > 0)
                            SliverToBoxAdapter(
                              child: _buildPaperFillSection(theme),
                            ),
                          if (_isSubscribed && _canAskTeacher)
                            SliverToBoxAdapter(
                              child: _buildAskTeacherSection(theme),
                            ),
                        ],
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 108),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : CustomScrollView(
                slivers: [
                  // 課程/老師選擇區塊 + 連線狀態
                  SliverToBoxAdapter(
                    child: _buildClassTeacherSelector(theme),
                  ),
                  if (_nonClassTimeMessage != null)
                    SliverToBoxAdapter(
                      child: _buildNonClassTimeCard(theme),
                    )
                  else ...[
                    // 即時答題區塊（連線後才顯示）
                    if (_isConnected ||
                        _isSubscribed ||
                        _isAutoConnecting ||
                        _currentQuestion != null)
                      SliverToBoxAdapter(
                        child: _buildRealtimeSection(theme),
                      ),
                    if (_canSubmitPaperFill || _ctPeriodCount > 0)
                      SliverToBoxAdapter(
                        child: _buildPaperFillSection(theme),
                      ),
                    if (_isSubscribed && _canAskTeacher)
                      SliverToBoxAdapter(
                        child: _buildAskTeacherSection(theme),
                      ),
                  ],
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 108),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNonClassTimeCard(ThemeData theme) {
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final detail = l10n.irsNotClassTimeSubtitle;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_busy_rounded,
                size: 32,
                color: cs.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.irsNotClassTimeTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: _isAutoConnecting ? null : _autoConnectAndSubscribe,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.irsRecheck),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassTeacherSelector(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final currentClass =
        _classes.where((c) => c.id == _selectedClassId).firstOrNull;
    final currentTeacher = _teachers
        .where((t) => t.teacherNo == _selectedTeacherNo)
        .firstOrNull;

    if (_isConnected && _isSubscribed) {
      final isEn = locale.languageCode == 'en';
      final courseLabel =
          currentClass?.localizedName(locale) ?? _selectedClassId ?? '';
      final teacherLabel =
          currentTeacher?.localizedName(locale) ?? _selectedTeacherNo ?? '';
      final summaryText = teacherLabel.isNotEmpty
          ? '$courseLabel · $teacherLabel'
          : courseLabel;

      return Card(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.school_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  summaryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: _handleDisconnectIrs,
                icon: const Icon(Icons.link_off_rounded, size: 16),
                label: Text(AppLocalizations.of(context).l10nAuto_5ab65111),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.errorContainer,
                  foregroundColor: theme.colorScheme.onErrorContainer,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.irsRealtimeSettings,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // 自動連線狀態指示
              if (_isAutoConnecting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_selectedClassId != null && _selectedTeacherNo != null)
                _ConnectionBadge(
                  isConnected: _isConnected,
                  label: l10n.irsDisconnected,
                  color: theme.colorScheme.secondary,
                ),
            ],
          ),
          // 依手機時間與課表智慧推薦課程（受設定頁開關控制）
          if (ref.watch(irsSmartRecommendProvider)) ...[
            Builder(
              builder: (context) {
                final scheduleCourses = ref.watch(scheduleProvider).courses;
                final recommendations = recommendIrsCourses(
                  irsClasses: _classes,
                  scheduleCourses: scheduleCourses,
                );
                if (recommendations.isEmpty) {
                  return const SizedBox.shrink();
                }
                final colorScheme = Theme.of(context).colorScheme;
                final textTheme = Theme.of(context).textTheme;
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.irsSmartRecommendBanner,
                              style: textTheme.labelMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: recommendations.map((rec) {
                            final isSelected =
                                _selectedClassId == rec.irsClass.id;
                            final isNow =
                                rec.status == IrsRecommendStatus.inProgress;
                            final subtitleParts = <String>[
                              rec.statusLabel,
                              if (rec.timeLabel.isNotEmpty) rec.timeLabel,
                              if (rec.scheduleCourse.classroom?.isNotEmpty == true)
                                rec.scheduleCourse.classroom!,
                            ];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Material(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                    : colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => _onClassChanged(rec.irsClass.id),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_circle_rounded
                                              : (isNow
                                                  ? Icons.play_circle_filled_rounded
                                                  : Icons.schedule_rounded),
                                          size: 20,
                                          color: isSelected
                                              ? colorScheme.onPrimaryContainer
                                              : (isNow
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurfaceVariant),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            '${rec.irsClass.localizedName(Localizations.localeOf(context))} · ${subtitleParts.join(' ')}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelLarge?.copyWith(
                                              color: isSelected
                                                  ? colorScheme.onPrimaryContainer
                                                  : colorScheme.onSurface,
                                              fontWeight: isNow || isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: isSelected
                                              ? colorScheme.onPrimaryContainer
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          // 課程選擇（防重複 ID、防 value 脫鉤，空清單時提供一鍵重新載入）
          Builder(
            builder: (context) {
              final locale = Localizations.localeOf(context);
              final isEn = locale.languageCode == 'en';
              final uniqueClasses = _dedupeClasses(_classes);
              final validClassId =
                  uniqueClasses.any((c) => c.id == _selectedClassId)
                      ? _selectedClassId
                      : null;

              if (uniqueClasses.isEmpty) {
                return OutlinedButton.icon(
                  onPressed: _isLoadingClasses ? null : _loadClasses,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: _isLoadingClasses
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(
                    _isLoadingClasses
                        ? (AppLocalizations.of(context).l10nAuto_f059dd67)
                        : (AppLocalizations.of(context).l10nAuto_90e17999),
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                key: ValueKey<String>(
                  'irs_class_${uniqueClasses.length}_${validClassId ?? ''}',
                ),
                value: validClassId,
                isExpanded: true,
                items: uniqueClasses.map((c) {
                  return DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(
                      c.localizedName(locale),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: _onClassChanged,
                decoration: InputDecoration(
                  labelText: l10n.irsSelectCourse,
                  prefixIcon: const Icon(Icons.school_outlined, size: 20),
                  suffixIcon: _isLoadingClasses
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
          if (currentClass != null &&
              ((currentClass.startTime?.isNotEmpty == true) ||
                  (currentClass.endTime?.isNotEmpty == true))) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                '${AppLocalizations.of(context).l10nAuto_cb5bcc55}${_formatTimeRange(currentClass.startTime ?? '', currentClass.endTime ?? '')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 老師選擇（防重複 ID、防 value 脫鉤，載入中顯示進度，失敗時可點擊重試）
          Builder(
            builder: (context) {
              final locale = Localizations.localeOf(context);
              final isEn = locale.languageCode == 'en';
              final uniqueTeachers = _dedupeTeachers(_teachers);
              final validTeacherNo = uniqueTeachers
                      .any((t) => t.teacherNo == _selectedTeacherNo)
                  ? _selectedTeacherNo
                  : null;

              if (_selectedClassId != null &&
                  _selectedClassId!.isNotEmpty &&
                  uniqueTeachers.isEmpty &&
                  !_isLoadingTeachers) {
                return OutlinedButton.icon(
                  onPressed: () =>
                      _reloadTeachersForSelectedClass(_selectedClassId!),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(
                    AppLocalizations.of(context).l10nAuto_5f582762,
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                key: ValueKey<String>(
                  'irs_teacher_${_selectedClassId ?? ''}_${uniqueTeachers.length}_${validTeacherNo ?? ''}',
                ),
                value: validTeacherNo,
                isExpanded: true,
                items: uniqueTeachers.map((t) {
                  return DropdownMenuItem<String>(
                    value: t.teacherNo,
                    child: Text(
                      t.localizedName(locale),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged:
                    uniqueTeachers.isEmpty ? null : _onTeacherChanged,
                decoration: InputDecoration(
                  labelText: l10n.irsSelectTeacher,
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                  suffixIcon: _isLoadingTeachers
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildRealtimeSection(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.live_tv,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.irsRealtimeQuiz,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_selectedClassId == null || _selectedTeacherNo == null)
                Text(
                  l10n.irsSelectPrompt,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else if (!_isSubscribed && !_isAutoConnecting)
                OutlinedButton.icon(
                  onPressed: _autoConnectAndSubscribe,
                  icon: const Icon(Icons.cloud_upload, size: 18),
                  label: Text(l10n.irsManualConnect),
                )
              else if (_isAutoConnecting)
                Text(
                  l10n.irsConnecting,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                _ConnectionBadge(
                  isConnected: _isConnected,
                  label: _isSubscribed ? l10n.irsConnected : l10n.irsConnecting,
                  color: _isConnected
                      ? theme.colorScheme.tertiary
                      : theme.colorScheme.secondary,
                ),
            ],
          ),

          // 當前題目顯示區
          if (_isSubscribed || _currentQuestion != null) ...[
            const SizedBox(height: 12),
            if (_currentQuestion != null)
              _buildCurrentQuestionCard(theme)
            else
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.hourglass_empty_rounded,
                        size: 24,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.irsWaitingQuestion,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildCurrentQuestionCard(ThemeData theme) {
    final q = _currentQuestion!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  q.content,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_periodCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _periodCount <= 10
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_periodCount}s',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (_periodCount > 0) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _totalPeriod > 0
                  ? (_periodCount / _totalPeriod).clamp(0.0, 1.0)
                  : 0,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: _periodCount <= 10
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
          const SizedBox(height: 12),
          if (q.imagePath != null && q.imagePath!.isNotEmpty) ...[
            GestureDetector(
              onTap: () => unawaited(_showImageDialog(q.imagePath!)),
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                    width: 0.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.image, size: 32),
                    const SizedBox(height: 4),
                    Text(AppLocalizations.of(context).l10nUi_42b71eab),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (q.type == 1)
            _buildQuickQuizInputs(theme)
          else if (q.type == 99)
            _buildExamPaperInputs(theme, q)
          else
            _buildStandardQuestionInputs(theme, q),
        ],
      ),
    );
  }

  Widget _buildQuickQuizInputs(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List<Widget>.generate(5, (index) {
            final value = '${index + 1}';
            return FilledButton.tonal(
              onPressed:
                  _isSubmitting ? null : () => _submitQuickAnswer(value),
              child: Text(value),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).l10nUi_a2fd3dfe,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => _textAnswer = v,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _isSubmitting
                  ? null
                  : () => _submitQuickAnswer(_textAnswer),
              child: Text(AppLocalizations.of(context).l10nAuto_8bd8c307),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStandardQuestionInputs(
    ThemeData theme,
    IrsRealtimeQuestion q,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (q.options.isNotEmpty) ...<Widget>[
          Text(
            AppLocalizations.of(context).l10nUi_308e00f0,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (q.type == 3)
            ...q.options.map((option) {
              final isSelected = _selectedOptions[option.key] ?? false;
              return CheckboxListTile(
                value: isSelected,
                onChanged: (_) => _toggleOption(option.key, isSingle: false),
                title: Text(
                  '${option.key}. ${option.value}',
                  style: theme.textTheme.bodySmall,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              );
            })
          else
            RadioGroup<String>(
              groupValue: _selectedOptions.entries
                  .firstWhere(
                    (e) => e.value,
                    orElse: () => const MapEntry<String, bool>('', false),
                  )
                  .key,
              onChanged: (value) {
                if (value != null) _toggleOption(value, isSingle: true);
              },
              child: Column(
                children: q.options.map((option) {
                  return RadioListTile<String>(
                    value: option.key,
                    title: Text(
                      '${option.key}. ${option.value}',
                      style: theme.textTheme.bodySmall,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (q.type == 4) ...<Widget>[
          TextField(
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).l10nUi_8ebb8847,
              border: OutlineInputBorder(),
              isDense: true,
            ),
            maxLines: 2,
            onChanged: (v) => _textAnswer = v,
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isSubmitting ? null : _submitAnswer,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send, size: 18),
            label: Text(_isSubmitting ? AppLocalizations.of(context).l10nUi_ba34bf4e : AppLocalizations.of(context).l10nUi_53c5b8b0),
          ),
        ),
      ],
    );
  }

  bool _isExamSubQuestionAnswered(IrsRealtimeSubQuestion sub) {
    if (sub.questionType == '2') {
      return (_examSingleAnswers[sub.subQuOrder] ?? '').isNotEmpty;
    }
    if (sub.questionType == '3') {
      return (_examMultiAnswers[sub.subQuOrder] ?? <String>{}).isNotEmpty;
    }
    return (_examTextAnswers[sub.subQuOrder] ?? '').trim().isNotEmpty;
  }

  String _examSubTypeLabel(String type) {
    switch (type) {
      case '2':
        return '單選';
      case '3':
        return '多選';
      case '4':
        return '填空';
      default:
        return AppLocalizations.of(context).l10nUi_6b078ba1;
    }
  }

  Widget _buildExamPaperInputs(ThemeData theme, IrsRealtimeQuestion q) {
    final cs = theme.colorScheme;
    final total = q.subQuestions.length;
    final answeredCount =
        q.subQuestions.where(_isExamSubQuestionAnswered).length;
    final progress = total > 0 ? answeredCount / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // 作答進度列
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '試卷作答進度',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    '已完成 $answeredCount / $total 題',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: answeredCount == total ? cs.tertiary : cs.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: answeredCount == total ? cs.tertiary : cs.primary,
                ),
              ),
            ],
          ),
        ),
        ...q.subQuestions.asMap().entries.map((entry) {
          final index = entry.key;
          final sub = entry.value;
          final isAnswered = _isExamSubQuestionAnswered(sub);
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isAnswered
                    ? cs.tertiary.withValues(alpha: 0.55)
                    : cs.outlineVariant,
                width: isAnswered ? 1.2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _examSubTypeLabel(sub.questionType),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isAnswered
                              ? cs.tertiaryContainer
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              isAnswered
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 13,
                              color: isAnswered
                                  ? cs.onTertiaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isAnswered ? '已作答' : '未作答',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isAnswered
                                    ? cs.onTertiaryContainer
                                    : cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${index + 1}. ${sub.description}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  if (sub.imgPath != null && sub.imgPath!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          unawaited(_showImageDialog(sub.imgPath!)),
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(AppLocalizations.of(context).l10nUi_d5ff8264),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (sub.questionType == '2')
                    RadioGroup<String>(
                      groupValue: _examSingleAnswers[sub.subQuOrder] ?? '',
                      onChanged: (val) {
                        if (val != null) {
                          setState(
                            () => _examSingleAnswers[sub.subQuOrder] = val,
                          );
                        }
                      },
                      child: Column(
                        children: sub.options.map((opt) {
                          return RadioListTile<String>(
                            value: opt.key,
                            title: Text('${opt.key}. ${opt.value}'),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          );
                        }).toList(),
                      ),
                    )
                  else if (sub.questionType == '3')
                    Column(
                      children: sub.options.map((opt) {
                        final selected =
                            _examMultiAnswers[sub.subQuOrder] ?? <String>{};
                        return CheckboxListTile(
                          value: selected.contains(opt.key),
                          onChanged: (checked) {
                            setState(() {
                              final set = Set<String>.from(selected);
                              if (checked == true) {
                                set.add(opt.key);
                              } else {
                                set.remove(opt.key);
                              }
                              _examMultiAnswers[sub.subQuOrder] = set;
                            });
                          },
                          title: Text('${opt.key}. ${opt.value}'),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }).toList(),
                    )
                  else
                    TextField(
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).l10nUi_8ebb8847,
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      maxLines: 2,
                      onChanged: (v) {
                        setState(() {
                          _examTextAnswers[sub.subQuOrder] = v;
                        });
                      },
                    ),
                ],
              ),
            ),
          );
        }),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isSubmitting ? null : _submitAnswer,
            icon: _isSubmitting
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.onPrimary,
                    ),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(
              _isSubmitting
                  ? '送出中...'
                  : '送出試卷（已完成 $answeredCount / $total 題）',
            ),
          ),
        ),
      ],
    );
  }

  // 試卷用的答案暫存
  final Map<int, String> _examSingleAnswers = <int, String>{};
  final Map<int, Set<String>> _examMultiAnswers = <int, Set<String>>{};
  final Map<int, String> _examTextAnswers = <int, String>{};

  Future<void> _showImageDialog(String imagePath) async {
    final imageUrl =
        imagePath.startsWith('http') ? imagePath : '$_irsImageBaseUrl$imagePath';
    try {
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(response.data ?? <int>[]);

      if (!mounted) return;
      unawaited(
        showDialog<void>(
          context: context,
          useRootNavigator: false,
          builder: (ctx) => Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 16),
                const Text(
                  '圖片題目',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                InteractiveViewer(
                  maxScale: 3.0,
                  child: Image.memory(bytes),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(AppLocalizations.of(context).commonClose),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).l10nUi_45d1d843(e))),
      );
    }
  }

  Widget _buildPaperFillSection(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    final cs = theme.colorScheme;
    final canSubmit =
        (_canSubmitPaperFill || _ctPeriodCount > 0) && !_isSubmitting;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _isMultiQuestionExpanded = !_isMultiQuestionExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_note_rounded, color: cs.primary, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.irsPaperFillTitle(_paperFillControllers.length),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_ctPeriodCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _ctPeriodCount <= 30
                            ? cs.errorContainer
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: _ctPeriodCount <= 30
                                ? cs.onErrorContainer
                                : cs.onPrimaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatCountdown(_ctPeriodCount),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: _ctPeriodCount <= 30
                                  ? cs.onErrorContainer
                                  : cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    _isMultiQuestionExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isMultiQuestionExpanded) ...<Widget>[
            const SizedBox(height: 12),
          ...List<Widget>.generate(_paperFillControllers.length, (index) {
            final isLast = index == _paperFillControllers.length - 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _paperFillControllers[index],
                      textInputAction:
                          isLast ? TextInputAction.done : TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: l10n.irsPaperFillInputHint(index + 1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          // 對齊官方 IRSActivity.java btn41 / btn42：可動態增減題數
          Row(
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _addPaperFillField,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.irsPaperFillAddQuestion),
              ),
              const SizedBox(width: 8),
              if (_paperFillControllers.length > 1)
                TextButton.icon(
                  onPressed: _isSubmitting ? null : _removePaperFillField,
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  label: Text(l10n.irsPaperFillRemoveQuestion),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canSubmit ? _submitPaperFillData : null,
              icon: _isSubmitting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cs.onPrimary,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSubmitting
                    ? l10n.irsAskSending
                    : (_ctPeriodCount > 0
                        ? l10n.irsPaperFillSubmitAuto
                        : l10n.irsPaperFillSubmit),
              ),
            ),
          ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildAskTeacherSection(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppLocalizations.of(context).irsAskTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _askController,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).irsAskHint,
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Checkbox(
                value: _isAnonymousAsk,
                onChanged: (v) =>
                    setState(() => _isAnonymousAsk = v ?? false),
              ),
              Text(
                AppLocalizations.of(context).irsAskAnonymous,
                style: theme.textTheme.bodyMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed:
                    _isSendingAsk ? null : _sendStudentAsk,
                icon: _isSendingAsk
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.question_answer),
                label: Text(
                  _isSendingAsk
                      ? AppLocalizations.of(context).irsAskSending
                      : AppLocalizations.of(context).irsAskSend,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  String _formatTimeRange(String start, String end) {
    try {
      final startDate = DateTime.parse(start);
      final endDate = DateTime.parse(end);
      return '${startDate.month}/${startDate.day} ${startDate.hour}:${startDate.minute.toString().padLeft(2, '0')} - ${endDate.hour}:${endDate.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '$start - $end';
    }
  }
}

/// 連線狀態徽章
class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({
    required this.isConnected,
    required this.label,
    required this.color,
  });

  final bool isConnected;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected ? Icons.check_circle : Icons.sync,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 問卷卡片
class _QuestionnaireCard extends StatelessWidget {
  const _QuestionnaireCard({
    required this.questionnaire,
    required this.onTap,
  });

  final IrsQuestionnaire questionnaire;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSubmitted = questionnaire.isSubmitted;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: InkWell(
        onTap: isSubmitted ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      questionnaire.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isSubmitted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '已完成',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                questionnaire.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.help_outline,
                    label: AppLocalizations.of(context).l10nUi_da3fb5bb(questionnaire.questionCount),
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.access_time,
                    label: _formatTimeRange(questionnaire.startTime, questionnaire.endTime),
                    color: theme.colorScheme.secondary,
                  ),
                  if (questionnaire.category != null) ...[
                    const SizedBox(width: 8),
                    _InfoChip(
                      icon: Icons.category_outlined,
                      label: questionnaire.category!,
                      color: theme.colorScheme.tertiary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeRange(String start, String end) {
    try {
      final startDate = DateTime.parse(start);
      final endDate = DateTime.parse(end);
      return '${startDate.month}/${startDate.day} - ${endDate.month}/${endDate.day}';
    } catch (_) {
      return '$start - $end';
    }
  }
}

/// 資訊晶片
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}