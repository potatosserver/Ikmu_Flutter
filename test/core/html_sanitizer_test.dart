import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/utils/html_sanitizer.dart';

void main() {
  group('HtmlSanitizer', () {
    test('strips script, style, svg, and nested script tags', () {
      const raw =
          '<p>Hello</p><script>alert(1)</script><style>body{display:none}</style>'
          '<svg onload="alert(2)"><circle/></svg>'
          '<scr<script>ipt>alert(3)</script>';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, contains('<p>Hello</p>'));
      expect(sanitized, isNot(contains('<script')));
      expect(sanitized, isNot(contains('<style')));
      expect(sanitized, isNot(contains('<svg')));
      expect(sanitized, isNot(contains('alert(')));
    });

    test('strips inline event handlers including slash-separated ones', () {
      const raw = '<img src="https://example.com/a.png" onerror="alert(1)">'
          '<img/onerror=alert(2) src="https://example.com/b.png">';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, isNot(contains('onerror')));
      expect(sanitized, isNot(contains('alert(')));
      expect(sanitized, contains('https://example.com/a.png'));
      expect(sanitized, contains('https://example.com/b.png'));
    });

    test('strips tight quote-adjacent and consecutive event handlers', () {
      const raw =
          '<a title="x"onmouseover=alert(1) href="https://kmu.edu.tw">link</a>'
          '<div onclick="a()"onmouseover=\'b()\'onfocus=c()>box</div>'
          '<img on<script></script>error="alert(3)" src="https://kmu.edu.tw/i.png">';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, isNot(contains('onmouseover')));
      expect(sanitized, isNot(contains('onclick')));
      expect(sanitized, isNot(contains('onfocus')));
      expect(sanitized, isNot(contains('onerror')));
      expect(sanitized, isNot(contains('alert(')));
      expect(sanitized, contains('title="x"'));
      expect(sanitized, contains('href="https://kmu.edu.tw"'));
      expect(sanitized, contains('https://kmu.edu.tw/i.png'));
    });

    test('strips srcdoc and srcset dangerous attributes', () {
      const raw = '<iframe srcdoc="<script>alert(1)</script>"></iframe>'
          '<div srcdoc="<img src=x onerror=alert(2)>">text</div>'
          '<img src="https://kmu.edu.tw/a.png" srcset="javascript:alert(3) 1x, https://kmu.edu.tw/b.png 2x">';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, isNot(contains('srcdoc')));
      expect(sanitized, isNot(contains('srcset')));
      expect(sanitized, isNot(contains('<iframe')));
      expect(sanitized, isNot(contains('alert(')));
      expect(sanitized, contains('<div>text</div>'));
      expect(sanitized, contains('src="https://kmu.edu.tw/a.png"'));
    });

    test('blocks javascript:, vbscript:, entity-encoded, and svg data URIs',
        () {
      const raw = '<a href="javascript:alert(1)">a</a>'
          '<a href="&#x6A;avascript:alert(2)">b</a>'
          '<a href="java\tscript:alert(3)">c</a>'
          '<img src="data:image/svg+xml;base64,PHN2Zz4=">'
          '<a href="https://kmu.edu.tw">safe</a>';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, isNot(contains('javascript:')));
      expect(sanitized, isNot(contains('&#x6A;avascript:')));
      expect(sanitized, isNot(contains('data:image/svg+xml')));
      expect(sanitized, contains('https://kmu.edu.tw'));
    });

    test('preserves normal campus email HTML structure and plain text', () {
      const raw =
          '<table width="100%" cellpadding="8" style="border-collapse: collapse;">'
          '<tr><td colspan="2" align="left">'
          '<p>親愛的同學您好，請參考 onclick=說明 或 srcdoc 文字範例。</p>'
          '<a href="https://www.kmu.edu.tw/index.php?a=1&amp;b=2" target="_blank" title="KMU Portal">高醫首頁</a>'
          '<br/>'
          '<img src="https://www.kmu.edu.tw/logo.png" alt="KMU" width="120"/>'
          '</td></tr></table>';
      final sanitized = HtmlSanitizer.sanitize(raw);
      expect(sanitized, contains('width="100%"'));
      expect(sanitized, contains('colspan="2"'));
      expect(sanitized, contains('style="border-collapse: collapse;"'));
      expect(sanitized, contains('onclick=說明'));
      expect(sanitized, contains('srcdoc 文字範例'));
      expect(
        sanitized,
        contains('href="https://www.kmu.edu.tw/index.php?a=1&amp;b=2"'),
      );
      expect(sanitized, contains('src="https://www.kmu.edu.tw/logo.png"'));
    });
  });
}
