// 應用程式編譯期環境設定（參考 YouBike-Flutter 的 UPDATE_CHANNEL 設計）
//
// 由 `--dart-define=UPDATE_CHANNEL=<value>` 注入：
// - `github`      : Android GitHub Releases 發布版（預設）。
// - `google_play` : Android Google Play 發布版（走 Play In-App Update，不跳轉 GitHub 下載）。
// - `web`         : Web 瀏覽器版（不檢查更新）。
// - `test`        : 測試版。

import 'package:flutter/foundation.dart' show kIsWeb;

class AppEnvironment {
  static const String _rawChannel = String.fromEnvironment(
    'UPDATE_CHANNEL',
    defaultValue: 'github',
  );

  static const bool _webDemoMode = bool.fromEnvironment(
    'WEB_DEMO_MODE',
    defaultValue: false,
  );

  static String get channel => _rawChannel.toLowerCase();

  /// 是否為 Web 發行版（`--dart-define=UPDATE_CHANNEL=web`）
  static bool get isWeb => channel == 'web';

  /// 是否為 Web 離線模擬器模式（自動帶入測試帳密、拔掉真實 API 連線與登入）
  static bool get isWebSimulator => isWeb || _webDemoMode || kIsWeb;

  /// 是否為 Google Play 發行版（`--dart-define=UPDATE_CHANNEL=google_play`）
  static bool get isGooglePlay => channel == 'google_play';

  /// 是否為 GitHub Releases 發行版（預設）
  static bool get isGithub => channel == 'github';

  /// 是否為測試版本（`--dart-define=UPDATE_CHANNEL=test`）
  static bool get isTest => channel == 'test';

  /// 給「關於」頁面顯示的可讀 channel 名稱
  static String get displayChannel {
    switch (channel) {
      case 'github':
        return 'GitHub';
      case 'google_play':
        return 'Google Play';
      case 'web':
        return 'Web';
      case 'test':
        return 'Test';
      default:
        return _rawChannel;
    }
  }
}
