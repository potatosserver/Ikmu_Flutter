// Firebase Core 初始化服務（冪等，Android / iOS 自動讀取 google-services.json / GoogleService-Info.plist）

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseCoreService {
  FirebaseCoreService._();
  static final FirebaseCoreService instance = FirebaseCoreService._();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// 冪等初始化 Firebase；若尚未放置 google-services.json 會安全回傳 false 不影響主程式運作
  Future<bool> ensureInitialized() async {
    if (_initialized) return true;
    if (kIsWeb) return false;

    try {
      if (Firebase.apps.any((app) => app.name == '[DEFAULT]')) {
        _initialized = true;
        return true;
      }

      await Firebase.initializeApp();
      _initialized = true;
      if (kDebugMode) {
        debugPrint('[FirebaseCore] Firebase 初始化成功');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FirebaseCore] Firebase 尚未設定或初始化失敗（已略過）: $e');
      }
      return false;
    }
  }
}
