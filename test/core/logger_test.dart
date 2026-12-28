import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/utils/logger.dart';

void main() {
  group('AppLogger', () {
    test('maskValue redacts short and normal identifiers', () {
      expect(AppLogger.maskValue(null), '***');
      expect(AppLogger.maskValue(''), '***');
      expect(AppLogger.maskValue('1234'), '***');
      expect(AppLogger.maskValue('110012345'), '11***45');
    });

    test('sanitize masks tokens, passwords, userIds, JWTs, and KMU emails', () {
      const sample =
          'userId=110012345, password="secret123", token=abcDEF123456, '
          'Authorization: Bearer mySecretBearerToken, '
          'jwt=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NSJ9.signaturePart123, '
          'mail=u110012345@kmu.edu.tw';
      final sanitized = AppLogger.sanitize(sample);
      expect(sanitized, isNot(contains('110012345')));
      expect(sanitized, isNot(contains('secret123')));
      expect(sanitized, isNot(contains('abcDEF123456')));
      expect(sanitized, isNot(contains('mySecretBearerToken')));
      expect(sanitized, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(sanitized, contains('***@kmu.edu.tw'));
    });
  });
}
