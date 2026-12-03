// 裝置唯一識別碼與型號輔助服務（Android / iOS 原生，SHA-256 雜湊保護隱私）

import 'dart:convert';
import 'dart:io' show Platform;

import 'package:android_id/android_id.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceIdHelper {
  DeviceIdHelper._();

  static const _androidIdPlugin = AndroidId();

  /// 取得經 SHA-256 雜湊的裝置識別碼與型號（不含任何個人或學號資料）
  static Future<Map<String, String>> getDeviceInfo() async {
    String secureId = 'fallback_${DateTime.now().millisecondsSinceEpoch}';
    String model = 'Unknown Device';
    String osLabel = 'Mobile';

    try {
      final deviceInfo = DeviceInfoPlugin();
      if (!kIsWeb && Platform.isAndroid) {
        osLabel = 'Android';
        final androidInfo = await deviceInfo.androidInfo;
        model = '${androidInfo.brand} ${androidInfo.model}'.trim();
        final rawAndroidId = await _androidIdPlugin.getId();
        if (rawAndroidId != null && rawAndroidId.isNotEmpty) {
          secureId = _toSha256(rawAndroidId);
        }
      } else if (!kIsWeb && Platform.isIOS) {
        osLabel = 'iOS';
        final iosInfo = await deviceInfo.iosInfo;
        model = iosInfo.utsname.machine;
        final vendorId = iosInfo.identifierForVendor;
        if (vendorId != null && vendorId.isNotEmpty) {
          secureId = _toSha256(vendorId);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[DeviceIdHelper] 取得裝置資訊失敗: $e');
      }
    }

    return <String, String>{
      'id': secureId,
      'model': model,
      'os': osLabel,
    };
  }

  static Future<String> getSecureDeviceId() async {
    final info = await getDeviceInfo();
    return info['id']!;
  }

  static String _toSha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
