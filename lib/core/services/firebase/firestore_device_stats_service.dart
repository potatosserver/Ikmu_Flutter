// Cloud Firestore 裝置活躍狀態回報服務（對齊 YouBike 專案 device_stats/{deviceId} 結構）
// - 僅回報匿名雜湊裝置 ID、裝置型號、平台通道、App 版本與 FCM Token（絕不含學號或個資）

import 'package:cloud_firestore/cloud_firestore.dart';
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

  bool _hasReportedThisLaunch = false;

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

      await FirebaseFirestore.instance
          .collection('device_stats')
          .doc(deviceId)
          .set(
        <String, dynamic>{
          'last_active': FieldValue.serverTimestamp(),
          'platform': '$osLabel ($channelLabel)',
          'device_model': deviceModel,
          'fcm_token': fcmToken ?? '',
          'app_version': appVersion,
        },
        SetOptions(merge: true),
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

  /// 刪除雲端上的本機裝置紀錄
  Future<void> deleteDeviceStats() async {
    if (!FirebaseCoreService.instance.isInitialized) return;
    try {
      final deviceData = await DeviceIdHelper.getDeviceInfo();
      final deviceId = deviceData['id']!;
      await FirebaseFirestore.instance
          .collection('device_stats')
          .doc(deviceId)
          .delete();
      _hasReportedThisLaunch = false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FirestoreDeviceStats] 刪除裝置紀錄失敗: $e');
      }
    }
  }
}
