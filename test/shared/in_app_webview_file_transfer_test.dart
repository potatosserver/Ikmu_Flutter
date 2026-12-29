import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/shared/pages/in_app_webview_page.dart';

void main() {
  group('InAppWebViewPage.buildFileSelectorTypeGroups', () {
    test('empty or wildcard acceptTypes allow all files', () {
      expect(InAppWebViewPage.buildFileSelectorTypeGroups(const []), isEmpty);
      expect(
        InAppWebViewPage.buildFileSelectorTypeGroups(const ['*/*']),
        isEmpty,
      );
      expect(
        InAppWebViewPage.buildFileSelectorTypeGroups(const ['*']),
        isEmpty,
      );
      expect(
        InAppWebViewPage.buildFileSelectorTypeGroups(const ['image/*', '*/*']),
        isEmpty,
      );
    });

    test('parses MIME types', () {
      final groups =
          InAppWebViewPage.buildFileSelectorTypeGroups(const ['image/*']);
      expect(groups, hasLength(1));
      expect(groups.first.mimeTypes, ['image/*']);
      expect(groups.first.extensions, isNull);
    });

    test('parses extensions with leading dots', () {
      final groups = InAppWebViewPage.buildFileSelectorTypeGroups(
        const ['.pdf', '.DOCX'],
      );
      expect(groups, hasLength(1));
      expect(groups.first.extensions, ['pdf', 'docx']);
      expect(groups.first.mimeTypes, isNull);
    });

    test('splits comma-separated mixed MIME types and extensions', () {
      final groups = InAppWebViewPage.buildFileSelectorTypeGroups(
        const ['image/png, .jpg', 'application/pdf'],
      );
      expect(groups, hasLength(1));
      expect(groups.first.mimeTypes, ['image/png', 'application/pdf']);
      expect(groups.first.extensions, ['jpg']);
    });
  });

  group('InAppWebViewPage.toAndroidWebViewFileUri', () {
    test('converts plain ASCII file path to file:// URI', () {
      expect(
        InAppWebViewPage.toAndroidWebViewFileUri('/data/cache/report.pdf'),
        'file:///data/cache/report.pdf',
      );
    });

    test('percent-encodes spaces and Traditional Chinese characters', () {
      final uri = InAppWebViewPage.toAndroidWebViewFileUri(
        '/data/cache/作業 報告.pdf',
      );
      expect(uri, startsWith('file:///data/cache/'));
      expect(uri, isNot(contains(' ')));
      expect(Uri.parse(uri).toFilePath(), '/data/cache/作業 報告.pdf');
    });

    test('preserves existing file:// and content:// URIs', () {
      expect(
        InAppWebViewPage.toAndroidWebViewFileUri('file:///tmp/a.png'),
        'file:///tmp/a.png',
      );
      expect(
        InAppWebViewPage.toAndroidWebViewFileUri(
          'content://media/external/images/1',
        ),
        'content://media/external/images/1',
      );
    });

    test('returns empty string for blank input', () {
      expect(InAppWebViewPage.toAndroidWebViewFileUri('   '), '');
    });
  });
}
