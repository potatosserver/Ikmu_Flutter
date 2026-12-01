import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/api/models/course_models.dart';
import 'package:ikmu_flutter/core/api/services/irs_mqtt_service.dart';
import 'package:ikmu_flutter/core/services/notification_service.dart';
import 'package:ikmu_flutter/features/irs/models/irs_models.dart';
import 'package:ikmu_flutter/features/irs/services/irs_background_monitor_service.dart';
import 'package:ikmu_flutter/features/irs/utils/irs_course_recommender.dart';

void main() {
  group('IRS Models (aligned with official iKMU 4.6.5 APK)', () {
    test('IrsStudentClass parses both irsCurrentClass and irs/stu/class formats', () {
      // irsCurrentClass/{userId} format (MyKMUActivity.java)
      final currentJson = <String, dynamic>{
        'classId': '11420001',
        'className': '普通生物學',
        'englishco': 'General Biology',
        'classRoom': 'CS201',
        'teacherList': [
          {
            'teacherNo': 'T001',
            'teacherName': '王大明',
            'teafenam': 'Da-Ming Wang',
            'seqno': '001234',
          },
          {
            'teacherNo': 'T002',
            'teafenam': 'Xiao-Hua Lee',
            'seqno': '001235',
          },
        ],
      };
      final currentClass = IrsStudentClass.fromJson(currentJson);
      expect(currentClass.id, '11420001');
      expect(currentClass.name, '普通生物學');
      expect(currentClass.englishName, 'General Biology');
      expect(currentClass.classRoom, 'CS201');
      expect(currentClass.teacherList.length, 2);
      expect(currentClass.teacherList[0].id, 'T001');
      expect(currentClass.teacherList[0].name, '王大明');
      expect(currentClass.teacherList[0].englishName, 'Da-Ming Wang');
      expect(currentClass.teacherList[0].seqno, '001234');
      expect(currentClass.teacherList[1].id, 'T002');
      expect(currentClass.teacherList[1].name, 'Xiao-Hua Lee');

      // irs/stu/class format (IRSRecordActivity.java)
      final historyJson = <String, dynamic>{
        'cono': 'C001',
        'chineseco': '有機化學',
        'englishco': 'Organic Chemistry',
      };
      final historyClass = IrsStudentClass.fromJson(historyJson);
      expect(historyClass.id, 'C001');
      expect(historyClass.name, '有機化學');
      expect(historyClass.englishName, 'Organic Chemistry');
      expect(historyClass.teacherList, isEmpty);
    });

    test('IrsRealtimeQuestion parses official IRSActivity.parseMsg exam paper (type 99)', () {
      final rawQuestion = <String, dynamic>{
        'questionId': 'Q99001',
        'questionType': '99',
        'description': '期中隨堂測驗',
        'endTime': '20261130170000',
        'period': '300',
        'seqList': '001234,001235',
        'imgPath': 'img_001.png',
        'subQuList': [
          {
            'subQuOrder': '1',
            'questionType': '2',
            'description': '第一題單選',
            'imgPath': '',
            'imgFile': '',
            'optionList': [
              {'optKey': 'A', 'optVal': '選項一'},
              {'optKey': 'B', 'optVal': '選項二'},
            ],
          },
          {
            'subQuOrder': 2,
            'questionType': 4,
            'description': '第二題填空',
            'optionList': null,
          },
        ],
      };

      final q = IrsRealtimeQuestion.fromJson(rawQuestion);
      expect(q.id, 'Q99001');
      expect(q.type, 99);
      expect(q.content, '期中隨堂測驗');
      expect(q.answerTime, '20261130170000');
      expect(q.period, 300);
      expect(q.seqList, '001234,001235');
      expect(q.imagePath, 'img_001.png');
      expect(q.options, isEmpty);
      expect(q.subQuestions.length, 2);
      expect(q.subQuList.length, 2);
      expect(q.subQuestions[0].subQuOrder, 1);
      expect(q.subQuestions[0].questionType, '2');
      expect(q.subQuestions[0].options.length, 2);
      expect(q.subQuestions[0].options[0].key, 'A');
      expect(q.subQuestions[1].subQuOrder, 2);
      expect(q.subQuestions[1].questionType, '4');
      expect(q.subQuestions[1].options, isEmpty);
    });

    test('IrsExamDetail parses string numbers and string booleans defensively', () {
      final rawDetail = <String, dynamic>{
        'description': '隨堂小考',
        'teacherno': 'T001',
        'teafNam': '王大明',
        'ansTime': '2026/11/30 10:00:00',
        'totalScore': '100',
        'myScore': '85',
        'hideAns': 'false',
        'subquList': [
          {
            'questionId': 123,
            'questionType': '2',
            'description': '題目一',
            'score': '50',
            'correct': 'true',
            'hideAns': '0',
            'optionList': [
              {'optKey': 1, 'optVal': '答案A', 'correct': '1'},
            ],
          },
        ],
      };

      final detail = IrsExamDetail.fromJson(rawDetail);
      expect(detail.totalScore, 100);
      expect(detail.myScore, 85);
      expect(detail.hideAns, isFalse);
      expect(detail.subquList.length, 1);
      expect(detail.subquList.first.questionId, '123');
      expect(detail.subquList.first.score, 50);
      expect(detail.subquList.first.correct, isTrue);
      expect(detail.subquList.first.hideAns, isFalse);
      expect(detail.subquList.first.optionList?.first.optKey, '1');
      expect(detail.subquList.first.optionList?.first.correct, isTrue);
    });

    test('recommendIrsCourses only recommends at most 1 in-progress course within +-5 min', () {
      final irsClasses = [
        const IrsStudentClass(
          id: 'C101',
          name: '解剖學',
          teacherList: [
            IrsRealtimeTeacher(id: 'T1', name: '林教授', seqno: '0001'),
          ],
        ),
        const IrsStudentClass(
          id: 'C102',
          name: '生理學',
          teacherList: [
            IrsRealtimeTeacher(id: 'T2', name: '王教授', seqno: '0002'),
          ],
        ),
      ];
      final scheduleCourses = [
        const Course(
          id: '114-2-0001',
          name: '解剖學',
          weekday: 1,
          startTime: '10:10',
          endTime: '12:00',
          startWeek: 1,
          endWeek: 18,
          credit: 3,
          seqno: '0001',
          classroom: 'CS301',
        ),
        const Course(
          id: '114-2-0002',
          name: '生理學',
          weekday: 1,
          startTime: '11:10',
          endTime: '12:00',
          startWeek: 1,
          endWeek: 18,
          credit: 2,
          seqno: '0002',
        ),
      ];

      // 10:05 (開課前 5 分鐘) -> 命中解剖學，最多 1 門
      final atStartBuffer = recommendIrsCourses(
        irsClasses: irsClasses,
        scheduleCourses: scheduleCourses,
        now: DateTime(2026, 11, 30, 10, 5),
      );
      expect(atStartBuffer.length, 1);
      expect(atStartBuffer.first.irsClass.id, 'C101');
      expect(atStartBuffer.first.status, IrsRecommendStatus.inProgress);

      // 10:04 (開課前 6 分鐘) -> 不推薦
      final beforeBuffer = recommendIrsCourses(
        irsClasses: irsClasses,
        scheduleCourses: scheduleCourses,
        now: DateTime(2026, 11, 30, 10, 4),
      );
      expect(beforeBuffer, isEmpty);

      // 12:05 (結束後 5 分鐘) -> 仍命中，最多 1 門
      final atEndBuffer = recommendIrsCourses(
        irsClasses: irsClasses,
        scheduleCourses: scheduleCourses,
        now: DateTime(2026, 11, 30, 12, 5),
      );
      expect(atEndBuffer.length, 1);

      // 12:06 (結束後 6 分鐘) -> 不推薦
      final afterBuffer = recommendIrsCourses(
        irsClasses: irsClasses,
        scheduleCourses: scheduleCourses,
        now: DateTime(2026, 11, 30, 12, 6),
      );
      expect(afterBuffer, isEmpty);
    });

    test('WatchedIrsCourse topic matching and IrsNotificationTarget round-trip', () {
      const course = WatchedIrsCourse(
        classId: 'C200',
        className: '藥理學',
        teacherNo: 'T88',
        teacherName: '陳教授',
        seqno: '0042',
      );

      final restoredCourse = WatchedIrsCourse.fromJson(course.toJson());
      expect(restoredCourse.key, 'C200_T88');
      expect(restoredCourse.quickTopic, 'xnow_quick_C200_T88');
      expect(restoredCourse.normalTopic, 'xnow_normal_C200_T88');

      final matched = IrsBackgroundMonitorNotifier.matchCourseForTopic(
        'xnow_normal_C200_T88',
        [restoredCourse],
      );
      expect(matched?.className, '藥理學');
      expect(
        IrsBackgroundMonitorNotifier.matchCourseForTopic(
          'xnow_normal_OTHER_T99',
          [restoredCourse],
        ),
        isNull,
      );

      expect(
        IrsBackgroundMonitorNotifier.extractQuestionPreview(
          {'title': '下列何者為非？'},
          IrsMqttMsgType.quickQuiz,
        ),
        '下列何者為非？',
      );

      const target = IrsNotificationTarget(
        classId: 'C200',
        teacherNo: 'T88',
        className: '藥理學',
        teacherName: '陳教授',
        seqno: '0042',
        quid: 'Q777',
      );
      final restoredTarget = IrsNotificationTarget.fromJson(target.toJson());
      expect(restoredTarget.isValid, isTrue);
      expect(restoredTarget.classId, 'C200');
      expect(restoredTarget.teacherNo, 'T88');
      expect(restoredTarget.seqno, '0042');
      expect(restoredTarget.quid, 'Q777');
    });

    test('filterActiveWatchedCourses enforces +-5 min class window and rejects midnight/expired', () {
      const watched = [
        WatchedIrsCourse(
          classId: 'C200',
          className: '藥理學',
          teacherNo: 'T88',
          teacherName: '陳教授',
          seqno: '0042',
        ),
      ];
      const schedule = [
        Course(
          id: '114-2-0042',
          name: '藥理學',
          weekday: 1, // Monday (2026-11-30 is Monday)
          startTime: '10:10',
          endTime: '12:00',
          startWeek: 1,
          endWeek: 18,
          credit: 3,
          seqno: '0042',
        ),
      ];

      // 半夜 00:30 -> 不應啟動監控
      expect(
        IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
          watchedCourses: watched,
          scheduleCourses: schedule,
          now: DateTime(2026, 11, 30, 0, 30),
        ),
        isEmpty,
      );

      // 上課前 6 分鐘 (10:04) -> 不啟動
      expect(
        IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
          watchedCourses: watched,
          scheduleCourses: schedule,
          now: DateTime(2026, 11, 30, 10, 4),
        ),
        isEmpty,
      );

      // 上課前 5 分鐘 (10:05) -> 啟動監控
      expect(
        IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
          watchedCourses: watched,
          scheduleCourses: schedule,
          now: DateTime(2026, 11, 30, 10, 5),
        ).length,
        1,
      );

      // 下課後 5 分鐘 (12:05) -> 仍監控
      expect(
        IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
          watchedCourses: watched,
          scheduleCourses: schedule,
          now: DateTime(2026, 11, 30, 12, 5),
        ).length,
        1,
      );

      // 下課後 6 分鐘 (12:06) -> 停止監控
      expect(
        IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
          watchedCourses: watched,
          scheduleCourses: schedule,
          now: DateTime(2026, 11, 30, 12, 6),
        ),
        isEmpty,
      );

      // 過期舊題目 -> 應過濾
      final now = DateTime(2026, 11, 30, 10, 30, 0);
      expect(
        IrsBackgroundMonitorNotifier.isStaleOrExpiredQuestion(
          {'sendTime': '2026-11-30 10:10:00', 'period': 60},
          const {},
          now: now,
        ),
        isTrue,
      );
      // 官方 endTime ("yyyy/MM/dd HH:mm:ss") 已過期 -> 應過濾
      expect(
        IrsBackgroundMonitorNotifier.isStaleOrExpiredQuestion(
          const {},
          {'endTime': '2026/11/30 10:25:00'},
          now: now,
        ),
        isTrue,
      );
      // 官方 endTime 尚未截止 -> 應放行
      expect(
        IrsBackgroundMonitorNotifier.isStaleOrExpiredQuestion(
          const {},
          {'endTime': '2026/11/30 10:35:00'},
          now: now,
        ),
        isFalse,
      );
      // 剛發出的新題目 -> 應放行
      expect(
        IrsBackgroundMonitorNotifier.isStaleOrExpiredQuestion(
          {'sendTime': '2026-11-30 10:29:50', 'period': 60},
          const {},
          now: now,
        ),
        isFalse,
      );
    });
  });
}
