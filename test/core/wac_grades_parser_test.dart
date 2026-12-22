import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/api/services/wac_grades_service.dart';

void main() {
  group('WacGradesService.parseGradesHtml', () {
    test('parses semester summaries and course grades including pending and numeric scores', () {
      const sampleHtml = '''
<!DOCTYPE html>
<html>
<body>
<table><tr><td></td></tr></table>
<table>
  <tr>
    <th>學年-期</th><th>必得</th><th>選得</th><th>通識</th><th>合計</th>
    <th>可畢業學分</th><th>總修學分</th><th>加權總分</th><th>成績平均</th>
    <th>抵免學分</th><th>暑修學分</th><th>輔/雙學位</th><th>先修學分</th>
    <th>班名次</th><th>班人數</th>
  </tr>
  <tr>
    <td>114-2</td><td>12</td><td>3</td><td>2</td><td>17</td>
    <td>17</td><td>17</td><td>1428</td><td>84.0</td>
    <td>0</td><td>0</td><td>0</td><td>0</td>
    <td>5</td><td>60</td>
  </tr>
  <tr>
    <td>115-1</td><td>0</td><td>0</td><td>0</td><td>0</td>
    <td></td><td>25</td><td>--</td><td>--</td>
    <td>0</td><td>0</td><td>0</td><td>0</td>
    <td>--</td><td>--</td>
  </tr>
</table>
<table>
  <tr>
    <th>學年-期</th><th>開課序號</th><th>科目名稱</th><th>第幾冊</th>
    <th>選必修</th><th>通識別</th><th>學分數</th><th>成績</th>
    <th>成績狀態</th><th>畢業學分</th><th>教務確認</th><th>課程別</th>
  </tr>
  <tr>
    <td>115-1</td><td>0291001</td><td>管理學概論</td><td>1</td>
    <td>必修</td><td>非通識</td><td>3</td><td>-</td>
    <td>成績未送達</td><td>Y</td><td>1 成績未完成</td><td>0 一般課程</td>
  </tr>
  <tr>
    <td>114-2</td><td>0291002</td><td>基礎程式設計</td><td>1</td>
    <td>必修</td><td>非通識</td><td>3</td><td>88</td>
    <td>正常</td><td>Y</td><td>2 已確認</td><td>0 一般課程</td>
  </tr>
</table>
</body>
</html>
''';

      final report = WacGradesService.parseGradesHtml(sampleHtml);

      expect(report.semesters.length, 2);
      // Sorted descending: 115-1 first, then 114-2
      expect(report.semesters[0].semester, '115-1');
      expect(report.semesters[0].attemptedCredits, '25');
      expect(report.semesters[0].averageScore, '--');

      expect(report.semesters[1].semester, '114-2');
      expect(report.semesters[1].averageScore, '84.0');
      expect(report.semesters[1].classRank, '5');
      expect(report.semesters[1].classSize, '60');

      expect(report.courses.length, 2);
      expect(report.courses[0].courseName, '管理學概論');
      expect(report.courses[0].isPending, isTrue);
      expect(report.courses[0].isPassed, isFalse);

      expect(report.courses[1].courseName, '基礎程式設計');
      expect(report.courses[1].numericScore, 88.0);
      expect(report.courses[1].isPending, isFalse);
      expect(report.courses[1].isPassed, isTrue);
    });
  });
}
