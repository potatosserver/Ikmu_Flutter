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
    });

    test('blocks javascript:, vbscript:, entity-encoded, and svg data URIs', () {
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
  });
}
