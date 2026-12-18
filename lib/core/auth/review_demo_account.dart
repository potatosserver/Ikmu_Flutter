// 應用程式商店審查專用測試帳號與離線示範資料
// 僅在輸入指定的審查測試帳密時啟用，不影響正式高醫帳號登入與 API 流程

import '../api/models/calendar_models.dart';
import '../api/models/common_models.dart';
import '../api/models/course_models.dart';
import '../config/app_environment.dart';
import '../../features/irs/models/irs_models.dart';

class ReviewDemoAccount {
  ReviewDemoAccount._();

  /// 可透過 `--dart-define=ENABLE_REVIEW_DEMO=true` 於送審建置時啟用審核展示帳號
  static const bool isEnabled = bool.fromEnvironment(
    'ENABLE_REVIEW_DEMO',
    defaultValue: false,
  );

  /// 提供給應用程式商店（Google Play / App Store）審查使用的測試帳號與密碼
  static const String userId = 'demo_reviewer';
  static const String password = 'IkmuReview2026!';
  static const String demoStudentId = '115000001';
  static const String demoToken = 'demo_store_review_token';

  static bool isDemoCredentials(String inputUserId, String inputPassword) {
    if (!isEnabled) return false;
    return inputUserId.trim().toLowerCase() == userId &&
        inputPassword == password;
  }

  static bool isDemoUser(String? inputUserId) {
    if (AppEnvironment.isWebSimulator) return true;
    final normalized = inputUserId?.trim().toLowerCase();
    return normalized == userId || normalized == demoStudentId;
  }

