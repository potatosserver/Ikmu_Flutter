// FCM 推播服務：管理 Token 取得／自動刷新同步至 Firestore，以及前景／背景訊息通知顯示

import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../routing/entry_navigation.dart';
import '../../utils/logger.dart';
import '../notification_service.dart';
import 'firebase_core_service.dart';
import 'firestore_device_stats_service.dart';

/// 背景 FCM 訊息入口（頂層函式，供 Android/iOS 背景喚醒使用）
@pragma('vm:entry-point')
Future<void> ikmuFirebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FirebaseCoreService.instance.ensureInitialized();
  logger.d('[FCM] 收到背景推播: ${message.messageId}');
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
        messaging.onRegistered.listen(_onTokenRefresh);
      }

      // ignore: deprecated_member_use
      _cachedToken = await messaging.getToken();
      if (_cachedToken != null && _cachedToken!.isNotEmpty) {
        logger.d('[FcmToken] Token 已取得 (${AppLogger.maskValue(_cachedToken)})');
      }
      return _cachedToken;
    } catch (e) {
      logger.w('[FcmToken] 取得 Token 失敗', error: e);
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
      logger.d('[FcmToken] 推播權限狀態: ${settings.authorizationStatus}');
    } catch (_) {}
  }

  Future<void> _onTokenRefresh(String newToken) async {
    _cachedToken = newToken;
    try {
      await FirestoreDeviceStatsService.instance.updateFcmToken(newToken);
      logger.d('[FcmToken] Firestore fcm_token 已自動刷新');
    } catch (e) {
      logger.w('[FcmToken] Firestore fcm_token 更新失敗', error: e);
    }
  }
}

class FcmMessageHandler {
  FcmMessageHandler._();
  static final FcmMessageHandler instance = FcmMessageHandler._();

  static const String fcmChannelId = NotificationService.fcmChannelId;
  static const String fcmChannelName = NotificationService.fcmChannelName;
  static const String fcmChannelDesc = NotificationService.fcmChannelDesc;

  bool _registered = false;

  Future<void> registerListeners() async {
    if (_registered || kIsWeb) return;
    final ready = await FirebaseCoreService.instance.ensureInitialized();
    if (!ready) return;

    _registered = true;
    await NotificationService.instance.initialize();

    FirebaseMessaging.onBackgroundMessage(
      ikmuFirebaseMessagingBackgroundHandler,
    );
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
    await _checkInitialMessage();

    logger.d('[FcmHandler] FCM 推播監聽已註冊');
  }

  Future<void> _onForegroundMessage(RemoteMessage msg) async {
    final title = msg.notification?.title ??
        msg.data['title']?.toString() ??
        'Ikmu Plus';
    final body = msg.notification?.body ??
        msg.data['body']?.toString() ??
        '您有一則新通知';

    final entry = extractFcmEntryData(msg.data);
    final String? payload = entry.irsTarget != null
        ? jsonEncode(entry.irsTarget!.toJson())
        : entry.route;

    await NotificationService.instance.showFcmNotification(
      title: title,
      body: body,
      payload: payload,
    );
  }

  void _onMessageOpened(RemoteMessage msg) {
    logger.d('[FCM] 點擊推播通知開啟 App: ${msg.messageId}');
    NotificationService.instance.markExternalLaunch();
    final entry = extractFcmEntryData(msg.data);
    if (entry.irsTarget != null) {
      NotificationService.instance.handleExternalIrsTarget(entry.irsTarget);
    } else if (entry.route != null) {
      NotificationService.instance.handleExternalRoute(entry.route);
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
