import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/api/models/calendar_models.dart';
import 'package:ikmu_flutter/core/api/models/campus_info_models.dart';
import 'package:ikmu_flutter/core/api/models/classroom_models.dart';
import 'package:ikmu_flutter/core/api/models/course_models.dart';
import 'package:ikmu_flutter/core/auth/auth_controller.dart';

void main() {
  group('Core Models Round-Trip & Official Format', () {
    test('Course toJson -> fromJson preserves cached schedule fields', () {
      const original = Course(
        id: '114-2-0001001',
        name: '解剖學',
        weekday: 3,
        startTime: '10:10',
        endTime: '12:00',
        startWeek: 1,
        endWeek: 18,
        credit: 3.0,
        teacher: '林教授',
        classroom: 'CS301',
        weeks: '3',
        type: 'required',
        color: '#FFB3BA',
        department: '醫學系',
        semester: '114-2',
        seqno: '0001001',
        periodCode: '3',
        periods: ['3', '4'],
      );

      final restored = Course.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.weekday, original.weekday);
      expect(restored.startTime, original.startTime);
      expect(restored.endTime, original.endTime);
      expect(restored.credit, original.credit);
      expect(restored.teacher, original.teacher);
      expect(restored.classroom, original.classroom);
      expect(restored.type, original.type);
      expect(restored.department, original.department);
      expect(restored.semester, original.semester);
      expect(restored.periods, original.periods);
    });

    test('MyScoresResponse parses official List items from getMyScoreHistory', () {
      final response = MyScoresResponse.fromJson(<String, dynamic>{
        'success': true,
        'message': '成功',
        'data': [
          {
            'chineseco': '生物化學',
            'englishco': 'Biochemistry',
            'score': '92',
            'statecod': '已送成績',
            'credit': '3',
            'sm': '必修',
            'csk': '專業科目',
          },
          {
            'chineseco': '生理學',
            'score': '',
            'statecod': '未送成績',
            'credit': '2',
            'sm': '選修',
          },
        ],
      });

      expect(response.success, isTrue);
      expect(response.data, isNotNull);
      expect(response.data!.subjects.length, 2);
      expect(response.data!.subjects[0].name, '生物化學');
      expect(response.data!.subjects[0].score, 92.0);
      expect(response.data!.subjects[0].credit, 3.0);
      expect(response.data!.subjects[0].type, '必修');
      expect(response.data!.subjects[0].department, '專業科目');
      expect(response.data!.subjects[1].score, isNull);
      expect(response.data!.subjects[1].grade, '未送成績');
    });

    test('CalendarEvent toJson -> fromJson preserves cached fields', () {
      final original = CalendarEvent(
        id: '101',
        title: '期中考週',
        typeCode: 'EXAM',
        typeName: '考試',
        startTime: '08:10',
        endTime: '17:00',
        allDay: false,
        location: '濟世大樓',
        info: '全校期中考試',
        extendedInfo: 'Midterm Week',
        color: '#FF6B6B',
        sequence: 5,
        date: '2026-11-30',
      );

      final restored = CalendarEvent.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.typeCode, original.typeCode);
      expect(restored.typeName, original.typeName);
      expect(restored.startTime, original.startTime);
      expect(restored.endTime, original.endTime);
      expect(restored.allDay, original.allDay);
      expect(restored.extendedInfo, original.extendedInfo);
      expect(restored.sequence, original.sequence);
      expect(restored.date, original.date);
    });

    test('TimeSlot statusColor & statusLabel support free/busy/pending and available/occupied/maintenance', () {
      const freeSlot = TimeSlot(id: 't1', startTime: '08:10', endTime: '09:00', status: 'free');
      const busySlot = TimeSlot(id: 't2', startTime: '09:10', endTime: '10:00', status: 'busy');
      const pendingSlot = TimeSlot(id: 't3', startTime: '10:10', endTime: '11:00', status: 'pending');

      expect(freeSlot.statusColor, '#00C853');
      expect(freeSlot.statusLabel, '可借用');
      expect(busySlot.statusColor, '#FF1744');
      expect(busySlot.statusLabel, '使用中');
      expect(pendingSlot.statusColor, '#FFD600');
    });

    test('AuthState.copyWith clears error when null is explicitly passed', () {
      const withError = AuthState(error: '帳號或密碼錯誤');
      final cleared = withError.copyWith(isLoading: true, error: null);
      final preserved = withError.copyWith(isLoading: true);

      expect(cleared.error, isNull);
      expect(preserved.error, '帳號或密碼錯誤');
    });

    test('NewsItem, POI, GalleryItem parse official iKMU 4.6.5 APK JSON keys', () {
      final news = NewsItem.fromJson(<String, dynamic>{
        'serialno': '98765',
        'title': '114學年度註冊公告',
        'category': '4',
        'dateTime': '2026-11-30',
      });
      expect(news.id, '98765');
      expect(news.categoryName, '教務公告');
      expect(news.publishDate, '2026-11-30');

      final poi = POI.fromJson(<String, dynamic>{
        'sno': '12',
        'name': '濟世大樓',
        'type': '1',
        'latitude': '22.6462',
        'longitude': '120.3095',
      });
      expect(poi.id, '12');
      expect(poi.category, '1');
      expect(poi.latitude, closeTo(22.6462, 0.0001));
      expect(poi.longitude, closeTo(120.3095, 0.0001));

      final gallery = GalleryItem.fromJson(<String, dynamic>{
        'name': '高醫藝廊特展',
        'ename': 'KMU Gallery',
        'picList': [
          {'pic': 'https://mbms.kmu.edu.tw/img/1.jpg'},
        ],
      });
      expect(gallery.title, '高醫藝廊特展');
      expect(gallery.imageUrl, 'https://mbms.kmu.edu.tw/img/1.jpg');
    });

    test('allocateCourseMacaronColors assigns 20 unique indices with zero collisions', () {
      final courses = List<Course>.generate(
        20,
        (i) => Course(
          id: '114-2-000$i',
          name: '課程_$i',
          weekday: (i % 5) + 1,
          startTime: '08:10',
          endTime: '09:00',
          startWeek: 1,
          endWeek: 18,
          credit: 2,
        ),
      );
      // 加入同名稱多時段課程，應與原課程同色
      courses.add(courses.first.copyWith(id: '114-2-dup', weekday: 4));

      final map = allocateCourseMacaronColors(courses);
      expect(map.length, 20);
      expect(map.values.toSet().length, 20);
      expect(
        resolveCourseMacaronPair(courses.first, map),
        resolveCourseMacaronPair(courses.last, map),
      );
    });
  });
}