  static const UserProfile demoProfile = UserProfile(
    userId: demoStudentId,
    userName: '高醫體驗生',
    userType: '學生',
    deptName: '醫學資訊學系',
    grade: '2',
    email: 'u115000001@kmu.edu.tw',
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

  /// 離線示範用 IRS 問卷列表
  static const List<IrsQuestionnaire> demoIrsQuestionnaires = <IrsQuestionnaire>[
    IrsQuestionnaire(
      id: 'demo_q_python_quiz',
      title: 'Python 程式設計 (II) 隨堂互動測驗',
      description: '本週物件導向與非同步程式設計重點隨堂練習（離線模擬）',
      startTime: '08:00',
      endTime: '23:59',
      isActive: true,
      questionCount: 3,
      category: '隨堂測驗',
      targetAudience: '修課學生',
    ),
    IrsQuestionnaire(
      id: 'demo_q_midterm_feedback',
      title: '115-1 期中教學回饋問卷',
      description: '協助授課教師了解課程節奏與學習狀況（離線模擬）',
      startTime: '08:00',
      endTime: '23:59',
      isActive: true,
      questionCount: 2,
      category: '教學回饋',
      targetAudience: '全體學生',
    ),
  ];

  /// 離線示範用 IRS 問卷詳情
  static IrsQuestionnaireDetail demoIrsQuestionnaireDetail(String id) {
    final questionnaire = demoIrsQuestionnaires.firstWhere(
      (q) => q.id == id,
      orElse: () => demoIrsQuestionnaires.first,
    );

    if (questionnaire.id == 'demo_q_midterm_feedback') {
      return IrsQuestionnaireDetail(
        questionnaire: questionnaire,
        questions: const <IrsQuestion>[
          IrsQuestion(
            id: 'fb_q1',
            questionnaireId: 'demo_q_midterm_feedback',
            sequence: 1,
            content: '您對本學期目前課程進度的吸收程度為何？',
            type: IrsQuestionType.singleChoice,
            isRequired: true,
            options: <IrsOption>[
              IrsOption(id: 'opt_1', content: '非常充實，完全跟得上'),
              IrsOption(id: 'opt_2', content: '適中，大致能理解'),
              IrsOption(id: 'opt_3', content: '稍微偏快，需要課後複習'),
              IrsOption(id: 'opt_4', content: '進度太快，希望能補充範例'),
            ],
          ),
          IrsQuestion(
            id: 'fb_q2',
            questionnaireId: 'demo_q_midterm_feedback',
            sequence: 2,
            content: '對課程內容或實作練習有任何建議嗎？',
            type: IrsQuestionType.textInput,
            isRequired: false,
            options: <IrsOption>[],
          ),
        ],
      );
    }

    return IrsQuestionnaireDetail(
      questionnaire: questionnaire,
      questions: const <IrsQuestion>[
        IrsQuestion(
          id: 'py_q1',
          questionnaireId: 'demo_q_python_quiz',
          sequence: 1,
          content: '在 Python 中，哪一個關鍵字用於定義非同步協程函式？',
          type: IrsQuestionType.singleChoice,
          isRequired: true,
          options: <IrsOption>[
            IrsOption(id: 'A', content: 'async def'),
            IrsOption(id: 'B', content: 'await def'),
            IrsOption(id: 'C', content: 'future def'),
            IrsOption(id: 'D', content: 'thread def'),
          ],
        ),
        IrsQuestion(
          id: 'py_q2',
          questionnaireId: 'demo_q_python_quiz',
          sequence: 2,
          content: '下列哪些屬於 Python 的不可變（Immutable）資料型別？（多選）',
          type: IrsQuestionType.multipleChoice,
          isRequired: true,
          options: <IrsOption>[
            IrsOption(id: 'A', content: 'tuple'),
            IrsOption(id: 'B', content: 'str'),
            IrsOption(id: 'C', content: 'list'),
            IrsOption(id: 'D', content: 'dict'),
          ],
        ),
        IrsQuestion(
          id: 'py_q3',
          questionnaireId: 'demo_q_python_quiz',
          sequence: 3,
          content: '請簡述您在實作專題時最常使用的 Python 套件。',
          type: IrsQuestionType.textInput,
          isRequired: false,
          options: <IrsOption>[],
        ),
      ],
    );
  }

  /// 離線示範用 IRS 即時答題題目（依所選課程動態切換）
  static IrsRealtimeQuestion demoIrsRealtimeQuestion(String? classId) {
    if (classId == 'DEMO_AISY1') {
      return const IrsRealtimeQuestion(
        id: 'demo_live_aisy_1',
        content: '【即時互動模擬】下列哪一種做法最能有效防範釣魚網站竊取校園帳號？',
        type: 2,
        secno: '1003',
        period: 120,
        options: <IrsRealtimeOption>[
          IrsRealtimeOption(key: '1', value: '啟用雙因素驗證 (2FA) 並確認網址網域'),
          IrsRealtimeOption(key: '2', value: '所有網站都使用同一組密碼方便記憶'),
          IrsRealtimeOption(key: '3', value: '直接點擊陌生信件中的登入連結'),
          IrsRealtimeOption(key: '4', value: '將密碼寫在瀏覽器書籤名稱中'),
        ],
      );
    }

    return const IrsRealtimeQuestion(
      id: 'demo_live_py_1',
      content: '【即時互動模擬】執行 [x * 2 for x in range(3)] 的輸出結果為何？',
      type: 2,
      secno: '1004',
      period: 120,
      options: <IrsRealtimeOption>[
        IrsRealtimeOption(key: '1', value: '[0, 2, 4]'),
        IrsRealtimeOption(key: '2', value: '[2, 4, 6]'),
        IrsRealtimeOption(key: '3', value: '[0, 1, 2]'),
        IrsRealtimeOption(key: '4', value: '[1, 2, 3]'),
      ],
    );
  }

  /// 離線示範用 IRS 歷史作答紀錄
  static List<IrsAnswerRecord> demoIrsAnswerRecords(String courseId) {
    return <IrsAnswerRecord>[
      IrsAnswerRecord.fromJson(<String, dynamic>{
        'quid': 'demo_rec_1',
        'courseId': courseId,
        'description': '第 6 週隨堂測驗：資料結構時間複雜度分析',
        'questionType': '2',
        'stuAns': 'A',
        'correctAns': 'A',
        'score': '100',
        'createTime': '2026-11-28 14:15:00',
      }),
      IrsAnswerRecord.fromJson(<String, dynamic>{
        'quid': 'demo_rec_2',
        'courseId': courseId,
        'description': '第 5 週快問快答：HTTPS 憑證驗證機制',
        'questionType': '2',
        'stuAns': 'B',
        'correctAns': 'B',
        'score': '100',
        'createTime': '2026-11-21 13:40:00',
      }),
      IrsAnswerRecord.fromJson(<String, dynamic>{
        'quid': 'demo_rec_3',
        'courseId': courseId,
        'description': '第 4 週互動練習：演算法遞迴終止條件',
        'questionType': '2',
        'stuAns': 'C',
        'correctAns': 'A',
        'score': '0',
        'createTime': '2026-11-14 14:05:00',
      }),
    ];
  }

  /// 離線示範用行事曆事件（依月份動態產生，確保任何月份皆有內容可瀏覽）
  static List<CalendarEvent> demoCalendarEvents(DateTime month) {
    String fmt(int day) =>
        '${month.year}-${month.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    final ym = '${month.year}${month.month.toString().padLeft(2, '0')}';

    return <CalendarEvent>[
      CalendarEvent.fromApi(<String, dynamic>{
        'id': 'demo_${ym}_1',
        'title': '115-1 期中學習預警與輔導週',
        'atype': '1',
        'atype_name': '教務',
        'start_time': '08:00',
        'end_time': '17:00',
        'all_day': true,
        'location': '教務處 / 各系所',
        'info': '請同學留意各科目期中評量進度，必要時可預約導師與教學助理進行學習輔導。',
        'einfo': 'Midterm academic advising week.',
        'dateFrom': fmt(5),
      }),
      CalendarEvent.fromApi(<String, dynamic>{
        'id': 'demo_${ym}_2',
        'title': '智慧醫療與 AI 應用專題講座',
        'atype': '2',
        'atype_name': '演講',
        'start_time': '13:30',
        'end_time': '15:30',
        'all_day': false,
        'location': '國際學術研究大樓 B2 會議廳',
        'info': '邀請臨床醫師與資料科學家分享生成式 AI 於病歷摘要與臨床決策輔助的實務經驗。',
        'einfo': 'Smart Healthcare & AI Seminar at IR B2 Auditorium.',
        'dateFrom': fmt(12),
      }),
      CalendarEvent.fromApi(<String, dynamic>{
        'id': 'demo_${ym}_3',
        'title': '通識課程加退選與學習護照認證截止',
        'atype': 'ASSIGNMENT',
        'atype_name': '截止',
        'start_time': '00:00',
        'end_time': '23:59',
        'all_day': true,
        'location': '資訊系統 WAC',
        'info': '請於期限內完成通識微學分與校園講座認證登錄。',
        'einfo': 'General education credit & passport verification deadline.',
        'dateFrom': fmt(18),
      }),
      CalendarEvent.fromApi(<String, dynamic>{
        'id': 'demo_${ym}_4',
        'title': '高醫校園健走與社團成果展',
        'atype': '3',
        'atype_name': '活動',
        'start_time': '09:00',
        'end_time': '16:00',
        'all_day': false,
        'location': '風雨球場 / 國研廣場',
        'info': '歡迎全校師生共同參與社團靜態展演與闖關活動，完成集點可兌換限量紀念品。',
        'einfo': 'KMU Campus Walk & Student Club Expo.',
        'dateFrom': fmt(24),
      }),
    ];
  }
}
