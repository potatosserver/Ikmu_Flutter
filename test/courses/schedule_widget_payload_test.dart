import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/api/models/course_models.dart';
import 'package:ikmu_flutter/core/services/class_reminder_service.dart';
import 'package:ikmu_flutter/features/courses/utils/schedule_widget_payload.dart';

void main() {
  group('桌面課表小工具資料組裝 (buildScheduleWidgetPayload)', () {
    test('過濾無實際上課時段課程、保留完整欄位並讓同課名多時段共用同一配色', () {
      const courses = <Course>[
        Course(
          id: '114-2-001',
          name: '生理學',
          englishco: 'Physiology',
          weekday: 1,
          startTime: '08:10',
          endTime: '10:00',
          startWeek: 1,
          endWeek: 18,
          credit: 3,
          teacher: '林教授',
          teafenam: 'Prof. Lin',
          classroom: 'CS301',
          periods: <String>['1', '2'],
        ),
        // 同課程另一時段，應分配完全相同 colorIndex 與色碼
        Course(
          id: '114-2-001-b',
          name: '生理學',
          englishco: 'Physiology',
          weekday: 3,
          startTime: '10:10',
          endTime: '11:00',
          startWeek: 1,
          endWeek: 18,
          credit: 3,
          teacher: '林教授',
          teafenam: 'Prof. Lin',
          classroom: 'CS301',
          periods: <String>['3'],
        ),
        // 無實際排課時段（如大學入門，periods 為空）應被過濾
        Course(
          id: '114-2-999',
          name: '大學入門',
          weekday: 0,
          startTime: '',
          endTime: '',
          startWeek: 1,
          endWeek: 18,
          credit: 0,
          periods: <String>[],
        ),
      ];

      final payload = buildScheduleWidgetPayload(courses);

      expect(payload.length, 2);
      expect(payload.any((e) => e['name'] == '大學入門'), isFalse);

      final first = payload[0];
      final second = payload[1];
      expect(first['id'], '114-2-001');
      expect(first['name'], '生理學');
      expect(first['englishName'], 'Physiology');
      expect(first['classroom'], 'CS301');
      expect(first['teacher'], '林教授');
      expect(first['englishTeacher'], 'Prof. Lin');
      expect(first['weekday'], 1);
      expect(first['periods'], <String>['1', '2']);
      expect(first['colorIndex'], second['colorIndex']);
      expect(first['lightBg'], second['lightBg']);
      expect(first['darkBg'], second['darkBg']);
      expect(first['lightFg'], isA<int>());
      expect(first['darkBorder'], isA<int>());
    });
  });

  group('上課提醒時段合併 (ClassReminderNotifier.buildMergedClassSlots)', () {
    test('相鄰節次合併為單一時段、非相鄰節次分開、並依語系輸出課名', () {
      const courses = <Course>[
        Course(
          id: '114-2-010',
          name: '解剖學',
          englishco: 'Anatomy',
          weekday: 2,
          startTime: '08:10',
          endTime: '15:00',
          startWeek: 1,
          endWeek: 18,
          credit: 4,
          classroom: ' IR201 ',
          // 1、2 連堂 + 5、6 連堂，中間跳過 3、4
          periods: <String>['1', '2', '5', '6'],
        ),
        Course(
          id: '114-2-011',
          name: '未排時段課',
          weekday: 0,
          startTime: '',
          endTime: '',
          startWeek: 1,
          endWeek: 18,
          credit: 1,
          periods: <String>[],
        ),
      ];

      final zhSlots = ClassReminderNotifier.buildMergedClassSlots(
        courses,
        locale: const Locale('zh', 'TW'),
      );
      expect(zhSlots.length, 2);
      expect(zhSlots[0]['className'], '解剖學');
      expect(zhSlots[0]['classroom'], 'IR201');
      expect(zhSlots[0]['weekday'], 2);
      expect(zhSlots[0]['startMin'], 8 * 60 + 10);
      expect(zhSlots[0]['endMin'], 10 * 60);
      expect(zhSlots[1]['startMin'], 13 * 60 + 10);
      expect(zhSlots[1]['endMin'], 15 * 60);

      final enSlots = ClassReminderNotifier.buildMergedClassSlots(
        courses,
        locale: const Locale('en', 'US'),
      );
      expect(enSlots.first['className'], 'Anatomy');
    });
  });
}
