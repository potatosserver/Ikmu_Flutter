import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/features/mail/services/mail_charset_decoder.dart';

void main() {
  group('MailCharsetDecoder (Big5 / Quoted-Printable 純 Dart 解碼)', () {
    test('normalizeJavaCharset 將常見繁中/簡中/日韓別名正規化為 Java Charset', () {
      expect(MailCharsetDecoder.normalizeJavaCharset('big5'), 'MS950');
      expect(MailCharsetDecoder.normalizeJavaCharset('BIG-5'), 'MS950');
      expect(MailCharsetDecoder.normalizeJavaCharset('Big5-HKSCS'), 'MS950');
      expect(MailCharsetDecoder.normalizeJavaCharset('cp950'), 'MS950');
      expect(MailCharsetDecoder.normalizeJavaCharset('x-windows-950'), 'MS950');
      expect(MailCharsetDecoder.normalizeJavaCharset('gb2312'), 'GB18030');
      expect(MailCharsetDecoder.normalizeJavaCharset('GBK'), 'GB18030');
      expect(MailCharsetDecoder.normalizeJavaCharset('sjis'), 'Shift_JIS');
      expect(MailCharsetDecoder.normalizeJavaCharset('euc-kr'), 'EUC-KR');
      expect(MailCharsetDecoder.normalizeJavaCharset('iso-8859-1'), 'iso-8859-1');
    });

    test('extractHtmlMetaCharset 與 isNonUtf8Charset 正確辨識 HTML 編碼宣告', () {
      const big5Html =
          '<html><head><meta http-equiv="Content-Type" content="text/html; charset=Big5"></head></html>';
      const utf8Html = '<meta charset="utf-8">';

      final extractedBig5 = MailCharsetDecoder.extractHtmlMetaCharset(big5Html);
      final extractedUtf8 = MailCharsetDecoder.extractHtmlMetaCharset(utf8Html);

      expect(extractedBig5, 'big5');
      expect(MailCharsetDecoder.isNonUtf8Charset(extractedBig5!), isTrue);
      expect(extractedUtf8, 'utf-8');
      expect(MailCharsetDecoder.isNonUtf8Charset(extractedUtf8!), isFalse);
      expect(MailCharsetDecoder.isNonUtf8Charset('us-ascii'), isFalse);
      expect(MailCharsetDecoder.isNonUtf8Charset(''), isFalse);
    });

    test('looksLikeQuotedPrintable 需至少 3 組 =XX 才判定為 QP', () {
      final qpBytes = Uint8List.fromList(utf8.encode('=A4=A4=A4=E5'));
      final plainBytes = Uint8List.fromList(utf8.encode('a=1 b=2 c=3'));
      final twoPairs = Uint8List.fromList(utf8.encode('foo=20bar=3D'));

      expect(MailCharsetDecoder.looksLikeQuotedPrintable(qpBytes), isTrue);
      expect(MailCharsetDecoder.looksLikeQuotedPrintable(plainBytes), isFalse);
      expect(MailCharsetDecoder.looksLikeQuotedPrintable(twoPairs), isFalse);
    });

    test('decodeQuotedPrintableToBytes 正確還原 Big5 位元組、大小寫十六進位與軟換行', () {
      // Big5「中文」= 0xA4 0xA4 0xA4 0xE5，夾帶 =\r\n 與 =\n 軟換行、小寫 hex 與一般 ASCII
      const encoded = 'KMU=20=A4=a4=\r\n=A4=e5=\n!';
      final decoded = MailCharsetDecoder.decodeQuotedPrintableToBytes(
        Uint8List.fromList(utf8.encode(encoded)),
      );

      expect(
        decoded,
        Uint8List.fromList(<int>[
          0x4B, 0x4D, 0x55, // KMU
          0x20, // space
          0xA4, 0xA4, // Big5 中
          0xA4, 0xE5, // Big5 文
          0x21, // !
        ]),
      );
    });

    test('decodeQuotedPrintableToBytes 保留非法 =ZZ 序列與結尾單獨 =', () {
      const raw = 'price=ZZ&tail=';
      final decoded = MailCharsetDecoder.decodeQuotedPrintableToBytes(
        Uint8List.fromList(utf8.encode(raw)),
      );
      expect(utf8.decode(decoded), raw);
    });

    test('countReplacementChars 精確計算 U+FFFD 亂碼字元數', () {
      expect(MailCharsetDecoder.countReplacementChars('正常中文'), 0);
      expect(MailCharsetDecoder.countReplacementChars('a\uFFFDb\uFFFD\uFFFD'), 3);
    });
  });
}
