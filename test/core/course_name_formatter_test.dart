import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/utils/course_name_formatter.dart';

void main() {
  group('formatDisplayCourseName', () {
    test('strips leading bracketed course code prefix', () {
      expect(formatDisplayCourseName('[ABTE4]AI法律與倫理'), 'AI法律與倫理');
      expect(formatDisplayCourseName('[AIMB9]管理學概論'), '管理學概論');
      expect(formatDisplayCourseName('[GE1001]國文'), '國文');
      expect(formatDisplayCourseName('[DEMO_CS101]計算機概論'), '計算機概論');
      expect(formatDisplayCourseName('[CS-101]資料結構'), '資料結構');
    });

    test('strips leading code prefix together with following spaces', () {
      expect(formatDisplayCourseName('[ABTE4] AI法律與倫理'), 'AI法律與倫理');
      expect(formatDisplayCourseName('  [AIMB9]   管理學概論  '), '管理學概論');
      expect(formatDisplayCourseName('[ABTE4]\t管理學概論'), '管理學概論');
    });

    test('keeps names without code prefix unchanged', () {
      expect(formatDisplayCourseName('管理學概論'), '管理學概論');
      expect(formatDisplayCourseName('  國文  '), '國文');
      expect(formatDisplayCourseName(''), '');
      expect(formatDisplayCourseName('   '), '');
    });

    test('falls back to original trimmed value when only code exists', () {
      expect(formatDisplayCourseName('[ABTE4]'), '[ABTE4]');
      expect(formatDisplayCourseName('  [ABTE4]  '), '[ABTE4]');
    });

    test('preserves brackets in the middle or end and non-code tags', () {
      expect(formatDisplayCourseName('生物化學[實驗]'), '生物化學[實驗]');
      expect(formatDisplayCourseName('[ABTE4]生物化學[實驗](一)'), '生物化學[實驗](一)');
      expect(formatDisplayCourseName('解剖學 (上)'), '解剖學 (上)');
      expect(formatDisplayCourseName('物理（A班）'), '物理（A班）');
      expect(formatDisplayCourseName('管理學[AIMB9]'), '管理學[AIMB9]');
      expect(formatDisplayCourseName('[ABTE4][EXTRA]管理學'), '[EXTRA]管理學');
      expect(formatDisplayCourseName('[通識]管理學概論'), '[通識]管理學概論');
      expect(formatDisplayCourseName('[A]單字代碼不動'), '[A]單字代碼不動');
      // 純英文標籤（無數字）不得被誤當成課程代碼刪除
      expect(formatDisplayCourseName('[EMI]管理學概論'), '[EMI]管理學概論');
      expect(formatDisplayCourseName('[EMI] Medical Ethics'), '[EMI] Medical Ethics');
      expect(formatDisplayCourseName('[GE]台灣文學選讀'), '[GE]台灣文學選讀');
      expect(formatDisplayCourseName('[Lab]有機化學實驗'), '[Lab]有機化學實驗');
      expect(formatDisplayCourseName('[Online]遠距專題'), '[Online]遠距專題');
      expect(formatDisplayCourseName('[1234]純數字代碼仍清'), '純數字代碼仍清');
      expect(formatDisplayCourseName('[A1]兩字元含數字仍清'), '兩字元含數字仍清');
    });

    test('handles English course names cleanly', () {
      expect(
        formatDisplayCourseName('[ABTE4]AI Law and Ethics'),
        'AI Law and Ethics',
      );
      expect(
        formatDisplayCourseName('[AIMB9] Introduction to Management (I)'),
        'Introduction to Management (I)',
      );
      expect(
        formatDisplayCourseName('Organic Chemistry [Lab]'),
        'Organic Chemistry [Lab]',
      );
    });
  });
}
