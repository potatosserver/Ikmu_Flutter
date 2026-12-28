import 'dart:typed_data';

/// 郵件字集正規化與 RFC 2045 Quoted-Printable 純 Dart 解碼輔助工具
/// 供 KmuMailService 與單元測試共用（不依賴平台 MethodChannel）
class MailCharsetDecoder {
  const MailCharsetDecoder._();

  /// 將 MIME charset 名稱正規化為 Android/Java Charset 名稱
  static String normalizeJavaCharset(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'big5':
      case 'big-5':
      case 'big5-hkscs':
      case 'cp950':
      case 'ms950':
      case 'x-windows-950':
      case 'csbig5':
        return 'MS950';
      case 'gb2312':
      case 'gbk':
      case 'gb18030':
      case 'cp936':
        return 'GB18030';
      case 'shift_jis':
      case 'shift-jis':
      case 'sjis':
      case 'ms932':
        return 'Shift_JIS';
      case 'euc-kr':
      case 'ks_c_5601-1987':
        return 'EUC-KR';
      default:
        return raw.trim();
    }
  }

  /// 從 HTML `<meta ... charset=...>` 擷取宣告的字集名稱
  static String? extractHtmlMetaCharset(String html) {
    final metaMatch = RegExp(
      r'''charset\s*=\s*["']?([a-zA-Z0-9._-]+)''',
      caseSensitive: false,
    ).firstMatch(html);
    return metaMatch?.group(1)?.toLowerCase();
  }

  /// 判斷宣告字集是否屬於需走原生字集解碼的非 UTF-8／非 ASCII 字集
  static bool isNonUtf8Charset(String declaredCharset) {
    final lower = declaredCharset.trim().toLowerCase();
    return lower.isNotEmpty &&
        lower != 'utf-8' &&
        lower != 'utf8' &&
        lower != 'us-ascii' &&
        lower != 'ascii';
  }

  /// 統計字串中的 UTF-8 解碼替代字元（U+FFFD）數量
  static int countReplacementChars(String s) {
    int count = 0;
    for (int i = 0; i < s.length; i++) {
      if (s.codeUnitAt(i) == 0xFFFD) count++;
    }
    return count;
  }

  /// 啟發式判斷前 512 位元組是否像 Quoted-Printable 編碼（至少出現 3 次 `=XX`）
  static bool looksLikeQuotedPrintable(Uint8List bytes) {
    final sampleLen = bytes.length < 512 ? bytes.length : 512;
    int hexHits = 0;
    for (int i = 0; i < sampleLen - 2; i++) {
      if (bytes[i] == 0x3D && // '='
          hexDigit(bytes[i + 1]) >= 0 &&
          hexDigit(bytes[i + 2]) >= 0) {
        hexHits++;
        if (hexHits >= 3) return true;
      }
    }
    return false;
  }

  /// RFC 2045 Quoted-Printable 位元組還原（保留原始位元組供 Big5/MS950/GBK 解碼）
  static Uint8List decodeQuotedPrintableToBytes(Uint8List input) {
    final out = <int>[];
    int i = 0;
    final len = input.length;
    while (i < len) {
      final b = input[i];
      if (b == 0x3D) {
        // 軟換行 =\n 或 =\r\n
        if (i + 1 < len && input[i + 1] == 0x0A) {
          i += 2;
          continue;
        }
        if (i + 2 < len && input[i + 1] == 0x0D && input[i + 2] == 0x0A) {
          i += 3;
          continue;
        }
        // =XX 十六進位位元組
        if (i + 2 < len) {
          final hi = hexDigit(input[i + 1]);
          final lo = hexDigit(input[i + 2]);
          if (hi >= 0 && lo >= 0) {
            out.add((hi << 4) | lo);
            i += 3;
            continue;
          }
        }
      }
      out.add(b);
      i++;
    }
    return Uint8List.fromList(out);
  }

  static int hexDigit(int codeUnit) {
    if (codeUnit >= 0x30 && codeUnit <= 0x39) return codeUnit - 0x30; // 0-9
    if (codeUnit >= 0x41 && codeUnit <= 0x46) return codeUnit - 0x41 + 10; // A-F
    if (codeUnit >= 0x61 && codeUnit <= 0x66) return codeUnit - 0x61 + 10; // a-f
    return -1;
  }
}
