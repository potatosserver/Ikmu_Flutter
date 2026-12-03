// 應用程式商店審查專用測試帳號與離線示範資料
// 僅在輸入指定的審查測試帳密時啟用，不影響正式高醫帳號登入與 API 流程

import '../api/models/common_models.dart';
import '../api/models/course_models.dart';
import '../../features/irs/models/irs_models.dart';

class ReviewDemoAccount {
  ReviewDemoAccount._();

  /// 可透過 `--dart-define=ENABLE_REVIEW_DEMO=false` 於正式版停用審核展示帳號
  static const bool isEnabled = bool.fromEnvironment(
    'ENABLE_REVIEW_DEMO',
    defaultValue: true,
  );

  /// 提供給應用程式商店（Google Play / App Store）審查使用的測試帳號與密碼
  static const String userId = 'demo_reviewer';
  static const String password = 'IkmuReview2026!';
  static const String demoToken = 'demo_store_review_token';

  static bool isDemoCredentials(String inputUserId, String inputPassword) {
    if (!isEnabled) return false;
    return inputUserId.trim().toLowerCase() == userId &&
        inputPassword == password;
  }

  static bool isDemoUser(String? inputUserId) {
    return inputUserId != null &&
        inputUserId.trim().toLowerCase() == userId;
  }

  static const UserProfile demoProfile = UserProfile(
    userId: userId,
    userName: 'KMU Demo Student',
    userType: '學生',
    deptName: '醫學資訊學系',
    grade: '2',
    email: 'demo.student@kmu.example.edu.tw',
  );

  static const List<SemesterInfo> demoSemesters = <SemesterInfo>[
    SemesterInfo(
      id: '115-1',
      name: '115學年度 第1學期',
      isCurrent: true,
    ),
  ];

  static final ScheduleData demoScheduleData = ScheduleData(
    semester: '115-1',
    totalCredits: 16,
    courses: <Course>[
      const Course(
        id: '115-1-1001',
        name: '基礎醫學英文 (EAP)',
        weekday: 1,
        startTime: '08:10',
        endTime: '10:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '林怡君',
        classroom: 'CS310',
        periods: <String>['1', '2'],
        periodCode: '1',
        seqno: '1001',
        department: '語言與文化中心',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1002',
        name: 'AI 法律與醫療倫理',
        weekday: 2,
        startTime: '10:10',
        endTime: '12:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '陳志豪',
        classroom: 'CS406',
        periods: <String>['3', '4'],
        periodCode: '3',
        seqno: '1002',
        department: '通識教育中心',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1003',
        name: '數位公民資訊安全素養',
        weekday: 2,
        startTime: '13:10',
        endTime: '15:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '王建明',
        classroom: 'W12',
        periods: <String>['5', '6'],
        periodCode: '5',
        seqno: '1003',
        department: '資訊管理學系',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1004',
        name: 'Python 程式設計 (II)',
        weekday: 3,
        startTime: '13:10',
        endTime: '15:00',
        startWeek: 1,
        endWeek: 18,
        credit: 3,
        teacher: '張家豪',
        classroom: 'IR503',
        periods: <String>['5', '6'],
        periodCode: '5',
        seqno: '1004',
        department: '醫學資訊學系',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1005',
        name: '計算機概論',
        weekday: 4,
        startTime: '13:10',
        endTime: '16:00',
        startWeek: 1,
        endWeek: 18,
        credit: 3,
        teacher: '黃俊傑',
        classroom: 'IR503',
        periods: <String>['5', '6', '7'],
        periodCode: '5',
        seqno: '1005',
        department: '醫學資訊學系',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1006',
        name: '醫療照護體系概論',
        weekday: 5,
        startTime: '08:10',
        endTime: '10:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '李雅婷',
        classroom: 'CS407',
        periods: <String>['1', '2'],
        periodCode: '1',
        seqno: '1006',
        department: '醫務管理暨醫療資訊學系',
        semester: '115-1',
      ),
      const Course(
        id: '115-1-1007',
        name: '微積分 (一)',
        weekday: 5,
        startTime: '10:10',
        endTime: '12:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '吳宗翰',
        classroom: 'CS407',
        periods: <String>['3', '4'],
        periodCode: '3',
        seqno: '1007',
        department: '基礎科學中心',
        semester: '115-1',
      ),
    ],
  );

  static Map<String, dynamic> demoCourseDetail(Course course) {
    return <String, dynamic>{
      'cono': course.seqno ?? course.id,
      'credit': course.credit.toString(),
      'sm': '必修',
      'deptnam': course.department ?? '醫學資訊學系',
      'teafenam': course.teacher ?? '示範教師',
      'roomNo': course.classroom ?? 'CS407',
    };
  }

  static const List<IrsRealtimeTeacher> demoIrsTeachers = <IrsRealtimeTeacher>[
    IrsRealtimeTeacher(
      id: 'T001',
      name: '王建明 (Demo)',
      seqno: '1003',
    ),
  ];

  static const List<IrsStudentClass> demoIrsClasses = <IrsStudentClass>[
    IrsStudentClass(
      id: 'DEMO_AISY1',
      name: '數位公民資訊安全素養',
      englishName: 'Digital Citizenship & Information Security',
      teacherNo: 'T001',
      teacherName: '王建明',
      seqno: '1003',
      classRoom: 'W12',
      teacherList: demoIrsTeachers,
    ),
    IrsStudentClass(
      id: 'DEMO_PY202',
      name: 'Python 程式設計 (II)',
      englishName: 'Python Programming (II)',
      teacherNo: 'T002',
      teacherName: '張家豪',
      seqno: '1004',
      classRoom: 'IR503',
      teacherList: <IrsRealtimeTeacher>[
        IrsRealtimeTeacher(id: 'T002', name: '張家豪 (Demo)', seqno: '1004'),
      ],
    ),
  ];
}
