// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Ikmu Plus';

  @override
  String get appSubtitle => '高雄醫學大學行動查詢系統';

  @override
  String get navHome => '首頁';

  @override
  String get navCalendar => '行事曆';

  @override
  String get navSchedule => '課表';

  @override
  String get navIrs => 'IRS 答題';

  @override
  String get navSettings => '設定';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確認';

  @override
  String get commonClose => '關閉';

  @override
  String get commonDone => '完成';

  @override
  String get commonContinue => '繼續';

  @override
  String get commonRetry => '重試';

  @override
  String get commonRefresh => '重新整理';

  @override
  String get commonLater => '稍後再說';

  @override
  String get commonOpenSettings => '前往設定';

  @override
  String homeWelcomeBack(String name) {
    return '歡迎回來，$name';
  }

  @override
  String homeStudentId(String id) {
    return '學號：$id';
  }

  @override
  String get homeWeatherTitle => '高雄天氣';

  @override
  String get homeWeatherLocation => '高雄市三民區 · 高醫校區';

  @override
  String get homeWeatherHumidity => '濕度';

  @override
  String get homeWeatherWind => '風速';

  @override
  String get homeWeatherFeelsLike => '體感';

  @override
  String get homeQuickActions => '快速功能';

  @override
  String get homeActionCalendar => '行事曆';

  @override
  String get homeActionClassroom => '場地查詢';

  @override
  String get homeActionLinks => '常用網站';

  @override
  String get homeActionSchedule => '我的課表';

  @override
  String get homeActionIrs => 'IRS 答題';

  @override
  String get homeActionNews => '最新消息';

  @override
  String get homeActionMail => '校園信箱';

  @override
  String get homeActionSettings => '系統設定';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsGroupAppearance => '外觀與語言';

  @override
  String get settingsGroupGeneral => '參數設定';

  @override
  String get settingsGroupRemindersAndPerms => '提醒與權限';

  @override
  String get settingsAboutApp => '關於 Ikmu Plus';

  @override
  String get settingsIrsBgOffShort => '未啟用';

  @override
  String get settingsIrsBgEmptyShort => '尚未選課';

  @override
  String settingsIrsBgCountShort(int count) {
    return '監聽 $count 門';
  }

  @override
  String settingsClearCacheCountShort(int count) {
    return '$count 筆';
  }

  @override
  String get settingsClearCacheEmptyShort => '無快取';

  @override
  String get settingsTheme => '主題模式';

  @override
  String get settingsThemeSystem => '系統預設';

  @override
  String get settingsThemeLight => '淺色模式';

  @override
  String get settingsThemeDark => '深色模式';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystem => '系統預設';

  @override
  String get settingsLanguageZh => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsGroupIrs => 'IRS 與通知';

  @override
  String get settingsIrsSmartRecommend => '依課表智慧推薦課程';

  @override
  String get settingsIrsSmartRecommendDesc => '進入 IRS 分頁時，依手機時間與課表推薦正在上課的課程';

  @override
  String get settingsIrsBgDetect => '背景自動偵測題目';

  @override
  String get settingsIrsBgDetectOff => '指定特定課程於背景偵測新題目並發送通知';

  @override
  String get settingsIrsBgDetectEmpty => '已開啟 · 尚未選擇監聽課程';

  @override
  String settingsIrsBgDetectCount(int count) {
    return '已開啟 · 監聽 $count 門課程';
  }

  @override
  String get settingsPermissions => '權限管理';

  @override
  String get settingsPermissionsDesc => '設定通知權限與電池優化豁免';

  @override
  String get settingsGroupAccount => '帳號';

  @override
  String get settingsProfile => '個人資料';

  @override
  String get settingsResetPassword => '修改密碼';

  @override
  String get settingsResetPasswordDesc => '寄送密碼重設通知信至備用信箱';

  @override
  String get settingsLogout => '登出';

  @override
  String get settingsLogoutConfirmTitle => '確認登出';

  @override
  String get settingsLogoutConfirmBody =>
      '確定要登出目前帳號嗎？此操作也會一併清除本機課表快取、桌面課表小工具與 IRS 背景監控課程。';

  @override
  String get settingsGroupStorage => '資料與儲存';

  @override
  String get settingsClearCache => '清除快取';

  @override
  String get settingsClearCacheCalculating => '計算中...';

  @override
  String settingsClearCacheCount(int count) {
    return '目前快取 $count 筆資料';
  }

  @override
  String get settingsClearCacheEmpty => '目前沒有快取資料';

  @override
  String get settingsClearCacheConfirmTitle => '清除快取';

  @override
  String get settingsClearCacheConfirmBody =>
      '確定要清除所有離線快取（課表、行事曆、最新消息、校園信箱等）嗎？這不會影響您的登入狀態與偏好設定。';

  @override
  String get settingsClearCacheDone => '已清除所有快取資料';

  @override
  String get settingsGroupAbout => '關於';

  @override
  String get settingsVersion => '版本資訊';

  @override
  String get settingsPrivacy => '隱私權政策';

  @override
  String get settingsTerms => '服務條款';

  @override
  String get resetPwConfirmTitle => '確認重設密碼';

  @override
  String resetPwConfirmHeadline(String userId) {
    return '確定要為帳號「$userId」送出密碼重設請求嗎？';
  }

  @override
  String get resetPwConfirmBody =>
      '系統將立即寄出一封密碼重設通知信至您於 MyKMU 註冊的備用校外電子郵件信箱（有效時間為一小時）。';

  @override
  String get resetPwConfirmAction => '確認重設';

  @override
  String get resetPwSentTitle => '已送出重設通知信';

  @override
  String get resetPwSentHeadline => '已成功送出通知信！';

  @override
  String get resetPwSentBody => '請至您的備用校外電子郵件信箱收信，並依信中指示完成密碼重設（有效時間為一小時）。';

  @override
  String get permGrantButton => '授予權限';

  @override
  String get permSkipButton => '暫時略過';

  @override
  String get permGrantedLabel => '已完成授權';

  @override
  String get permSkippedLabel => '已暫時略過';

  @override
  String get permGrantNow => '改為立即授權';

  @override
  String get permNotifTitle => '開啟通知權限';

  @override
  String get permNotifDesc =>
      '當您選擇的課程在背景偵測到老師發佈新的 IRS 題目時，立即跳出通知提醒，點擊即可直達答題頁面。';

  @override
  String get permBatteryTitle => '允許背景執行（忽略電池優化）';

  @override
  String get permBatteryDesc =>
      '為避免系統在待機或背景時中斷 IRS 即時題目偵測，建議將 i高醫 加入電池優化白名單，確保不錯過任何課堂作答。';

  @override
  String get permSkipNotifTitle => '確定要略過通知權限嗎？';

  @override
  String get permSkipNotifDesc =>
      '略過後，背景偵測到 IRS 新題目時將無法跳出通知提醒作答。您隨時可以在「設定 ＞ 權限管理」重新開啟。';

  @override
  String get permSkipBatteryTitle => '確定要略過電池優化豁免嗎？';

  @override
  String get permSkipBatteryDesc =>
      '略過後，系統可能在手機休眠或切換到背景時中斷 IRS 自動偵測連線。您隨時可以在「設定 ＞ 權限管理」重新開啟。';

  @override
  String get permSkipConfirm => '仍要略過';

  @override
  String get irsBgPageTitle => 'IRS 背景自動偵測';

  @override
  String get irsBgPermsReady => '背景偵測權限皆已就緒';

  @override
  String get irsBgPermsNeeded => '需要授權以確保背景提醒穩定';

  @override
  String get irsBgViewPerms => '檢視權限';

  @override
  String get irsBgSetupPerms => '前往授權';

  @override
  String get irsBgPermNotif => '通知權限';

  @override
  String get irsBgPermBattery => '電池優化豁免';

  @override
  String get irsBgStatusGranted => '已授權';

  @override
  String get irsBgStatusDenied => '未授權';

  @override
  String get irsBgMasterSwitch => '啟用背景自動偵測';

  @override
  String irsBgSelectCoursesHeader(int count) {
    return '選擇自動偵測課程（已選 $count 門）';
  }

  @override
  String get irsBgClearAll => '全部取消';

  @override
  String get irsBgEmptyTitle => '目前沒有可選的 IRS 課程';

  @override
  String get irsBgEmptyDesc => '請確認已以正式帳號登入並點右上角重新整理';

  @override
  String irsBgTeacherPrefix(String name) {
    return '授課老師：$name';
  }

  @override
  String get irsBgFooterHint =>
      '提示：僅於所選課程「上課前 5 分鐘至下課後 5 分鐘」自動啟動監控與前景服務，非上課時間自動待命並過濾歷史舊題目；新題目出現時點擊通知即可直達答題頁面。';

  @override
  String irsBgActiveCount(int active, int total) {
    return '監控中 · $active 門上課中課程（已選 $total 門）';
  }

  @override
  String irsBgStandbyCount(int total) {
    return '待命中 · 將於上課前 5 分鐘自動啟動（已選 $total 門）';
  }

  @override
  String get loginAccountLabel => '學號 / 職號';

  @override
  String get loginAccountRequired => '請輸入學號或職號';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginPasswordRequired => '請輸入密碼';

  @override
  String get loginRememberMe => '記住我';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get loginSignIn => '登入';

  @override
  String get scheduleTitle => '我的課表';

  @override
  String get scheduleEmptyTitle => '目前沒有課表資料';

  @override
  String get scheduleEmptyDesc => '請重新整理或切換學期';

  @override
  String get scheduleLoadFailed => '載入課表失敗';

  @override
  String get scheduleDayMon => '週一';

  @override
  String get scheduleDayTue => '週二';

  @override
  String get scheduleDayWed => '週三';

  @override
  String get scheduleDayThu => '週四';

  @override
  String get scheduleDayFri => '週五';

  @override
  String get scheduleDaySat => '週六';

  @override
  String get scheduleDaySun => '週日';

  @override
  String get schedulePeriodCol => '節次';

  @override
  String get scheduleSwitchSemester => '切換學期';

  @override
  String get scheduleExportImage => '匯出課表圖片';

  @override
  String get scheduleExportSuccess => '課表圖片已儲存至相簿';

  @override
  String get scheduleExportFailed => '匯出課表圖片失敗';

  @override
  String get calendarTitle => '行事曆';

  @override
  String get calendarToday => '今天';

  @override
  String get calendarMonth => '月';

  @override
  String get calendarWeek => '週';

  @override
  String get calendarDay => '日';

  @override
  String get calendarNoEvents => '這天沒有活動';

  @override
  String get calendarAddEventTodo => '新增事件功能開發中';

  @override
  String get profileNameLabel => '姓名';

  @override
  String get profileIdLabel => '學號';

  @override
  String get profileRoleLabel => '身分';

  @override
  String get profileStudentRole => '學生';

  @override
  String get classroomTitle => '場地查詢';

  @override
  String get classroomSearchHint => '搜尋場地名稱、代號、建築...';

  @override
  String get classroomAll => '全部';

  @override
  String get classroomListView => '列表檢視';

  @override
  String get classroomGridView => '網格檢視';

  @override
  String classroomCount(int count) {
    return '共 $count 個場地';
  }

  @override
  String get classroomEmptyTitle => '找不到符合的場地';

  @override
  String get irsTitle => 'IRS 答題系統';

  @override
  String get irsRealtimeSettings => '即時答題設定';

  @override
  String get irsSelectCourse => '選擇課程';

  @override
  String get irsSelectTeacher => '選擇老師';

  @override
  String get irsRealtimeQuiz => '即時答題';

  @override
  String get irsSelectPrompt => '請先選擇課程與老師';

  @override
  String get irsQuestionnaireList => '問卷列表';

  @override
  String get irsNoQuestionnaires => '目前無可用問卷';

  @override
  String get irsPullToRefresh => '請稍後再試或下拉重新整理';

  @override
  String get irsHistoryTooltip => '歷史記錄';

  @override
  String get irsAutoDetectTooltip => '背景自動偵測設定';

  @override
  String get irsHistoryTitle => 'IRS 作答/提問記錄';

  @override
  String get irsHistoryAnswerTab => '作答記錄';

  @override
  String get irsHistoryAskTab => '提問記錄';

  @override
  String get irsConnected => '已連線';

  @override
  String get irsSubscribed => '已訂閱';

  @override
  String get irsDisconnected => '未連線';

  @override
  String get irsConnecting => '連線中...';

  @override
  String get irsSmartRecommendTitle => '正在上課';

  @override
  String get irsSmartRecommendAction => '快速選取';

  @override
  String get irsSmartRecommendBanner => '依目前時間與課表推薦（點擊快速選取）';

  @override
  String get irsManualConnect => '手動連線';

  @override
  String get irsWaitingQuestion => '等待老師發題...';

  @override
  String get irsUnscored => '不計分';

  @override
  String get irsHistoryRecordTitle => 'IRS 作答記錄';

  @override
  String irsHistoryCount(int count) {
    return '共 $count 筆記錄';
  }

  @override
  String get irsHistoryNoAnswers => '目前無作答記錄';

  @override
  String get irsHistoryNoAsks => '目前無提問記錄';

  @override
  String irsPaperFillTitle(int count) {
    return '多題連答（共 $count 題）';
  }

  @override
  String irsPaperFillTitleMax(int count) {
    return '多題連答（最多 $count 題）';
  }

  @override
  String irsPaperFillAutoSubmitRemaining(int seconds) {
    return '剩餘 $seconds 秒自動送出';
  }

  @override
  String irsPaperFillInputHint(int index) {
    return '輸入第 $index 題答案';
  }

  @override
  String irsPaperFillInputLabel(int index) {
    return '第 $index 題答案';
  }

  @override
  String get irsPaperFillAddQuestion => '新增題目';

  @override
  String get irsPaperFillRemoveQuestion => '減少一題';

  @override
  String get irsPaperFillSubmitting => '送出中...';

  @override
  String get irsPaperFillSubmitAuto => '送出連答（倒數結束自動送出）';

  @override
  String get irsPaperFillSubmit => '送出連答';

  @override
  String get irsPaperFillConfirmTitle => '確定送出多題連答？';

  @override
  String irsPaperFillConfirmBody(int total, int filled) {
    return '共 $total 題（已填寫 $filled 題），送出後將無法修改。';
  }

  @override
  String get irsPaperFillConfirmSubmit => '確定送出';

  @override
  String get irsPaperFillTimeoutTitle => '多題連答時間到了';

  @override
  String get irsPaperFillTimeoutBody => '系統已自動送出您的連答答案。';

  @override
  String get irsPaperFillSubmitSuccess => '連答答案已送出';

  @override
  String get irsPaperFillSubmitFailed => '連答送出失敗，請重試';

  @override
  String get autoLoginSigningIn => '正在使用已記住的帳號自動登入...';

  @override
  String get autoLoginChecking => '正在檢查登入狀態...';

  @override
  String get classReminderTitle => '上課提醒設定';

  @override
  String get classReminderGroupTitle => '課前與上課中提醒';

  @override
  String get classReminderUnifiedHint =>
      '上課中狀態會與 IRS 背景監控自動整合於同一則常駐通知，不會在通知列重複跳出多則常駐通知。';

  @override
  String get classReminderCountdownTitle => '課前倒數提示（幾分鐘後上課）';

  @override
  String get classReminderCountdownDesc => '上課前 30 分鐘起在通知列顯示距離上課還有幾分鐘與教室資訊';

  @override
  String get classReminderTenMinTitle => '課前 10 分鐘上課提醒';

  @override
  String get classReminderTenMinDesc => '上課前 10 分鐘發送高優先級提醒通知，避免忘記上課';

  @override
  String get classReminderInClassTitle => '上課中狀態顯示';

  @override
  String get classReminderInClassDesc => '上課期間在通知列顯示目前課程與教室，若已開啟 IRS 監控將自動整合';

  @override
  String get settingsClassReminders => '上課提醒';

  @override
  String settingsClassRemindersSummary(int count) {
    return '已啟用 $count 項提醒';
  }

  @override
  String get settingsClassRemindersOff => '未啟用';

  @override
  String get setupWizardTitle => '初始設定引導';

  @override
  String get setupWizardSkip => '略過';

  @override
  String get setupWizardBack => '上一步';

  @override
  String get setupWizardNext => '下一步';

  @override
  String get setupWizardFinish => '完成並開始使用';

  @override
  String setupWizardStepOf(int current, int total) {
    return '步驟 $current / $total';
  }

  @override
  String get setupStepPermTitle => '授權通知與背景權限';

  @override
  String get setupStepPermSubtitle => '為確保上課提醒與 IRS 即時題目通知能準時送達，建議先開啟以下權限。';

  @override
  String get setupPermGranted => '已授權';

  @override
  String get setupPermAllow => '前往授權';

  @override
  String get setupPermOptionalNote => '你也可以先略過，日後隨時都能在「設定 → 系統權限」中調整。';

  @override
  String get setupStepReminderTitle => '選擇上課提醒方式';

  @override
  String get setupStepReminderSubtitle =>
      '依照你的課表自動排程提醒，所有項目之後皆可在「設定 → 上課提醒」修改。';

  @override
  String get setupStepIrsTitle => 'IRS 背景自動監控';

  @override
  String get setupStepIrsSubtitle => '僅於所選課程的上課時段自動監聽老師發題並通知你，下課後自動停止。';

  @override
  String get setupStepIrsToggleDesc => '上課時段自動背景連線監聽 IRS 新題目';

  @override
  String get setupStepIrsSelectCourses => '選擇要監控的課程';

  @override
  String get setupStepIrsNoCourses =>
      '目前尚未取得 IRS 課程清單，你仍可先完成設定，之後隨時在「設定 → 背景自動偵測」中新增課程。';

  @override
  String get setupSelectAll => '全選';

  @override
  String get irsBgSearchHint => '搜尋課程名稱或授課老師...';

  @override
  String get pressBackAgainToExit => '再按一次返回鍵離開 Ikmu Plus';

  @override
  String get welcomeTitle => '歡迎使用 Ikmu Plus';

  @override
  String get welcomeMessage => '專為高雄醫學大學師生打造的行動校園助手，整合個人課表、上課提醒與 IRS 即時答題監控。';

  @override
  String get welcomeFeatureSchedule => '個人課表';

  @override
  String get welcomeFeatureReminder => '上課提醒';

  @override
  String get welcomeFeatureIrs => 'IRS 即時監控';

  @override
  String get welcomeGetStarted => '開始使用';

  @override
  String get settingsGroupReset => '重設 App';

  @override
  String get settingsViewWelcome => '查看歡迎頁面';

  @override
  String get settingsClearAllData => '清除所有應用程式資料';

  @override
  String get settingsClearAllDataDesc => '此操作將清除所有應用程式資料和設定，將應用程式還原至初始狀態。';

  @override
  String get settingsClearAllConfirmTitle => '清除所有應用程式資料？';

  @override
  String get settingsClearAllConfirmBody =>
      '這將會登出帳號並清除已儲存的帳密、課表快取、IRS 監控課程、上課提醒與所有偏好設定，將 App 還原至初始狀態。此操作無法復原。';

  @override
  String get settingsClearAllConfirmAction => '確定清除';

  @override
  String get settingsCheckUpdates => '檢查更新';

  @override
  String get settingsOpenGooglePlay => '前往 Google Play 商店';

  @override
  String get updateChecking => '正在檢查更新...';

  @override
  String get updateAlreadyLatest => '目前已是最新版本';

  @override
  String get updateCheckFailed => '檢查更新失敗';

  @override
  String get updateAvailableTitle => '發現新版本';

  @override
  String get updateNewVersionLabel => '最新版本';

  @override
  String get updateReleaseDetailsFallback => '已有新版本可供下載，請前往 GitHub 查看更新內容。';

  @override
  String get updateOpenGithub => '前往 GitHub';

  @override
  String get mailTitle => '高醫校園信箱';

  @override
  String get mailFoldersTooltip => '資料夾';

  @override
  String mailSearchHint(String folder) {
    return '在「$folder」中搜尋郵件';
  }

  @override
  String get mailFolderInbox => '收件匣';

  @override
  String get mailFolderStarred => '已加星號';

  @override
  String get mailFolderSent => '寄件備份';

  @override
  String get mailFolderDrafts => '草稿';

  @override
  String get mailFolderJunk => '垃圾郵件';

  @override
  String get mailFolderTrash => '垃圾桶';

  @override
  String get mailFilterAll => '全部';

  @override
  String get mailFilterUnread => '未讀';

  @override
  String get mailFilterStarred => '星號';

  @override
  String get mailFilterAttachments => '有附件';

  @override
  String get mailComposeAction => '撰寫';

  @override
  String get mailComposeTitle => '撰寫郵件';

  @override
  String get mailSendAction => '傳送';

  @override
  String get mailAttachFile => '附加檔案';

  @override
  String get mailFromLabel => '寄件者';

  @override
  String get mailToLabel => '收件者';

  @override
  String get mailCcLabel => '副本';

  @override
  String get mailBccLabel => '密件副本';

  @override
  String get mailDateLabel => '日期';

  @override
  String get mailSubjectHint => '主旨';

  @override
  String get mailBodyHint => '撰寫郵件內容...';

  @override
  String get mailNoSubject => '(無主旨)';

  @override
  String get mailYesterday => '昨天';

  @override
  String get mailEmptyFolder => '這個資料夾目前沒有郵件';

  @override
  String get mailLoadMore => '載入更多郵件';

  @override
  String get mailConnectFailedTitle => '無法連線至高醫信箱';

  @override
  String get mailRecipientRequired => '請至少輸入一位收件者';

  @override
  String get mailSentSuccess => '郵件已寄出';

  @override
  String get mailSendFailed => '郵件寄送失敗';

  @override
  String get mailDeleted => '已刪除郵件';

  @override
  String get mailMarkRead => '標記為已讀';

  @override
  String get mailMarkUnread => '標記為未讀';

  @override
  String get mailDeleteAction => '刪除';

  @override
  String get mailReplyAction => '回覆';

  @override
  String get mailReplyAllAction => '全部回覆';

  @override
  String get mailForwardAction => '轉寄';

  @override
  String get mailViewHtml => '檢視 HTML 格式';

  @override
  String get mailViewPlainText => '檢視純文字';

  @override
  String get mailAttachmentsLabel => '附件';

  @override
  String get mailDownloadAttachment => '下載附件';

  @override
  String get mailAttachmentSaved => '附件已儲存';

  @override
  String get mailAttachmentUnavailable => '此附件暫時無法下載';

  @override
  String get mailShowQuoted => '顯示引用內容';

  @override
  String get mailHideQuoted => '隱藏引用內容';

  @override
  String get mailDiscardDraftTitle => '尚未寄出郵件';

  @override
  String get mailDiscardDraftBody => '是否要將目前編輯中的郵件儲存為草稿？';

  @override
  String get mailDiscardAction => '捨棄';

  @override
  String get mailSaveDraftAction => '儲存草稿';

  @override
  String get mailDraftSaved => '已儲存至草稿';

  @override
  String get mailSettingsTitle => '信箱帳號設定';

  @override
  String get mailSettingsHint =>
      '預設使用高醫登入帳密（學生為 u學號@kmu.edu.tw），伺服器為 imap.kmu.edu.tw (993) 與 smtp.kmu.edu.tw (465)。若您為教職員或另設信箱密碼，可在此手動修改。';

  @override
  String get mailAddressLabel => '電子郵件地址';

  @override
  String get mailServerAdvanced => '進階伺服器設定（IMAP / SMTP）';

  @override
  String get mailTestConnection => '測試連線';

  @override
  String get mailSaveAndConnect => '儲存並連線';

  @override
  String get mailResetDefault => '還原預設';

  @override
  String get mailSettingsIncomplete => '請完整填寫電子郵件與密碼';

  @override
  String get mailTestSuccess => 'IMAP 與 SMTP 伺服器連線測試成功';

  @override
  String get mailTestFailed => '連線測試失敗';
}
