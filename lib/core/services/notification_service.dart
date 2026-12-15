// 本地通知服務：負責 IRS 新題目提醒通知與點擊深層導航至答題頁面

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// 點擊 IRS 題目通知後的導航目標
class IrsNotificationTarget {
  const IrsNotificationTarget({
    required this.classId,
    required this.teacherNo,
    this.className = '',
    this.teacherName = '',
    this.seqno,
    this.quid,
  });

  factory IrsNotificationTarget.fromJson(Map<String, dynamic> json) {
    return IrsNotificationTarget(
      classId: json['classId']?.toString() ?? '',
      teacherNo: json['teacherNo']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      seqno: json['seqno']?.toString(),
      quid: json['quid']?.toString(),
    );
  }

  final String classId;
  final String teacherNo;
  final String className;
  final String teacherName;
  final String? seqno;
  final String? quid;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'classId': classId,
        'teacherNo': teacherNo,
        'className': className,
        'teacherName': teacherName,
        'seqno': seqno,
        'quid': quid,
      };

  bool get isValid => classId.isNotEmpty && teacherNo.isNotEmpty;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String irsChannelId = 'irs_question_alerts';
  static const String irsChannelName = 'IRS 即時題目提醒';
  static const String irsChannelDesc = '背景偵測到課程發佈新的 IRS 即時題目時發出提醒通知';
  static const MethodChannel _nativeMonitorChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<IrsNotificationTarget> _tapController =
      StreamController<IrsNotificationTarget>.broadcast();
  final StreamController<String> _routeController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  bool _tzInitialized = false;
  IrsNotificationTarget? _pendingTarget;
  String? _pendingRoute;

  static const int _iosReminderIdBase = 71000;
  static const int _maxIosReminders = 48;

  void _ensureTimezoneInitialized() {
    if (_tzInitialized) return;
    _tzInitialized = true;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Taipei'));
    } catch (_) {}
  }

  /// 點擊 IRS 題目通知事件串流
  Stream<IrsNotificationTarget> get onTap => _tapController.stream;

  /// 點擊上課提醒通知／常駐通知／桌面小工具路由事件串流
  Stream<String> get onRouteTap => _routeController.stream;

  /// 取出並清除冷啟動或尚未消費的 IRS 通知目標
  IrsNotificationTarget? consumePendingTarget() {
    final target = _pendingTarget;
    _pendingTarget = null;
    return target;
  }

  /// 取出並清除冷啟動或尚未消費的目標路由（如 `/schedule`、`/irs`）
  String? consumePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  /// 初始化本地通知（應於 main() 中呼叫一次）
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );

      // 建立 Android 高優先級通知頻道
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          irsChannelId,
          irsChannelName,
          description: irsChannelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

      // 檢查是否由點擊通知冷啟動
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        final payload = launchDetails?.notificationResponse?.payload;
        final target = _parsePayload(payload);
        if (target != null && target.isValid) {
          _pendingTarget = target;
        }
      }

      // 接聽原生 Android IRS 前景服務、上課提醒通知與桌面小工具點擊
      if (!kIsWeb && Platform.isAndroid) {
        _nativeMonitorChannel.setMethodCallHandler((call) async {
          if (call.method == 'onNotificationTap') {
            final payload = call.arguments?.toString();
            final target = _parsePayload(payload);
            if (target != null && target.isValid) {
              _pendingTarget = target;
              _tapController.add(target);
            }
          } else if (call.method == 'onTargetRoute') {
            final route = call.arguments?.toString().trim();
            if (route != null && _isAllowedTargetRoute(route)) {
              _pendingRoute = route;
              _routeController.add(route);
            }
          }
        });
        try {
          final nativePayload = await _nativeMonitorChannel
              .invokeMethod<String>('consumePendingNotificationPayload');
          final target = _parsePayload(nativePayload);
          if (target != null && target.isValid) {
            _pendingTarget = target;
          }
        } catch (e) {
          debugPrint('[NotificationService] 讀取原生通知 payload 失敗: $e');
        }
        try {
          final nativeRoute = await _nativeMonitorChannel
              .invokeMethod<String>('consumePendingTargetRoute');
          final trimmed = nativeRoute?.trim();
          if (trimmed != null && _isAllowedTargetRoute(trimmed)) {
            _pendingRoute = trimmed;
          }
        } catch (e) {
          debugPrint('[NotificationService] 讀取原生目標路由失敗: $e');
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] 初始化失敗: $e');
    }
  }

  /// 驗證原生 Intent 傳入的目標路由是否屬於合法白名單（防止外部惡意 Intent 導航）
  bool _isAllowedTargetRoute(String route) {
    const allowedPrefixes = <String>[
      '/home',
      '/schedule',
      '/scores',
      '/irs',
      '/mail',
      '/calendar',
      '/classroom',
      '/news',
      '/campus-links',
      '/traffic',
      '/settings',
    ];
    if (!route.startsWith('/') || route.contains('://') || route.contains('..')) {
      return false;
    }
    return allowedPrefixes.any(
      (prefix) => route == prefix || route.startsWith('$prefix/'),
    );
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final target = _parsePayload(response.payload);
    if (target == null || !target.isValid) return;
    _pendingTarget = target;
    _tapController.add(target);
  }

  IrsNotificationTarget? _parsePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        return IrsNotificationTarget.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (e) {
      debugPrint('[NotificationService] 解析通知 payload 失敗: $e');
    }
    return null;
  }

  DateTime? _lastIrsConnAlertAt;

  /// IRS 連線異常／斷線立即警告通知（20 秒內去重避免重連洗版）
  Future<void> showIrsConnectionAlertNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    final now = DateTime.now();
    if (_lastIrsConnAlertAt != null &&
        now.difference(_lastIrsConnAlertAt!).inSeconds < 20) {
      return;
    }
    _lastIrsConnAlertAt = now;

    if (!_initialized) {
      await initialize();
    }

    try {
      await _plugin.show(
        id: 88001,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            irsChannelId,
            irsChannelName,
            channelDescription: irsChannelDesc,
            importance: Importance.max,
            priority: Priority.high,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.message,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
        payload: '/irs',
      );
    } catch (e) {
      debugPrint('[NotificationService] 發送 IRS 連線警告通知失敗: $e');
    }
  }

  /// 連線恢復後自動撤銷 IRS 連線異常／斷線警告通知
  Future<void> cancelIrsConnectionAlertNotification() async {
    _lastIrsConnAlertAt = null;
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: 88001);
    } catch (_) {}
  }

  /// 顯示 IRS 新題目提醒通知
  Future<void> showIrsQuestionNotification({
    required IrsNotificationTarget target,
    required String questionPreview,
  }) async {
    if (kIsWeb) return;
    // App 在前景使用中時不彈出重複系統通知（畫面已即時顯示題目）
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      return;
    }
    if (!_initialized) {
      await initialize();
    }

    // 跨層去重：若原生背景服務或 Flutter 近期已通知過同一題，不再重複發送
    final dedupKey = (target.quid != null && target.quid!.isNotEmpty)
        ? '${target.classId}:${target.quid}'
        : '${target.classId}:${questionPreview.trim().hashCode}';
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final raw = prefs.getString('irs_notified_quiz_keys');
      final Map<String, dynamic> map =
          raw != null && raw.isNotEmpty ? (jsonDecode(raw) as Map<String, dynamic>) : {};
      // 清除超過 10 分鐘的舊紀錄
      map.removeWhere((_, v) => v is! int || nowMs - v > 10 * 60 * 1000);
      if (map.containsKey(dedupKey)) {
        return;
      }
      map[dedupKey] = nowMs;
      await prefs.setString('irs_notified_quiz_keys', jsonEncode(map));
    } catch (_) {}

    final courseLabel =
        target.className.isNotEmpty ? target.className : target.classId;
    final title = 'IRS 新題目提醒 · $courseLabel';
    final body = questionPreview.trim().isNotEmpty
        ? questionPreview.trim()
        : '老師已推送新題目，點擊立即前往作答';

    final notificationId =
        (target.quid?.hashCode ?? DateTime.now().millisecondsSinceEpoch)
            .abs()
            .remainder(100000);

    try {
      await _plugin.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            irsChannelId,
            irsChannelName,
            channelDescription: irsChannelDesc,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            ticker: title,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBanner: true,
            presentList: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        payload: jsonEncode(target.toJson()),
      );
    } catch (e) {
      debugPrint('[NotificationService] 顯示通知失敗: $e');
    }
  }

  /// 請求 iOS 本地通知權限
  Future<bool> requestIosPermissions() async {
    if (kIsWeb || !Platform.isIOS) return true;
    if (!_initialized) {
      await initialize();
    }
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final granted = await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return granted ?? false;
  }

  /// iOS 專用：在上課前 5 分鐘排程每週循環本地提醒（即使 App 關閉也能通知，點擊即跳轉該課 IRS 答題頁）
  Future<void> syncIosClassReminders(
    List<Map<String, dynamic>> scheduledWindows,
  ) async {
    if (kIsWeb || !Platform.isIOS) return;
    if (!_initialized) {
      await initialize();
    }
    _ensureTimezoneInitialized();
    await cancelIosClassReminders();

    if (scheduledWindows.isEmpty) return;

    final now = tz.TZDateTime.now(tz.local);
    int idx = 0;
    for (final w in scheduledWindows) {
      if (idx >= _maxIosReminders) break;
      final weekday = (w['weekday'] as num?)?.toInt() ?? 0;
      final startMin = (w['startMin'] as num?)?.toInt() ?? -1;
      if (weekday < 1 || weekday > 7 || startMin < 0) continue;

      final triggerMin = (startMin - 5).clamp(0, 24 * 60 - 1);
      final hour = triggerMin ~/ 60;
      final minute = triggerMin % 60;

      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final target = IrsNotificationTarget(
        classId: w['classId']?.toString() ?? '',
        teacherNo: w['teacherNo']?.toString() ?? '',
        className: w['className']?.toString() ?? '',
        teacherName: w['teacherName']?.toString() ?? '',
        seqno: w['seqno']?.toString(),
      );
      if (!target.isValid) continue;

      final courseLabel =
          target.className.isNotEmpty ? target.className : target.classId;
      try {
        await _plugin.zonedSchedule(
          id: _iosReminderIdBase + idx,
          title: '即將上課 · $courseLabel',
          body: '5 分鐘後開始上課，點擊開啟 IRS 即時題目監控與作答',
          scheduledDate: scheduled,
          notificationDetails: const NotificationDetails(
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBanner: true,
              presentList: true,
              presentBadge: true,
              presentSound: true,
              interruptionLevel: InterruptionLevel.timeSensitive,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: jsonEncode(target.toJson()),
        );
        idx++;
      } catch (e) {
        debugPrint('[NotificationService] 排程 iOS 上課提醒失敗: $e');
      }
    }
  }

  /// 取消所有 iOS 上課前排程提醒
  Future<void> cancelIosClassReminders() async {
    if (kIsWeb || !Platform.isIOS) return;
    if (!_initialized) {
      await initialize();
    }
    for (int i = 0; i < _maxIosReminders; i++) {
      try {
        await _plugin.cancel(id: _iosReminderIdBase + i);
      } catch (_) {}
    }
  }
}
