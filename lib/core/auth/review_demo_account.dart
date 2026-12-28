// 應用程式商店審查專用測試帳號與離線示範資料
// 僅在輸入指定的審查測試帳密或 Web 離線模擬器模式時啟用，不影響正式高醫帳號登入與 API 流程

import '../api/models/calendar_models.dart';
import '../api/models/campus_info_models.dart';
import '../api/models/common_models.dart';
import '../api/models/course_models.dart';
import '../api/services/wac_grades_service.dart';
import '../api/services/weather_service.dart';
import '../config/app_environment.dart';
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
  static const String demoStudentId = '115000001';
  static const String demoToken = 'demo_store_review_token';
  static const String currentSemesterId = '115-1';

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

  /// 供 UI 顯示用的學號／帳號：示範帳號統一顯示 9 碼示範學號（115000001），避免顯示 demo_reviewer
  static String displayStudentId(String? rawUserId, UserProfile? profile) {
    if (isDemoUser(rawUserId) || isDemoUser(profile?.userId)) {
      return demoStudentId;
    }
    final trimmedRaw = rawUserId?.trim() ?? '';
    if (trimmedRaw.isNotEmpty) return trimmedRaw;
    return profile?.userId.trim() ?? '';
  }

  static const UserProfile demoProfile = UserProfile(
    userId: demoStudentId,
    userName: '高醫體驗生',
    userType: '學生',
    deptName: '醫學資訊學系',
    grade: '2',
    email: 'u115000001@kmu.edu.tw',
  );

  static String get demoDeptGrade =>
      '${demoProfile.deptName ?? '醫學資訊學系'} ${demoProfile.grade ?? '2'} 年級';

  /// 離線示範用高雄三民區天氣資料（依當地時段切換日夜圖示）
  static WeatherData demoWeatherData({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return WeatherData(
      temperature: 26.5,
      apparentTemperature: 28.0,
      relativeHumidity: 68,
      windSpeed: 10.5,
      weatherCode: 1,
      isDay: ref.hour >= 6 && ref.hour < 18,
      timezone: 'Asia/Taipei',
    );
  }

  static const List<SemesterInfo> demoSemesters = <SemesterInfo>[
    SemesterInfo(
      id: '115-1',
      name: '115學年度 第1學期',
      isCurrent: true,
    ),
    SemesterInfo(
      id: '114-2',
      name: '114學年度 第2學期',
      isCurrent: false,
    ),
    SemesterInfo(
      id: '114-1',
      name: '114學年度 第1學期',
      isCurrent: false,
    ),
  ];

  static const ScheduleData demoScheduleData = ScheduleData(
    semester: currentSemesterId,
    totalCredits: 18,
    courses: <Course>[
      Course(
        id: '115-1-1001',
        name: '基礎醫學英文 (EAP)',
        englishco: 'English for Academic Medical Purposes',
        weekday: 1,
        startTime: '08:10',
        endTime: '10:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '林怡君',
        teafnam: '林怡君',
        teafenam: 'LIN, YI-CHUN',
        classroom: 'CS310',
        periods: <String>['1', '2'],
        periodCode: '1',
        seqno: '1001',
        cono: 'GE1001',
        department: '語言與文化中心',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1008',
        name: '臨床資料分析實務',
        englishco: 'Clinical Data Analytics Practicum',
        weekday: 1,
        startTime: '13:10',
        endTime: '15:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '許志遠',
        teafnam: '許志遠',
        teafenam: 'HSU, CHIH-YUAN',
        classroom: 'IR502',
        periods: <String>['5', '6'],
        periodCode: '5',
        seqno: '1008',
        cono: 'MI2008',
        department: '醫學資訊學系',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1002',
        name: 'AI 法律與醫療倫理',
        englishco: 'AI Law and Medical Ethics',
        weekday: 2,
        startTime: '10:10',
        endTime: '12:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '陳志豪',
        teafnam: '陳志豪',
        teafenam: 'CHEN, CHIH-HAO',
        classroom: 'CS406',
        periods: <String>['3', '4'],
        periodCode: '3',
        seqno: '1002',
        cono: 'GE1002',
        department: '通識教育中心',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1003',
        name: '數位公民資訊安全素養',
        englishco: 'Digital Citizenship & Information Security',
        weekday: 2,
        startTime: '13:10',
        endTime: '15:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '王建明',
        teafnam: '王建明',
        teafenam: 'WANG, CHIEN-MING',
        classroom: 'W12',
        periods: <String>['5', '6'],
        periodCode: '5',
        seqno: '1003',
        cono: 'DEMO_AISY1',
        department: '醫學資訊學系',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1004',
        name: 'Python 程式設計 (II)',
        englishco: 'Python Programming (II)',
        weekday: 3,
        startTime: '13:10',
        endTime: '15:00',
        startWeek: 1,
        endWeek: 18,
        credit: 3,
        teacher: '張家豪',
        teafnam: '張家豪',
        teafenam: 'CHANG, CHIA-HAO',
        classroom: 'IR503',
        periods: <String>['5', '6'],
        periodCode: '5',
        seqno: '1004',
        cono: 'DEMO_PY202',
        department: '醫學資訊學系',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1005',
        name: '計算機概論',
        englishco: 'Introduction to Computer Science',
        weekday: 4,
        startTime: '13:10',
        endTime: '16:00',
        startWeek: 1,
        endWeek: 18,
        credit: 3,
        teacher: '黃俊傑',
        teafnam: '黃俊傑',
        teafenam: 'HUANG, CHUN-CHIEH',
        classroom: 'IR503',
        periods: <String>['5', '6', '7'],
        periodCode: '5',
        seqno: '1005',
        cono: 'DEMO_CS101',
        department: '醫學資訊學系',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1006',
        name: '醫療照護體系概論',
        englishco: 'Introduction to Healthcare Systems',
        weekday: 5,
        startTime: '08:10',
        endTime: '10:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '李雅婷',
        teafnam: '李雅婷',
        teafenam: 'LEE, YA-TING',
        classroom: 'CS407',
        periods: <String>['1', '2'],
        periodCode: '1',
        seqno: '1006',
        cono: 'MI2006',
        department: '醫務管理暨醫療資訊學系',
        semester: currentSemesterId,
      ),
      Course(
        id: '115-1-1007',
        name: '微積分 (一)',
        englishco: 'Calculus (I)',
        weekday: 5,
        startTime: '10:10',
        endTime: '12:00',
        startWeek: 1,
        endWeek: 18,
        credit: 2,
        teacher: '吳宗翰',
        teafnam: '吳宗翰',
        teafenam: 'WU, TSUNG-HAN',
        classroom: 'CS407',
        periods: <String>['3', '4'],
        periodCode: '3',
        seqno: '1007',
        cono: 'BS1007',
        department: '基礎科學中心',
        semester: currentSemesterId,
      ),
    ],
  );

  static Map<String, dynamic> demoCourseDetail(Course course) {
    final isGeneral = (course.department ?? '').contains('通識') ||
        (course.department ?? '').contains('語言');
    final isElective = course.seqno == '1008' || course.seqno == '1003';
    final sm = isGeneral ? '通識' : (isElective ? '選修' : '必修');
    final esm = isGeneral ? 'General' : (isElective ? 'Elective' : 'Required');

    return <String, dynamic>{
      'cono': course.cono ?? course.seqno ?? course.id,
      'credit': course.credit.toString(),
      'sm': sm,
      'esm': esm,
      'deptnam': course.department ?? '醫學資訊學系',
      'edeptnam': 'Dept. of Medical Informatics',
      'teafnam': course.teafnam ?? course.teacher ?? '示範教師',
      'teafenam': course.teafenam ?? course.teacher ?? 'Demo Instructor',
      'roomNo': course.classroom ?? 'CS407',
      'outline': <Map<String, String>>[
        <String, String>{
          'syllabn': '第 1-6 週：核心概念建立、基礎理論導讀與課堂案例討論',
        },
        <String, String>{
          'syllabn': '第 7-12 週：實務專題操作、期中評量與分組實作演練',
        },
        <String, String>{
          'syllabn': '第 13-18 週：跨領域整合應用、期末成果發表與總結評量',
        },
      ],
      'textbook': <Map<String, String>>[
        <String, String>{
          'title': '${course.name} 授課講義與實作手冊',
          'author': course.teacher ?? '授課教師',
          'pub': '高雄醫學大學教材室',
        },
      ],
    };
  }

  /// 離線示範用歷年成績報告（涵蓋 115-1 本學期與 114-2 / 114-1 完整歷年紀錄）
  static WacGradesReport demoGradesReport({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return WacGradesReport(
      fetchedAt: ref,
      semesters: const <WacSemesterSummary>[
        WacSemesterSummary(
          semester: '115-1',
          requiredCredits: '10',
          electiveCredits: '4',
          generalCredits: '4',
          earnedCredits: '18',
          gradCredits: '18',
          attemptedCredits: '18',
          weightedTotal: '1596',
          averageScore: '88.67',
          transferCredits: '0',
          summerCredits: '0',
          minorDoubleCredits: '0',
          advancedCredits: '0',
          classRank: '6',
          classSize: '48',
        ),
        WacSemesterSummary(
          semester: '114-2',
          requiredCredits: '12',
          electiveCredits: '4',
          generalCredits: '2',
          earnedCredits: '18',
          gradCredits: '18',
          attemptedCredits: '18',
          weightedTotal: '1558',
          averageScore: '86.56',
          transferCredits: '0',
          summerCredits: '0',
          minorDoubleCredits: '0',
          advancedCredits: '0',
          classRank: '9',
          classSize: '48',
        ),
        WacSemesterSummary(
          semester: '114-1',
          requiredCredits: '11',
          electiveCredits: '3',
          generalCredits: '4',
          earnedCredits: '18',
          gradCredits: '18',
          attemptedCredits: '18',
          weightedTotal: '1526',
          averageScore: '84.78',
          transferCredits: '0',
          summerCredits: '0',
          minorDoubleCredits: '0',
          advancedCredits: '0',
          classRank: '11',
          classSize: '48',
        ),
      ],
      courses: const <WacCourseGrade>[
        // 115-1（與 demoScheduleData 8 門課完全對齊）
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'GE1001',
          courseName: '基礎醫學英文 (EAP)',
          bookVolume: '',
          category: '通識',
          generalCategory: '語文領域',
          credits: '2',
          scoreText: '88',
          numericScore: 88,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'MI2008',
          courseName: '臨床資料分析實務',
          bookVolume: '',
          category: '選修',
          generalCategory: '',
          credits: '2',
          scoreText: '92',
          numericScore: 92,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'GE1002',
          courseName: 'AI 法律與醫療倫理',
          bookVolume: '',
          category: '通識',
          generalCategory: '人文社會',
          credits: '2',
          scoreText: '87',
          numericScore: 87,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'DEMO_AISY1',
          courseName: '數位公民資訊安全素養',
          bookVolume: '',
          category: '選修',
          generalCategory: '',
          credits: '2',
          scoreText: '90',
          numericScore: 90,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'DEMO_PY202',
          courseName: 'Python 程式設計 (II)',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '94',
          numericScore: 94,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'DEMO_CS101',
          courseName: '計算機概論',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '86',
          numericScore: 86,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'MI2006',
          courseName: '醫療照護體系概論',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '2',
          scoreText: '89',
          numericScore: 89,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '115-1',
          courseCode: 'BS1007',
          courseName: '微積分 (一)',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '2',
          scoreText: '82',
          numericScore: 82,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),

        // 114-2
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'MI1021',
          courseName: 'Python 程式設計 (I)',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '91',
          numericScore: 91,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'MI1022',
          courseName: '資料庫系統導論',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '88',
          numericScore: 88,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'MI1023',
          courseName: '生物統計學',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '84',
          numericScore: 84,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'MI1024',
          courseName: '醫學術語與病歷閱讀',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '85',
          numericScore: 85,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'MI1025',
          courseName: '健康資料視覺化',
          bookVolume: '',
          category: '選修',
          generalCategory: '',
          credits: '4',
          scoreText: '87',
          numericScore: 87,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-2',
          courseCode: 'GE1026',
          courseName: '當代公共衛生議題',
          bookVolume: '',
          category: '通識',
          generalCategory: '自然與生命',
          credits: '2',
          scoreText: '83',
          numericScore: 83,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),

        // 114-1
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'MI1011',
          courseName: '程式設計基礎',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '89',
          numericScore: 89,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'MI1012',
          courseName: '線性代數',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '81',
          numericScore: 81,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'MI1013',
          courseName: '人體解剖生理學概論',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '3',
          scoreText: '84',
          numericScore: 84,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'MI1014',
          courseName: '醫學資訊導論',
          bookVolume: '',
          category: '必修',
          generalCategory: '',
          credits: '2',
          scoreText: '87',
          numericScore: 87,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'MI1015',
          courseName: '網頁前端開發入門',
          bookVolume: '',
          category: '選修',
          generalCategory: '',
          credits: '3',
          scoreText: '86',
          numericScore: 86,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
        WacCourseGrade(
          semester: '114-1',
          courseCode: 'GE1016',
          courseName: '大學英文與簡報表達',
          bookVolume: '',
          category: '通識',
          generalCategory: '語文領域',
          credits: '4',
          scoreText: '83',
          numericScore: 83,
          status: '及格',
          countsForGraduation: 'Y',
          officeConfirm: '已確認',
          courseType: '一般',
        ),
      ],
    );
  }

  /// 離線示範用校園公告（依今天日期動態產生發布日，確保開頁不顯示過期舊日期）
  static List<NewsItem> demoNewsByCategory(
    String categoryCode, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    String daysAgo(int days) {
      final dt = ref.subtract(Duration(days: days));
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }

    switch (categoryCode) {
      case '2': // 學務公告
        return <NewsItem>[
          NewsItem(
            id: 'demo_sa_1',
            title: '【學務公告】學生宿舍創新館(B館)自習室與交誼廳使用規範更新',
            publishDate: daysAgo(0),
            summary: '為維護住宿生夜間閱讀與交流品質，自本週起調整自習區預約與清潔規則。',
            category: '2',
            categoryName: '學務公告',
            author: '學務處住宿輔導組',
            isImportant: true,
            views: 412,
            content: '''
<p>各位住宿同學您好：</p>
<p>為維護宿舍創新館（B 館）公共空間之使用品質，自本週起更新以下管理原則：</p>
<ul>
  <li>自習區開放時間為每日 07:00 至 24:00，期中與期末考前兩週延長至隔日 02:00。</li>
  <li>使用交誼廳進行小組討論時，請於 22:00 後降低音量，並於離場前恢復桌椅整潔。</li>
  <li>個人物品請勿佔位超過 60 分鐘，樓長巡視時將協助移置失物招領處。</li>
</ul>
<p>如有任何疑問，請洽學務處住宿輔導組（分機 2126）。</p>
''',
            linkUrl: 'https://www.kmu.edu.tw',
          ),
          NewsItem(
            id: 'demo_sa_2',
            title: '115 學年度第 1 學期校內外獎助學金與急難扶助申請開跑',
            publishDate: daysAgo(2),
            summary: '本學期優秀學生獎學金、清寒助學金已開放線上登錄，請留意各系所初審截止時間。',
            category: '2',
            categoryName: '學務公告',
            author: '學務處生活輔導組',
            views: 689,
            content: '''
<p>本學期校內外各項獎助學金已陸續開放申請，請符合資格同學備妥以下資料：</p>
<ul>
  <li>歷年成績單電子檔（可先透過校務資訊系統確認學期平均與排名）。</li>
  <li>申請書暨個人自傳、導師推薦意見表。</li>
  <li>相關清寒或特殊境遇證明文件（依各獎項規定）。</li>
</ul>
<p>請於截止日前完成線上填報並繳交紙本至生活輔導組。</p>
''',
          ),
          NewsItem(
            id: 'demo_sa_3',
            title: '高醫社團成果展暨校園健康走活動志工招募',
            publishDate: daysAgo(5),
            summary: '歡迎各系同學報名擔任活動引導與攤位志工，全程參與核發服務學習時數 4 小時。',
            category: '2',
            categoryName: '學務公告',
            author: '學務處課外活動組',
            views: 278,
            content:
                '<p>本學期社團成果展將於風雨球場與國研廣場盛大舉行，誠徵 30 名校園志工協助動線引導與集點兌換。完成服務者將核發服務學習時數 4 小時與活動餐盒。</p>',
          ),
        ];

      case '4': // 教務公告
        return <NewsItem>[
          NewsItem(
            id: 'demo_aa_1',
            title: '【教務公告】115-1 期中教學評量、停修申請與考試週注意事項',
            publishDate: daysAgo(0),
            summary: '提醒同學留意本學期期中評量與停修線上申請截止時間，並提前確認考場座位。',
            category: '4',
            categoryName: '教務公告',
            author: '教務處課務組',
            isImportant: true,
            views: 935,
            content: '''
<p>各位同學好：</p>
<p>115 學年度第 1 學期期中評量及教學意見回饋相關時程如下：</p>
<ul>
  <li>期中評量期間請務必攜帶學生證或出示數位學生證入場應試。</li>
  <li>課程停修申請須經授課教師與導師線上核章，逾期系統將自動關閉。</li>
  <li>請於考前確認各科考試教室與時間，若有衝堂請儘速聯繫課務組。</li>
</ul>
<p>預祝各位同學考試順利！</p>
''',
            linkUrl: 'https://wac.kmu.edu.tw',
          ),
          NewsItem(
            id: 'demo_aa_2',
            title: '跨領域學分學程（智慧醫療與資料科學）開放加選申請',
            publishDate: daysAgo(3),
            summary: '歡迎大學部二年級以上同學跨系修習，修滿 15 學分即可獲頒學分學程證書。',
            category: '4',
            categoryName: '教務公告',
            author: '教務處註冊組',
            views: 514,
            content:
                '<p>為培育具醫療背景與資料科學實務能力之跨領域人才，本學期開放「智慧醫療與資料科學學分學程」線上申請。修畢核心課程 Python 程式設計與臨床資料分析實務者可優先抵免部分學分。</p>',
          ),
          NewsItem(
            id: 'demo_aa_3',
            title: '115 學年度通識微學分工作坊認證登錄提醒',
            publishDate: daysAgo(6),
            summary: '參與校園專題講座與工作坊之同學，請於活動結束後 14 日內完成心得上傳。',
            category: '4',
            categoryName: '教務公告',
            author: '通識教育中心',
            views: 340,
            content:
                '<p>同學修習通識微學分工作坊並完成簽到退後，請記得於期限內至系統上傳 300 字學習回饋，審核通過後即自動累計學分時數。</p>',
          ),
        ];

      default: // '1' 校園公告
        return <NewsItem>[
          NewsItem(
            id: 'demo_c_1',
            title: '【學術講座】智慧醫療與生成式 AI 臨床決策輔助專題演講',
            publishDate: daysAgo(0),
            summary: '邀請國內外臨床醫師與資料科學家分享生成式 AI 於病歷摘要與精準醫療的實務經驗。',
            category: '1',
            categoryName: '校園公告',
            author: '研究發展處',
            isImportant: true,
            views: 842,
            content: '''
<p>誠摯邀請全校師生參加本次智慧醫療專題講座！</p>
<p><b>活動資訊：</b></p>
<ul>
  <li>地點：國際學術研究大樓 B2 會議廳</li>
  <li>對象：全校師生、附設醫院同仁及對醫療 AI 有興趣者</li>
  <li>認證：全程參與可認列校園學術講座學習護照 2 小時</li>
</ul>
<p>現場並設有互動 Q&amp;A 與臨床系統展示攤位，歡迎踴躍報名參加。</p>
''',
            linkUrl: 'https://www.kmu.edu.tw',
          ),
          NewsItem(
            id: 'demo_c_2',
            title: '【圖資處通知】圖書館期中考週延長開館與自習席位預約說明',
            publishDate: daysAgo(1),
            summary: '因應期中評量期間，本館自習室與討論室將延長開放至晚間 23:00。',
            category: '1',
            categoryName: '校園公告',
            author: '圖書資訊處',
            views: 620,
            content: '''
<p>全校師生您好：</p>
<p>因應本學期期中評量週，圖書館自習區將延長服務時間至晚間 23:00，同時開放線上席位預約系統。</p>
<ul>
  <li>離席超過 30 分鐘請記得暫離刷卡，以保障全校同學使用權益。</li>
  <li>電子書與 PubMed、UpToDate 等校外連線資源全天候正常服務。</li>
</ul>
''',
          ),
          NewsItem(
            id: 'demo_c_3',
            title: '校園網路無線基地台例行維護公告（離峰時段）',
            publishDate: daysAgo(4),
            summary: '本週日凌晨 02:00–04:00 進行國研大樓與濟世大樓 Wi-Fi 韌體升級作業。',
            category: '1',
            categoryName: '校園公告',
            author: '圖書資訊處網路系統組',
            views: 315,
            content:
                '<p>圖資處預計於本週日凌晨 02:00 至 04:00 進行部分教學大樓 Wi-Fi AP 例行韌體更新，期間該區域無線網路將有約 10 分鐘短暫中斷，造成不便敬請見諒。</p>',
          ),
        ];
    }
  }

  /// 依 newsId 從全部分類查找離線示範新聞詳情
  static NewsItem demoNewsDetail(
    String newsId, {
    NewsItem? fallback,
    DateTime? now,
  }) {
    final allCategories = <String>['1', '2', '4'];
    for (final code in allCategories) {
      for (final item in demoNewsByCategory(code, now: now)) {
        if (item.id == newsId) {
          return item;
        }
      }
    }
    if (fallback != null) return fallback;
    return demoNewsByCategory('1', now: now).first;
  }

  static const List<IrsRealtimeTeacher> demoIrsTeachers = <IrsRealtimeTeacher>[
    IrsRealtimeTeacher(
      id: 'T001',
      name: '王建明',
      englishName: 'WANG, CHIEN-MING',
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
        IrsRealtimeTeacher(
          id: 'T002',
          name: '張家豪',
          englishName: 'CHANG, CHIA-HAO',
          seqno: '1004',
        ),
      ],
    ),
    IrsStudentClass(
      id: 'DEMO_CS101',
      name: '計算機概論',
      englishName: 'Introduction to Computer Science',
      teacherNo: 'T003',
      teacherName: '黃俊傑',
      seqno: '1005',
      classRoom: 'IR503',
      teacherList: <IrsRealtimeTeacher>[
        IrsRealtimeTeacher(
          id: 'T003',
          name: '黃俊傑',
          englishName: 'HUANG, CHUN-CHIEH',
          seqno: '1005',
        ),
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

    if (classId == 'DEMO_CS101') {
      return const IrsRealtimeQuestion(
        id: 'demo_live_cs_1',
        content: '【即時互動模擬】在二元搜尋法（Binary Search）中，已排序陣列長度為 N 時，其最差時間複雜度為何？',
        type: 2,
        secno: '1005',
        period: 120,
        options: <IrsRealtimeOption>[
          IrsRealtimeOption(key: '1', value: 'O(log N)'),
          IrsRealtimeOption(key: '2', value: 'O(N)'),
          IrsRealtimeOption(key: '3', value: 'O(N log N)'),
          IrsRealtimeOption(key: '4', value: 'O(1)'),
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

  static String _formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  static (String courseName, String teacherName, String teacherEn)
      _resolveDemoIrsCourseMeta(String courseId) {
    for (final c in demoIrsClasses) {
      if (c.id == courseId) {
        final t = c.teacherList.isNotEmpty ? c.teacherList.first : null;
        return (
          c.name,
          t?.name ?? c.teacherName ?? '授課教師',
          t?.englishName ?? 'Demo Instructor',
        );
      }
    }
    return ('Python 程式設計 (II)', '張家豪', 'CHANG, CHIA-HAO');
  }

  /// 離線示範用 IRS 歷史作答紀錄（使用與 IrsAnswerRecord 完全對齊的欄位及相對日期）
  static List<IrsAnswerRecord> demoIrsAnswerRecords(
    String courseId, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final (courseName, teacherName, teacherEn) =
        _resolveDemoIrsCourseMeta(courseId);

    return <IrsAnswerRecord>[
      IrsAnswerRecord(
        questionId: 'demo_${courseId}_rec_1',
        cono: courseId,
        courseName: courseName,
        questionType: '2',
        description: '隨堂單選測驗：資料結構與時間複雜度分析',
        ansTime: _formatDateTime(ref.subtract(const Duration(days: 2, hours: 3))),
        teafNam: teacherName,
        teafEnam: teacherEn,
        myAnswer: '1',
        stdAnswer: '1',
        myScore: 100,
        totalScore: 100,
        correct: true,
        hideAns: false,
        scoreDesc: '100/100',
        optionList: const <IrsSubOption>[
          IrsSubOption(optKey: '1', optVal: 'O(log N)', correct: true),
          IrsSubOption(optKey: '2', optVal: 'O(N)', correct: false),
          IrsSubOption(optKey: '3', optVal: 'O(N²)', correct: false),
          IrsSubOption(optKey: '4', optVal: 'O(2^N)', correct: false),
        ],
      ),
      IrsAnswerRecord(
        questionId: 'demo_${courseId}_rec_2',
        cono: courseId,
        courseName: courseName,
        questionType: '99',
        description: '隨堂綜合試卷（共 2 題）：網路安全與資料處理小考',
        ansTime: _formatDateTime(ref.subtract(const Duration(days: 7, hours: 1))),
        teafNam: teacherName,
        teafEnam: teacherEn,
        myScore: 100,
        totalScore: 100,
        correct: true,
        hideAns: false,
        scoreDesc: '100/100',
      ),
      IrsAnswerRecord(
        questionId: 'demo_${courseId}_rec_3',
        cono: courseId,
        courseName: courseName,
        questionType: '2',
        description: '課堂互動練習：演算法遞迴終止條件判斷',
        ansTime: _formatDateTime(ref.subtract(const Duration(days: 14, hours: 2))),
        teafNam: teacherName,
        teafEnam: teacherEn,
        myAnswer: '3',
        stdAnswer: '1',
        myScore: 0,
        totalScore: 100,
        correct: false,
        hideAns: false,
        scoreDesc: '0/100',
        optionList: const <IrsSubOption>[
          IrsSubOption(
            optKey: '1',
            optVal: '必須具備明確的基本情況（Base Case）',
            correct: true,
          ),
          IrsSubOption(optKey: '2', optVal: '只能使用全域變數控制', correct: false),
          IrsSubOption(optKey: '3', optVal: '不可傳遞參數給自身', correct: false),
          IrsSubOption(optKey: '4', optVal: '僅支援整數回傳型別', correct: false),
        ],
      ),
    ];
  }

  /// 離線示範用 IRS 歷史提問紀錄
  static List<IrsAnswerRecord> demoIrsAskRecords(
    String courseId, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final (courseName, teacherName, teacherEn) =
        _resolveDemoIrsCourseMeta(courseId);

    return <IrsAnswerRecord>[
      IrsAnswerRecord(
        pid: 'demo_${courseId}_ask_1',
        cono: courseId,
        courseName: courseName,
        teafNam: teacherName,
        teafEnam: teacherEn,
        askTime: _formatDateTime(ref.subtract(const Duration(days: 3, hours: 2))),
        askDesc: '老師請問期中實作專題可以使用外部開源套件嗎？',
        replyContent: '可以，請於報告中註明套件版本與引用來源，核心演算法仍須自行實作。',
        replied: true,
      ),
      IrsAnswerRecord(
        pid: 'demo_${courseId}_ask_2',
        cono: courseId,
        courseName: courseName,
        teafNam: teacherName,
        teafEnam: teacherEn,
        askTime: _formatDateTime(ref.subtract(const Duration(days: 10, hours: 4))),
        askDesc: '請問本週投影片範例程式碼會上傳到數位學習平台嗎？',
        replyContent: '課後已同步更新至 E-Learning 教材區，歡迎下載練習。',
        replied: true,
      ),
    ];
  }

  /// 離線示範用 IRS 試卷詳情（供 questionType == "99" 點擊展開詳情，不呼叫校方 API）
  static IrsExamDetail demoIrsExamDetail(IrsAnswerRecord record) {
    return IrsExamDetail(
      description: record.description ?? '隨堂綜合試卷（示範）',
      teacherno: 'T001',
      teafNam: record.teafNam ?? '授課教師',
      teafEnam: record.teafEnam,
      ansTime: record.ansTime ?? _formatDateTime(DateTime.now()),
      totalScore: record.totalScore > 0 ? record.totalScore : 100,
      myScore: record.myScore > 0 ? record.myScore : 100,
      hideAns: false,
      subquList: const <IrsSubQuestion>[
        IrsSubQuestion(
          questionId: 'demo_sub_1',
          questionType: 2,
          description: 'HTTPS 協定透過哪一層加密傳輸資料？',
          optionList: <IrsSubOption>[
            IrsSubOption(optKey: '1', optVal: 'TLS / SSL', correct: true),
            IrsSubOption(optKey: '2', optVal: 'ICMP', correct: false),
            IrsSubOption(optKey: '3', optVal: 'ARP', correct: false),
            IrsSubOption(optKey: '4', optVal: 'DNS', correct: false),
          ],
          stdAnswer: '1',
          myAnswer: '1',
          score: 50,
          correct: true,
          hideAns: false,
          scoreDesc: '50/50',
        ),
        IrsSubQuestion(
          questionId: 'demo_sub_2',
          questionType: 3,
          description: '下列哪些屬於安全的帳號保護措施？（多選）',
          optionList: <IrsSubOption>[
            IrsSubOption(optKey: '1', optVal: '啟用雙因素驗證 (2FA)', correct: true),
            IrsSubOption(optKey: '2', optVal: '不同服務使用獨立高強度密碼', correct: true),
            IrsSubOption(optKey: '3', optVal: '將密碼明文存於共用檔案', correct: false),
          ],
          stdAnswer: '1_2',
          myAnswer: '1_2',
          score: 50,
          correct: true,
          hideAns: false,
          scoreDesc: '50/50',
        ),
      ],
    );
  }

  /// 離線示範用行事曆事件（依月份動態產生，且當月必含「今天」事件，避免日/週/月檢視空白）
  static List<CalendarEvent> demoCalendarEvents(
    DateTime month, {
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    String fmt(int day) =>
        '${month.year}-${month.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    final ym = '${month.year}${month.month.toString().padLeft(2, '0')}';

    final events = <CalendarEvent>[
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

    // 當月若今天不在固定日期（5/12/18/24）上，補上「今日」校園活動，讓日檢視與今日點擊立即有內容
    const fixedDays = <int>{5, 12, 18, 24};
    if (month.year == refNow.year &&
        month.month == refNow.month &&
        !fixedDays.contains(refNow.day)) {
      events.add(
        CalendarEvent.fromApi(<String, dynamic>{
          'id': 'demo_${ym}_today',
          'title': '醫學資訊專題討論與學習輔導時段',
          'atype': '2',
          'atype_name': '演講',
          'start_time': '14:00',
          'end_time': '16:00',
          'all_day': false,
          'location': '國際學術研究大樓 IR503',
          'info': '本週醫學資訊實作專題交流與助教課後輔導，歡迎修課同學攜帶筆電參與討論。',
          'einfo': 'Medical Informatics seminar & TA office hours.',
          'dateFrom': fmt(refNow.day),
        }),
      );
    }

    return events;
  }
}
