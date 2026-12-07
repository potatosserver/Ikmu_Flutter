// HTML 內容消毒工具（防範 WebView XSS、inline event handler 與危險標籤注入）

/// 針對不可信的外部 HTML（如電子郵件、校園公告）進行防禦性消毒。
/// 應搭配 WebView 的 Content-Security-Policy (CSP) 形成雙層防護。
class HtmlSanitizer {
  HtmlSanitizer._();

  static final RegExp _dangerousPairedTags = RegExp(
    r'<\s*(script|iframe|object|embed|applet|svg|math|form|textarea|select|button)\b[^>]*>[\s\S]*?<\s*/\s*\1\s*>',
    caseSensitive: false,
  );

  static final RegExp _dangerousSelfClosingTags = RegExp(
    r'<\s*(script|iframe|object|embed|applet|base|meta|link|form)\b[^>]*/?>',
    caseSensitive: false,
  );

  /// 移除所有 inline event handler 屬性（例如 onclick="..."、onerror=...、onload='...'）
  static final RegExp _inlineEventHandlers = RegExp(
    r'''\s+on[a-z]+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)''',
    caseSensitive: false,
  );

  /// 將 href/src/action/xlink:href 中的 javascript:、vbscript:、data:text/html 替換為無害連結
  static final RegExp _dangerousUriAttr = RegExp(
    r'''(\b(?:href|src|action|xlink:href)\s*=\s*)(["']?)\s*(?:javascript|vbscript|data\s*:\s*text/html)[^"'\s>]*\2''',
    caseSensitive: false,
  );

  static String sanitize(String rawHtml) {
    if (rawHtml.isEmpty) return '';
    var result = rawHtml;
    // 反覆移除成對危險標籤，防止巢狀繞過（如 <scr<script>ipt>）
    String previous;
    do {
      previous = result;
      result = result.replaceAll(_dangerousPairedTags, '');
      result = result.replaceAll(_dangerousSelfClosingTags, '');
    } while (result != previous);

    result = result.replaceAll(_inlineEventHandlers, '');
    result = result.replaceAllMapped(
      _dangerousUriAttr,
      (m) => '${m.group(1)}"#"',
    );
    return result;
  }
}
