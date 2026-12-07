// KMU API 加密工具類
// 移植自 Python ikmu.py 的加密邏輯
// 3DES/ECB/PKCS7 + SHA-1 (uevw) + SHA-256 (uevw2)

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/export.dart';

import '../constants/api_constants.dart';

/// 加密工具類
class CryptoUtils {
  CryptoUtils._();

  // ===========================================
  // 常數
  // ===========================================

  /// uevw2 字元集 (A-Z 0-9 .-_ a-z)
  static const String _uevw2Charset = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-_abcdefghijklmnopqrstuvwxyz';

  // ===========================================
  // 簽名
  // ===========================================

  /// 產生 uevw (SHA-1)
  /// 格式: userId (Python 版: sha1_hex(user_id))
  static String generateUevw(String userId) {
    final bytes = utf8.encode(userId);
    final digest = sha1.convert(bytes);
    return digest.toString();
  }

  /// 產生 uevw2 供登入與認證 Header 使用 (動態隨機 key 加密 userId)
  /// 對應 Python compute_uevw2: 3DES/ECB/PKCS5Padding 加密 userId，回傳 hex_encrypted@random_key
  static String generateUevw2ForLogin(String userId) {
    // 產生 24-char 隨機 key
    final random = Random.secure();
    final randomKey = String.fromCharCodes(
      List.generate(24, (_) => _uevw2Charset.codeUnitAt(random.nextInt(_uevw2Charset.length))),
    );

    // 用隨機 key 3DES/ECB/PKCS7 加密 userId
    final keyBytes = utf8.encode(randomKey);
    final dataBytes = utf8.encode(userId);

    final cipher = PaddedBlockCipher('DESede/PKCS7');
    cipher.init(
      true,
      PaddedBlockCipherParameters(KeyParameter(keyBytes), null),
    );
    final encrypted = cipher.process(Uint8List.fromList(dataBytes));
    final hexEncrypted = encrypted.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    return '$hexEncrypted@$randomKey';
  }

  // ===========================================
  // 3DES/ECB/PKCS7 加密
  // ===========================================

  /// 3DES 加密 (ECB + PKCS7) - 回傳小寫十六進位字串
  /// 對應 Python encrypt_3des_ecb
  static String encrypt3DesHex(String plainText) {
    try {
      final key = Uint8List.fromList(utf8.encode(kDesKey));
      final data = Uint8List.fromList(utf8.encode(plainText));

      final cipher = PaddedBlockCipher('DESede/PKCS7');
      cipher.init(
        true,
        PaddedBlockCipherParameters(KeyParameter(key), null),
      );

      final output = cipher.process(data);
      return output.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    } catch (e) {
      throw Exception('3DES Hex 加密失敗: $e');
    }
  }
}