// 輕量除錯日誌工具：僅在 Debug 模式輸出，並自動遮罩學號、Token、密碼等敏感資訊

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

/// 應用程式統一日誌工具。
///
/// - 僅於 [kDebugMode] 下輸出至主控台，Release / Profile 模式完全靜音。
/// - 自動遮罩常見敏感欄位（密碼、Token、Cookie、學號、信箱帳號、JWT）。
class AppLogger {
  const AppLogger();

  static final RegExp _jwtPattern = RegExp(
    r'\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\b',
  );

  static final RegExp _bearerPattern = RegExp(
    r'\b(Bearer)\s+[A-Za-z0-9._~+/=-]+',
    caseSensitive: false,
  );

  static final RegExp _sensitiveKeyValuePattern = RegExp(
    r'''(["']?\b(?:password|passwd|pwd|fcm_?token|access_?token|refresh_?token|auth_?token|token|secret|cookie|set-cookie|authorization|user_?id|ansUserId|esno|student_?id)\b["']?\s*[:=]\s*)(?:"[^"]*"|'[^']*'|[^\s,}\]]+)''',
    caseSensitive: false,
  );

  static final RegExp _kmuEmailPattern = RegExp(
    r'\b([A-Za-z0-9._%+-]+)@([A-Za-z0-9.-]*kmu\.edu\.tw)\b',
    caseSensitive: false,
  );

  /// 遮罩單一敏感字串（例如學號或 Token），保留極少前後綴供除錯辨識。
  static String maskValue(String? raw) {
    if (raw == null || raw.isEmpty) return '***';
    final trimmed = raw.trim();
    if (trimmed.length <= 4) return '***';
    return '${trimmed.substring(0, 2)}***${trimmed.substring(trimmed.length - 2)}';
  }

  /// 對任意日誌訊息進行敏感資訊遮罩。
  static String sanitize(String message) {
    if (message.isEmpty) return message;
    var sanitized = message.replaceAll(_jwtPattern, '<JWT:***>');
    sanitized = sanitized.replaceAllMapped(
      _bearerPattern,
      (m) => '${m.group(1)} ***',
    );
    sanitized = sanitized.replaceAllMapped(
      _sensitiveKeyValuePattern,
      (m) => '${m.group(1)}***',
    );
    sanitized = sanitized.replaceAllMapped(
      _kmuEmailPattern,
      (m) => '***@${m.group(2)}',
    );
    return sanitized;
  }

  void d(String message) {
    if (!kDebugMode) return;
    debugPrint('[DEBUG] ${sanitize(message)}');
  }

  void i(String message) {
    if (!kDebugMode) return;
    debugPrint('[INFO] ${sanitize(message)}');
  }

  void w(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    final suffix = error != null ? ' | $error' : '';
    debugPrint('[WARN] ${sanitize('$message$suffix')}');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  void e(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    final suffix = error != null ? ' | $error' : '';
    debugPrint('[ERROR] ${sanitize('$message$suffix')}');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}

/// 全域日誌實例
const AppLogger logger = AppLogger();
