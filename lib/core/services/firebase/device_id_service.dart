// 裝置唯一識別碼與型號輔助服務（Android / iOS 原生，SHA-256 雜湊保護隱私）

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:android_id/android_id.dart';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/logger.dart';

class DeviceIdHelper {
  DeviceIdHelper._();

  static const _androidIdPlugin = AndroidId();
  static const _fallbackIdPrefsKey = 'ikmu_secure_fallback_device_id';

  /// 取得經 SHA-256 雜湊的裝置識別碼與型號（不含任何個人或學號資料）
  static Future<Map<String, String>> getDeviceInfo() async {
    String? secureId;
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
      logger.w('[DeviceIdHelper] 取得裝置資訊失敗', error: e);
    }

    secureId ??= await _getOrCreateSecureFallbackId();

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

  /// 產生並持久化 256-bit 密碼學隨機 64 字元小寫 hex ID（符合 Firestore 規則且不可預測）
  static Future<String> _getOrCreateSecureFallbackId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString(_fallbackIdPrefsKey);
      if (existing != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(existing)) {
        return existing;
      }
      final generated = _generateRandomHex64();
      await prefs.setString(_fallbackIdPrefsKey, generated);
      return generated;
    } catch (_) {
      return _generateRandomHex64();
    }
  }

  static String _generateRandomHex64() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static String _toSha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
