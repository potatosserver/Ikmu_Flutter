// API 常數定義
// 注意：敏感資訊請從環境變數讀取，不得硬編碼於程式碼中

/// KMU API 基礎 URL
const String kKmuApiBaseUrl = 'https://mbms.kmu.edu.tw/appwsv3/';

/// MyKMU 入口網站 URL (密碼重設等)
const String kKmuMyPortalUrl = 'https://my.kmu.edu.tw/index.php';

/// 座位預約 API (僅校內網路可存取)
const String kKmuSeatApiBaseUrl = 'https://sbms.lib.kmu.edu.tw/booking/APPAPI/';

/// API 端點
class ApiEndpoints {
  ApiEndpoints._();
  
  // Auth - 對應 Python ikmu.py
  static const String verify = 'verify';
  static const String login = verify; // 別名
  static const String logout = 'logout';
  
  // 我的課表/成績 - 對應 Python
  static const String myClass = 'getMyClassList';
  static const String myClassDetail = 'getClassDetail';
  static const String myScoreSem = 'getMyAllSem';
  static const String myScoreHis = 'getMyScoreHistory';
  
  // 行事曆
  static const String calendar = 'getCalendarEvent';
  static const String calendarSearch = 'searchCalendarEvent';
  
  // 場地查詢
  static const String classroomCategory = 'getClassroomList';
  static const String classroomList = 'getClassroomList';
  static const String classroomDetail = 'getClassroomDetail';
  static const String classroomUsage = 'getClassroomUsage';
  static const String classroomUsageByDate = 'getClassroomUsageByDate';

  // 校園資訊
  static const String newsList = 'getNewsList';
  static const String newsDetail = 'getNewsDetail';
  static const String poiList = 'getMapPoi';
  static const String gallery = 'getGallery';

  // 新增 API
  static const String appLayout = 'getAppLayout';
  static const String layoutUrl = 'getLayoutUrl';
  static const String securityData = 'getSecurityData';
  static const String beaconInfo = 'getBeaconList';
  static const String checkToken = 'checkToken';
  static const String questionnaire = 'getValidQuestionnaire';
  static const String enews = 'getEnews';
  static const String enewsList = 'getEnewsList';
  static const String goodSoftware = 'getGoodSoftware';
  static const String sysVersion = 'getSysVersion';

  // IRS 學生端端點
  static const String irsStudentClass = 'irs/stu/class';
  static const String irsStudentQaList = 'irs/stu/qaList';
  static const String irsStudentAskList = 'irs/stu/askList';
  static const String irsStudentExamDetail = 'irs/stu/examDetail';

  // IRS 即時答題端點 (選課程/選老師/答題) - 對應官方 strings.xml
  static const String irsCurrent = 'irsCurrent'; // URL_IRS_CURRENT: 取得當前狀態 (status, secno, endTime)
  static const String irsPaperFill = 'irsPaperFill'; // URL_IRS_PAPERFILL: 多題連答
  static const String irsCurrentClass = 'irsCurrentClass'; // URL_IRS_CURRENT_CLASS: 學生當下課程列表 (含 teacherList) + /{userId}
  static const String irsCurrentTeacherClass = 'irsCurrentTeacherClass'; // URL_IRS_CURRENT_TEACHER_CLASS: 教師當下課程列表 + /{userId}
  static const String irsStuCurrentQu = 'irs/stu/currentQu'; // URL_IRS_STU_CURRENT_QU: 取得當前題目
  static const String irsStuApplogin = 'irs/stu/applogin'; // URL_IRS_STU_APPLOGIN: IRS 學生登入
  static const String irsMqttSend = 'mqttSend'; // URL_IRS_MQTTSEND: HTTP POST 轉發 MQTT
  static const String irsStuAbnormal = 'irs/stu/abnormal'; // URL_IRS_STU_ABNORMAL: 學生端異常/逾時/離開回報
}

/// 3DES 加密金鑰（配合校方舊後端相容協定常數，實際傳輸由 HTTPS/TLS 保護；支援 `--dart-define=KMU_DES_KEY=...` 覆寫）
const String kDesKey = String.fromEnvironment(
  'KMU_DES_KEY',
  defaultValue: 'KMU2readPerlJava20110705',
);

/// akfw 常數（配合校方舊後端相容協定常數，支援 `--dart-define=KMU_AKFW=...` 覆寫）
const String kAkfw = String.fromEnvironment(
  'KMU_AKFW',
  defaultValue: 'wCNDaoyYPRFU0Vg5EMNqcEvXKtRc4s33',
);

/// 應用常數
class AppConstants {
  AppConstants._();
  
  static const String appName = 'Ikmu Plus';
  static const String appNameEn = 'Ikmu Plus';
  static const String packageName = 'com.kmu.ikmu_flutter';
  static const String version = '1.0.0';
  static const int buildNumber = 1;
  
  // 快取 TTL (毫秒)
  static const int cacheTtlShort = 5 * 60 * 1000;      // 5 分鐘
  static const int cacheTtlMedium = 30 * 60 * 1000;    // 30 分鐘
  static const int cacheTtlLong = 60 * 60 * 1000;      // 1 小時
  static const int cacheTtlDay = 24 * 60 * 60 * 1000;  // 1 天
  static const int cacheTtlWeek = 7 * 24 * 60 * 60 * 1000; // 1 週
  static const int cacheTtlMonth = 30 * 24 * 60 * 60 * 1000; // 1 個月 (30 天)
}

/// 快取 Box 名稱
enum CacheBoxes {
  auth,
  calendar,
  classroom,
  courses,
  campusInfo,
  settings,
  generic,
}

/// 快取 TTL 分類
enum CacheTTL {
  auth(AppConstants.cacheTtlLong),           // 1 小時
  calendar(AppConstants.cacheTtlDay),        // 1 天
  classroom(AppConstants.cacheTtlMedium),    // 30 分鐘
  courses(AppConstants.cacheTtlMonth),       // 1 個月 (30 天)
  campusInfo(AppConstants.cacheTtlMedium),   // 30 分鐘
  settings(AppConstants.cacheTtlDay),        // 1 天
  generic(AppConstants.cacheTtlMedium);      // 30 分鐘

  const CacheTTL(this.milliseconds);

  final int milliseconds;
}