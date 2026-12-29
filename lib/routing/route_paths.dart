// 路由路徑常數
// 集中管理所有路由路徑

/// 路由路徑常數類
class RoutePaths {
  RoutePaths._();

  // ===========================================
  // 基礎路徑
  // ===========================================

  /// 啟動頁
  static const String splash = '/';

  /// 歡迎頁
  static const String welcome = '/welcome';

  /// 登入頁
  static const String login = '/login';

  /// 主畫面
  static const String home = '/home';

  // ===========================================
  // 主要功能頁面
  // ===========================================

  /// 行事曆
  static const String calendar = '/calendar';

  /// 校園信箱（高醫 IMAP / SMTP 電子郵件）
  static const String mail = '/mail';

  /// 我的課表
  static const String schedule = '/schedule';

  /// 成績查詢
  static const String grades = '/grades';

  /// 教學評量
  static const String evaluation = '/evaluation';

  // ===========================================
  // 校園資訊
  // ===========================================

  /// 新聞列表
  static const String news = '/news';

  /// 新聞詳情
  static const String newsDetail = '/news/:newsId';

  static String newsDetailPath(String newsId) =>
      '/news/${Uri.encodeComponent(newsId)}';

  /// 常用網站（內建瀏覽器）
  static const String campusLinks = '/links';

  /// QR Code 掃描點名
  static const String qrScanner = '/qr-scanner';

  // ===========================================
  // IRS 答題系統
  // ===========================================

  /// IRS 答題頁面
  static const String irs = '/irs';

  /// IRS 歷史記錄頁面 (學生端)
  static const String irsHistory = '/irs/history';

  /// IRS 背景自動偵測設定頁
  static const String irsAutoDetect = '/irs/auto-detect';

  // ===========================================
  // 設定
  // ===========================================

  /// 設定頁
  static const String settings = '/settings';

  /// 主題選擇頁
  static const String settingsTheme = '/settings/theme';

  /// 語言選擇頁
  static const String settingsLanguage = '/settings/language';

  /// 上課提醒設定頁
  static const String settingsClassReminders = '/settings/class-reminders';

  /// 登入後初次設定引導頁
  static const String postLoginSetup = '/post-login-setup';

  /// 權限授權引導頁
  static const String permissions = '/permissions';
}