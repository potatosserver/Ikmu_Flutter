// HTML 內容消毒工具（防範 WebView XSS、inline event handler 與危險標籤注入）

/// 針對不可信的外部 HTML（如電子郵件、校園公告）進行防禦性消毒。
/// 應搭配 WebView 的 Content-Security-Policy (CSP) 形成雙層防護。
class HtmlSanitizer {
  HtmlSanitizer._();

  static final RegExp _dangerousPairedTags = RegExp(
    r'<\s*(script|style|iframe|object|embed|applet|svg|math|form|textarea|select|button)\b[^>]*>[\s\S]*?(?:<\s*/\s*\1\s*>|$)',
    caseSensitive: false,
  );

  static final RegExp _dangerousSelfClosingTags = RegExp(
    r'<\s*(script|style|iframe|object|embed|applet|svg|math|base|meta|link|form)\b[^>]*/?>',
    caseSensitive: false,
  );

  /// 移除所有 inline event handler 屬性（包含 `/`、換行或空白分隔，如 `<img/onerror=...>`）
  static final RegExp _inlineEventHandlers = RegExp(
    r'''(?:[\s/]+)on[a-z]+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)''',
    caseSensitive: false,
  );

  static final RegExp _uriAttrPattern = RegExp(
    r'''(\b(?:href|src|action|xlink:href|formaction)\s*=\s*)(?:"([^"]*)"|'([^']*)'|([^\s>]+))''',
    caseSensitive: false,
  );

  static final RegExp _htmlNumericEntity = RegExp(r'&#(x?)([0-9a-fA-F]+);?');

  /// 解碼 HTML 數字實體並移除控制字元/空白，避免 `&#x6A;avascript:` 或 `java\tscript:` 繞過。
  static String _normalizeUriForCheck(String raw) {
    final decoded = raw
        .replaceAllMapped(_htmlNumericEntity, (m) {
          final isHex = m.group(1)?.isNotEmpty ?? false;
          final code = int.tryParse(m.group(2)!, radix: isHex ? 16 : 10);
          if (code == null || code <= 0 || code > 0x10FFFF) return '';
          return String.fromCharCode(code);
        })
        .replaceAll('&colon;', ':')
        .replaceAll('&tab;', '')
        .replaceAll('&newline;', '');
    return decoded.replaceAll(RegExp(r'[\s\x00-\x1F]+'), '').toLowerCase();
  }

  static bool _isSafeUri(String raw) {
    final normalized = _normalizeUriForCheck(raw);
    if (normalized.isEmpty || normalized.startsWith('#') || normalized.startsWith('/')) {
      return true;
    }
    if (normalized.startsWith('http://') ||
        normalized.startsWith('https://') ||
        normalized.startsWith('mailto:') ||
        normalized.startsWith('tel:')) {
      return true;
    }
    // 允許安全的點陣圖 data URI（明確封鎖 svg+xml 與 text/html）
    if (normalized.startsWith('data:image/')) {
      return !normalized.startsWith('data:image/svg+xml');
    }
    // 相對路徑（無 scheme）視為安全
    final colonIdx = normalized.indexOf(':');
    if (colonIdx == -1) return true;
    return false;
  }

  static String sanitize(String rawHtml) {
    if (rawHtml.isEmpty) return '';
    var result = rawHtml;
    // 反覆移除成對與未閉合/自閉合危險標籤，防止巢狀繞過（如 <scr<script>ipt>）
    String previous;
    do {
      previous = result;
      result = result.replaceAll(_dangerousPairedTags, '');
      result = result.replaceAll(_dangerousSelfClosingTags, '');
    } while (result != previous);

    result = result.replaceAll(_inlineEventHandlers, ' ');
    result = result.replaceAllMapped(_uriAttrPattern, (m) {
      final prefix = m.group(1)!;
      final value = m.group(2) ?? m.group(3) ?? m.group(4) ?? '';
      if (_isSafeUri(value)) return m.group(0)!;
      return '$prefix"#"';
    });
    return result;
  }
}
