// 本地通知服務：負責 FCM 前景推播、IRS 連線異常警示與原生通知點擊深層導航

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../routing/entry_navigation.dart';
import '../utils/logger.dart';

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
  static const String fcmChannelId = 'fcm_channel';
  static const String fcmChannelName = 'FCM 推播通知';
  static const String fcmChannelDesc = 'Ikmu Plus 系統公告與即時推播通知';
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
  bool _launchedFromExternalEntry = false;
  IrsNotificationTarget? _pendingTarget;
  String? _pendingRoute;

  /// 本次 App 啟動是否由外部入口觸發（通知、課表小工具、信箱捷徑等）
  bool get launchedFromExternalEntry => _launchedFromExternalEntry;

  /// 是否已偵測到外部入口（含尚未消費的 pending 目標與已消費但仍屬於本次啟動的外部入口）
  bool get hasExternalEntry =>
      _launchedFromExternalEntry ||
      _pendingTarget != null ||
      (_pendingRoute != null && _pendingRoute!.isNotEmpty);

  /// 標記本次啟動為外部入口（通知點擊、小工具、捷徑或 FCM 推播開啟）
  void markExternalLaunch() {
    _launchedFromExternalEntry = true;
  }

  @visibleForTesting
  void resetExternalEntryForTesting() {
    _launchedFromExternalEntry = false;
    _pendingTarget = null;
    _pendingRoute = null;
  }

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

  /// 外部入口統一分派目標路由（驗證白名單；已有監聽者直接派發，否則暫存供冷啟動消費）
  bool handleExternalRoute(String? rawRoute) {
    final normalized = normalizeEntryRoute(rawRoute);
    if (normalized == null) return false;
    _launchedFromExternalEntry = true;
    if (_routeController.hasListener) {
      _pendingRoute = null;
      _pendingTarget = null;
      _routeController.add(normalized);
    } else {
      _pendingRoute = normalized;
      _pendingTarget = null;
    }
    return true;
  }

  /// 外部入口統一分派 IRS 題目通知目標（已有監聽者直接派發，否則暫存供冷啟動消費）
  bool handleExternalIrsTarget(IrsNotificationTarget? target) {
    if (target == null || !target.isValid) return false;
    _launchedFromExternalEntry = true;
    if (_tapController.hasListener) {
      _pendingTarget = null;
      _pendingRoute = null;
      _tapController.add(target);
    } else {
      _pendingTarget = target;
      _pendingRoute = null;
    }
    return true;
  }

  /// 統一解析本地通知 payload：同時支援白名單路由（如 `/irs`、FCM 路由）與 IRS JSON payload
  void dispatchNotificationPayload(String? payload) {
    if (payload == null) return;
    final trimmed = payload.trim();
    if (trimmed.isEmpty) return;

    final normalizedRoute = normalizeEntryRoute(trimmed);
    if (normalizedRoute != null) {
      handleExternalRoute(normalizedRoute);
      return;
    }

    final target = _parsePayload(trimmed);
    if (target != null && target.isValid) {
      handleExternalIrsTarget(target);
    }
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

      // 建立 Android 高優先級通知頻道（IRS 題目提醒 + FCM 系統推播）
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
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          fcmChannelId,
          fcmChannelName,
          description: fcmChannelDesc,
          importance: Importance.high,
          playSound: true,
        ),
      );

      // 檢查是否由點擊本地通知冷啟動（支援 IRS JSON payload 與路由字串 payload）
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        markExternalLaunch();
        dispatchNotificationPayload(launchDetails?.notificationResponse?.payload);
      }
    } catch (e) {
      logger.w('[NotificationService] 初始化失敗', error: e);
    }

    // 接聽原生 Android IRS 前景服務、上課提醒通知與桌面小工具點擊
    // 獨立於 flutter_local_notifications try/catch，避免插件錯誤阻斷冷啟動外部入口導航
    if (!kIsWeb && Platform.isAndroid) {
      _nativeMonitorChannel.setMethodCallHandler((call) async {
        if (call.method == 'onNotificationTap') {
          final payload = call.arguments?.toString();
          dispatchNotificationPayload(payload);
          return true;
        } else if (call.method == 'onTargetRoute') {
          final route = call.arguments?.toString();
          return handleExternalRoute(route);
        }
        return null;
      });
      try {
        final nativePayload = await _nativeMonitorChannel
            .invokeMethod<String>('consumePendingNotificationPayload');
        if (nativePayload != null && nativePayload.isNotEmpty) {
          markExternalLaunch();
          dispatchNotificationPayload(nativePayload);
        }
      } catch (e) {
        logger.w('[NotificationService] 讀取原生通知 payload 失敗', error: e);
      }
      try {
        final nativeRoute = await _nativeMonitorChannel
            .invokeMethod<String>('consumePendingTargetRoute');
        if (nativeRoute != null && nativeRoute.isNotEmpty) {
          markExternalLaunch();
          handleExternalRoute(nativeRoute);
        }
      } catch (e) {
        logger.w('[NotificationService] 讀取原生目標路由失敗', error: e);
      }
    }
  }

  /// 顯示 FCM 前景推播本地通知（共用單一 plugin 實例，避免覆寫本地通知點擊回呼）
  Future<void> showFcmNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize();
    }
    try {
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            fcmChannelId,
            fcmChannelName,
            channelDescription: fcmChannelDesc,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
    } catch (e) {
      logger.w('[NotificationService] 顯示 FCM 本地通知失敗', error: e);
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    markExternalLaunch();
    dispatchNotificationPayload(response.payload);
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
      logger.w('[NotificationService] 解析通知 payload 失敗', error: e);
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
      logger.w('[NotificationService] 發送 IRS 連線警告通知失敗', error: e);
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
        logger.w('[NotificationService] 排程 iOS 上課提醒失敗', error: e);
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
