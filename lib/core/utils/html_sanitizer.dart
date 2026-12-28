// HTML 內容消毒工具（防範 WebView XSS、inline event handler 與危險標籤／屬性注入）

/// 針對不可信的外部 HTML（如電子郵件、校園公告）進行防禦性消毒。
/// 應搭配 WebView 的 Content-Security-Policy (CSP) 形成雙層防護。
class HtmlSanitizer {
  HtmlSanitizer._();

  static const int _maxSanitizeRounds = 10;

  static final RegExp _dangerousPairedTags = RegExp(
    r'<\s*(script|style|iframe|object|embed|applet|svg|math|form|textarea|select|button)\b[^>]*>[\s\S]*?(?:<\s*/\s*\1\s*>|$)',
    caseSensitive: false,
  );

  static final RegExp _dangerousSelfClosingTags = RegExp(
    r'<\s*(script|style|iframe|object|embed|applet|svg|math|base|meta|link|form)\b[^>]*/?>',
    caseSensitive: false,
  );

  static final RegExp _eventHandlerNamePattern = RegExp(r'^on[a-z0-9_-]+$');

  static const Set<String> _blockedAttributes = <String>{
    'srcdoc',
    'srcset',
  };

  static const Set<String> _uriAttributes = <String>{
    'href',
    'src',
    'action',
    'xlink:href',
    'formaction',
    'poster',
    'background',
  };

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
    if (normalized.isEmpty ||
        normalized.startsWith('#') ||
        normalized.startsWith('/')) {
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

  static bool _isAsciiLetter(int c) =>
      (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A);

  static bool _isTagNameChar(int c) =>
      _isAsciiLetter(c) ||
      (c >= 0x30 && c <= 0x39) ||
      c == 0x2D || // -
      c == 0x3A; // :

  static bool _isWhitespace(int c) =>
      c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x0C;

  /// 線性掃描所有開始標籤，逐屬性移除 inline event handler、`srcdoc`、`srcset` 並檢查 URI 屬性。
  /// 同時正確處理無空白緊鄰屬性（如 `<a title="x"onmouseover=alert(1)>`）與連寫事件屬性。
  static String _sanitizeAllOpeningTags(String html) {
    final out = StringBuffer();
    final len = html.length;
    var i = 0;

    while (i < len) {
      final lt = html.indexOf('<', i);
      if (lt == -1) {
        out.write(html.substring(i));
        break;
      }
      if (lt > i) {
        out.write(html.substring(i, lt));
      }

      // 非開始標籤（例如 `</p>`、`<!-- ... -->`、`<!DOCTYPE>` 或孤立 `<`）原樣保留
      if (lt + 1 >= len || !_isAsciiLetter(html.codeUnitAt(lt + 1))) {
        out.write('<');
        i = lt + 1;
        continue;
      }

      // 讀取標籤名稱
      var cursor = lt + 1;
      while (cursor < len && _isTagNameChar(html.codeUnitAt(cursor))) {
        cursor++;
      }
      final tagName = html.substring(lt + 1, cursor);

      // 尋找標籤結尾 `>`（尊重成對引號內的 `>`）
      var tagEnd = cursor;
      int? quoteChar;
      while (tagEnd < len) {
        final ch = html.codeUnitAt(tagEnd);
        if (quoteChar != null) {
          if (ch == quoteChar) {
            quoteChar = null;
          }
        } else {
          if (ch == 0x22 || ch == 0x27) {
            quoteChar = ch;
          } else if (ch == 0x3E) {
            break;
          }
        }
        tagEnd++;
      }

      final hasClosingGt = tagEnd < len && html.codeUnitAt(tagEnd) == 0x3E;
      final rawAttrs = html.substring(cursor, tagEnd);

      if (rawAttrs.isEmpty) {
        out.write('<$tagName');
        if (hasClosingGt) out.write('>');
      } else {
        out.write(_rebuildSanitizedTag(tagName, rawAttrs, hasClosingGt));
      }

      i = hasClosingGt ? tagEnd + 1 : tagEnd;
    }

    return out.toString();
  }

  static String _rebuildSanitizedTag(
    String tagName,
    String rawAttrs,
    bool hasClosingGt,
  ) {
    var trimmedRight = rawAttrs.trimRight();
    var selfClosing = false;
    if (trimmedRight.endsWith('/')) {
      selfClosing = true;
      trimmedRight = trimmedRight.substring(0, trimmedRight.length - 1);
    }

    final keptAttrs = <String>[];
    final len = trimmedRight.length;
    var i = 0;

    while (i < len) {
      // 跳過空白與斜線（涵蓋 `<img/onerror=...>` 繞過）
      while (i < len &&
          (_isWhitespace(trimmedRight.codeUnitAt(i)) ||
              trimmedRight.codeUnitAt(i) == 0x2F)) {
        i++;
      }
      if (i >= len) break;

      // 讀取屬性名稱
      final nameStart = i;
      while (i < len) {
        final ch = trimmedRight.codeUnitAt(i);
        if (_isWhitespace(ch) ||
            ch == 0x3D || // =
            ch == 0x2F || // /
            ch == 0x22 || // "
            ch == 0x27 || // '
            ch == 0x3E) {
          break;
        }
        i++;
      }

      if (i == nameStart) {
        // 跳過孤立引號等異常字元
        i++;
        continue;
      }

      final attrName = trimmedRight.substring(nameStart, i);

      // 跳過屬性名後的空白
      while (i < len && _isWhitespace(trimmedRight.codeUnitAt(i))) {
        i++;
      }

      var hasValue = false;
      String rawValueToken = '';
      String unquotedValue = '';

      if (i < len && trimmedRight.codeUnitAt(i) == 0x3D) {
        hasValue = true;
        i++; // skip '='
        while (i < len && _isWhitespace(trimmedRight.codeUnitAt(i))) {
          i++;
        }
        if (i < len) {
          final q = trimmedRight.codeUnitAt(i);
          if (q == 0x22 || q == 0x27) {
            final valStart = i + 1;
            final closeIdx =
                trimmedRight.indexOf(String.fromCharCode(q), valStart);
            if (closeIdx != -1) {
              unquotedValue = trimmedRight.substring(valStart, closeIdx);
              rawValueToken = trimmedRight.substring(i, closeIdx + 1);
              i = closeIdx + 1;
            } else {
              unquotedValue = trimmedRight.substring(valStart);
              rawValueToken = trimmedRight.substring(i);
              i = len;
            }
          } else {
            final valStart = i;
            while (i < len) {
              final ch = trimmedRight.codeUnitAt(i);
              if (_isWhitespace(ch) || ch == 0x22 || ch == 0x27 || ch == 0x3E) {
                break;
              }
              i++;
            }
            unquotedValue = trimmedRight.substring(valStart, i);
            rawValueToken = unquotedValue;
          }
        }
      }

      final lowerName = attrName.toLowerCase();

      // 封鎖所有 inline event handler（on*）以及 srcdoc / srcset 等危險屬性
      if (_eventHandlerNamePattern.hasMatch(lowerName) ||
          _blockedAttributes.contains(lowerName)) {
        continue;
      }

      if (hasValue) {
        if (_uriAttributes.contains(lowerName) && !_isSafeUri(unquotedValue)) {
          keptAttrs.add('$attrName="#"');
        } else {
          keptAttrs.add('$attrName=$rawValueToken');
        }
      } else {
        keptAttrs.add(attrName);
      }
    }

    final buf = StringBuffer('<$tagName');
    for (final attr in keptAttrs) {
      buf.write(' ');
      buf.write(attr);
    }
    if (selfClosing) {
      buf.write('/');
    }
    if (hasClosingGt) {
      buf.write('>');
    }
    return buf.toString();
  }

  static String sanitize(String rawHtml) {
    if (rawHtml.isEmpty) return '';
    var result = rawHtml;
    String previous;
    var rounds = 0;

    // 多輪清理危險標籤與危險屬性直到輸出完全穩定，防止巢狀或拼接繞過
    do {
      previous = result;
      result = result.replaceAll(_dangerousPairedTags, '');
      result = result.replaceAll(_dangerousSelfClosingTags, '');
      result = _sanitizeAllOpeningTags(result);
      rounds++;
    } while (result != previous && rounds < _maxSanitizeRounds);

    return result;
  }
}
