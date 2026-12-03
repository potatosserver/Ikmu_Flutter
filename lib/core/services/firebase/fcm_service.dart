// FCM 推播服務：管理 Token 取得／自動刷新同步至 Firestore，以及前景／背景訊息通知顯示

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'device_id_service.dart';
import 'firebase_core_service.dart';

/// 背景 FCM 訊息入口（頂層函式，供 Android/iOS 背景喚醒使用）
@pragma('vm:entry-point')
Future<void> ikmuFirebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FirebaseCoreService.instance.ensureInitialized();
  if (kDebugMode) {
    debugPrint('[FCM] 收到背景推播: ${message.messageId}');
  }
}

class FcmTokenService {
  FcmTokenService._();
  static final FcmTokenService instance = FcmTokenService._();

  String? _cachedToken;
  bool _refreshListening = false;

  Future<String?> getToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }

    try {
      final ready = await FirebaseCoreService.instance.ensureInitialized();
      if (!ready) return null;

      final messaging = FirebaseMessaging.instance;
      if (!_refreshListening) {
        _refreshListening = true;
        messaging.onTokenRefresh.listen(_onTokenRefresh);
      }

      _cachedToken = await messaging.getToken();
      if (kDebugMode && _cachedToken != null && _cachedToken!.length >= 8) {
        debugPrint('[FcmToken] Token: ${_cachedToken!.substring(0, 8)}...');
      }
      return _cachedToken;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FcmToken] 取得 Token 失敗: $e');
      }
      return null;
    }
  }

  /// 供外部手動請求通知權限使用
  Future<void> requestPermission() async {
    try {
      final ready = await FirebaseCoreService.instance.ensureInitialized();
      if (!ready) return;
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: false,
        provisional: false,
      );
      if (kDebugMode) {
        debugPrint('[FcmToken] 推播權限狀態: ${settings.authorizationStatus}');
      }
    } catch (_) {}
  }

  Future<void> _onTokenRefresh(String newToken) async {
    _cachedToken = newToken;
    try {
      final deviceInfo = await DeviceIdHelper.getDeviceInfo();
      final deviceId = deviceInfo['id']!;
      await FirebaseFirestore.instance
          .collection('device_stats')
          .doc(deviceId)
          .set(
        <String, dynamic>{
          'fcm_token': newToken,
          'last_active': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (kDebugMode) {
        debugPrint('[FcmToken] Firestore fcm_token 已自動刷新');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FcmToken] Firestore fcm_token 更新失敗: $e');
      }
    }
  }
}

class FcmMessageHandler {
  FcmMessageHandler._();
  static final FcmMessageHandler instance = FcmMessageHandler._();

  static const String fcmChannelId = 'fcm_channel';
  static const String fcmChannelName = 'FCM 推播通知';
  static const String fcmChannelDesc = 'Ikmu Plus 系統公告與即時推播通知';

  bool _registered = false;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  Future<void> registerListeners() async {
    if (_registered || kIsWeb) return;
    final ready = await FirebaseCoreService.instance.ensureInitialized();
    if (!ready) return;

    _registered = true;
    await _initLocalChannel();

    FirebaseMessaging.onBackgroundMessage(
      ikmuFirebaseMessagingBackgroundHandler,
    );
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
    await _checkInitialMessage();

    if (kDebugMode) {
      debugPrint('[FcmHandler] FCM 推播監聽已註冊');
    }
  }

  Future<void> _initLocalChannel() async {
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              fcmChannelId,
              fcmChannelName,
              description: fcmChannelDesc,
              importance: Importance.high,
              playSound: true,
            ),
          );
    } catch (_) {}
  }

  Future<void> _onForegroundMessage(RemoteMessage msg) async {
    final title = msg.notification?.title ??
        msg.data['title']?.toString() ??
        'Ikmu Plus';
    final body = msg.notification?.body ??
        msg.data['body']?.toString() ??
        '您有一則新通知';

    try {
      await _local.show(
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
      );
    } catch (_) {}
  }

  void _onMessageOpened(RemoteMessage msg) {
    if (kDebugMode) {
      debugPrint('[FCM] 點擊推播通知開啟 App: ${msg.messageId}');
    }
  }

  Future<void> _checkInitialMessage() async {
    try {
      final msg = await FirebaseMessaging.instance.getInitialMessage();
      if (msg != null) {
        _onMessageOpened(msg);
      }
    } catch (_) {}
  }
}
