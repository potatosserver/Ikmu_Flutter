// Cloud Firestore 裝置活躍狀態回報服務（透過輕量 Firestore REST API + Dio，省去 gRPC/Protobuf 體積）
// - 僅回報匿名雜湊裝置 ID、裝置型號、平台通道、App 版本與 FCM Token（絕不含學號或個資）

import 'package:dio/dio.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../config/app_environment.dart';
import 'device_id_service.dart';
import 'fcm_service.dart';
import 'firebase_core_service.dart';

class FirestoreDeviceStatsService {
  FirestoreDeviceStatsService._();
  static final FirestoreDeviceStatsService instance =
      FirestoreDeviceStatsService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  bool _hasReportedThisLaunch = false;

  Future<Map<String, String>> _buildHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      if (token != null && token.isNotEmpty) {
        headers['X-Firebase-AppCheck'] = token;
      }
    } catch (_) {}
    return headers;
  }

  /// 透過 Firestore REST `:commit` API 合併寫入欄位並由伺服器設定 `last_active = REQUEST_TIME`
  Future<void> _mergeDeviceFields({
    required String deviceId,
    required Map<String, String> stringFields,
  }) async {
    final projectId = Firebase.app().options.projectId;
    if (projectId.isEmpty) return;

    final docName =
        'projects/$projectId/databases/(default)/documents/device_stats/$deviceId';
    final url =
        'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents:commit';

    final fieldsJson = <String, Map<String, String>>{
      for (final entry in stringFields.entries)
        entry.key: <String, String>{'stringValue': entry.value},
    };

    final body = <String, dynamic>{
      'writes': <Map<String, dynamic>>[
        <String, dynamic>{
          'update': <String, dynamic>{
            'name': docName,
            'fields': fieldsJson,
          },
          'updateMask': <String, dynamic>{
            'fieldPaths': stringFields.keys.toList(),
          },
          'updateTransforms': <Map<String, String>>[
            <String, String>{
              'fieldPath': 'last_active',
              'setToServerValue': 'REQUEST_TIME',
            },
          ],
        },
      ],
    };

    final headers = await _buildHeaders();
    await _dio.post<void>(
      url,
      data: body,
      options: Options(headers: headers),
    );
  }

  /// 回報裝置活躍狀態與 FCM Token 至 Cloud Firestore (`device_stats/{deviceId}`)
  Future<void> reportAppActive({bool force = false}) async {
    if (_hasReportedThisLaunch && !force) return;
    if (kIsWeb) return;

    final ready = await FirebaseCoreService.instance.ensureInitialized();
    if (!ready) return;

    try {
      final deviceData = await DeviceIdHelper.getDeviceInfo();
      final deviceId = deviceData['id']!;
      final deviceModel = deviceData['model']!;
      final osLabel = deviceData['os'] ?? 'Android';
      final fcmToken = await FcmTokenService.instance.getToken();

      String appVersion = 'unknown';
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = '${info.version}+${info.buildNumber}';
      } catch (_) {}

      final channelLabel = AppEnvironment.displayChannel;

      await _mergeDeviceFields(
        deviceId: deviceId,
        stringFields: <String, String>{
          'platform': '$osLabel ($channelLabel)',
          'device_model': deviceModel,
          'fcm_token': fcmToken ?? '',
          'app_version': appVersion,
        },
      );

      _hasReportedThisLaunch = true;
      if (kDebugMode) {
        debugPrint('[FirestoreDeviceStats] 裝置活躍狀態已同步至雲端');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FirestoreDeviceStats] 同步裝置狀態失敗: $e');
      }
    }
  }

  /// 僅更新裝置的 FCM Token 與最後活躍時間（供 Token 自動刷新回呼呼叫）
  Future<void> updateFcmToken(String newToken) async {
    if (kIsWeb) return;
    final ready = await FirebaseCoreService.instance.ensureInitialized();
    if (!ready) return;

    final deviceData = await DeviceIdHelper.getDeviceInfo();
    final deviceId = deviceData['id']!;
    await _mergeDeviceFields(
      deviceId: deviceId,
      stringFields: <String, String>{
        'fcm_token': newToken,
      },
    );
  }

  /// 刪除雲端上的本機裝置紀錄
  Future<void> deleteDeviceStats() async {
    if (!FirebaseCoreService.instance.isInitialized) return;
    try {
      final deviceData = await DeviceIdHelper.getDeviceInfo();
      final deviceId = deviceData['id']!;
      final projectId = Firebase.app().options.projectId;
      if (projectId.isEmpty) return;

      final url =
          'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/device_stats/$deviceId';
      final headers = await _buildHeaders();
      await _dio.delete<void>(url, options: Options(headers: headers));
      _hasReportedThisLaunch = false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FirestoreDeviceStats] 刪除裝置紀錄失敗: $e');
      }
    }
  }
}
