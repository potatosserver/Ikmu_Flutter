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
  String get homeActionLinks => '常用網站';

  @override
  String get homeActionNews => '最新消息';

  @override
  String get homeActionMail => '校園信箱';

  @override
  String get homeActionSettings => '系統設定';

  @override
  String get settingsGroupAppearance => '外觀與語言';

  @override
  String get settingsGroupGeneral => '參數設定';

  @override
  String get settingsGroupRemindersAndPerms => '提醒與權限';

  @override
  String get settingsAboutApp => '關於 Ikmu Plus';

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
      '確定要登出目前帳號嗎？此操作也會一併清除本機課表快取、桌面課表小工具與 IRS 背景自動偵測課程。';

  @override
  String get settingsGroupStorage => '資料與儲存';

  @override
  String get settingsClearCache => '清除快取';

  @override
  String get settingsClearCacheCalculating => '計算中…';

  @override
  String settingsClearCacheCount(int count) {
    return '目前快取 $count 筆資料';
  }

  @override
  String get settingsClearCacheEmpty => '目前沒有快取資料';

  @override
  String get settingsClearCacheConfirmBody =>
      '確定要清除課表、行事曆、最新消息與校園信箱等離線快取嗎？這不會影響你的登入狀態與偏好設定。';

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
      '系統將立即寄出一封有效期限為一小時的密碼重設通知信，至你於 MyKMU 註冊的備用校外電子郵件信箱。';

  @override
  String get resetPwConfirmAction => '確認重設';

  @override
  String get resetPwSentTitle => '已送出重設通知信';

  @override
  String get resetPwSentHeadline => '已成功送出通知信！';

  @override
  String get resetPwSentBody => '請至你的備用校外電子郵件信箱收信，並於一小時內依信中指示完成密碼重設。';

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
      '當你選擇的課程在背景偵測到老師發佈新的 IRS 題目時，立即跳出通知提醒，點擊即可直達答題頁面。';

  @override
  String get permBatteryTitle => '允許背景執行';

  @override
  String get permBatteryDesc =>
      '為避免系統在待機或背景時中斷 IRS 即時題目偵測，建議將 Ikmu Plus 加入電池優化白名單，確保不錯過任何課堂作答。';

  @override
  String get permSkipNotifTitle => '確定要略過通知權限嗎？';

  @override
  String get permSkipNotifDesc =>
      '略過後，背景偵測到 IRS 新題目時將無法跳出通知提醒作答。你隨時可以在「設定 → 系統權限」重新開啟。';

  @override
  String get permSkipBatteryTitle => '確定要略過電池優化豁免嗎？';

  @override
  String get permSkipBatteryDesc =>
      '略過後，系統可能在手機休眠或切換到背景時中斷 IRS 自動偵測連線。你隨時可以在「設定 → 系統權限」重新開啟。';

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
    return '選擇自動偵測課程 · 已選 $count 門';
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
    return '監控中 · $active 門上課中 · 已選 $total 門';
  }

  @override
  String irsBgStandbyCount(int total) {
    return '待命中 · 上課前 5 分鐘自動啟動 · 已選 $total 門';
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
  String get classroomAll => '全部';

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
  String get irsHistoryTooltip => '歷史紀錄';

  @override
  String get irsAutoDetectTooltip => '背景自動偵測設定';

  @override
  String get irsHistoryTitle => 'IRS 作答/提問紀錄';

  @override
  String get irsHistoryAnswerTab => '作答紀錄';

  @override
  String get irsHistoryAskTab => '提問紀錄';

  @override
  String get irsConnected => '已連線';

  @override
  String get irsSubscribed => '已訂閱';

  @override
  String get irsDisconnected => '未連線';

  @override
  String get irsConnecting => '連線中…';

  @override
  String get irsSmartRecommendTitle => '正在上課';

  @override
  String get irsSmartRecommendAction => '快速選取';

  @override
  String get irsSmartRecommendBanner => '依目前時間與課表推薦，點擊快速選取';

  @override
  String get irsManualConnect => '手動連線';

  @override
  String get irsWaitingQuestion => '等待老師發題…';

  @override
  String get irsUnscored => '不計分';

  @override
  String get irsHistoryRecordTitle => 'IRS 作答紀錄';

  @override
  String irsHistoryCount(int count) {
    return '共 $count 筆紀錄';
  }

  @override
  String get irsHistoryNoAnswers => '目前無作答紀錄';

  @override
  String get irsHistoryNoAsks => '目前無提問紀錄';

  @override
  String irsPaperFillTitle(int count) {
    return '多題連答 · 共 $count 題';
  }

  @override
  String irsPaperFillTitleMax(int count) {
    return '多題連答 · 最多 $count 題';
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
  String get irsPaperFillSubmitAuto => '送出連答（逾時將自動送出）';

  @override
  String get irsPaperFillSubmit => '送出連答';

  @override
  String get irsPaperFillConfirmTitle => '確定送出多題連答？';

  @override
  String irsPaperFillConfirmBody(int total, int filled) {
    return '共 $total 題，已填寫 $filled 題，送出後將無法修改。';
  }

  @override
  String get irsPaperFillConfirmSubmit => '確定送出';

  @override
  String get irsPaperFillTimeoutTitle => '多題連答時間到了';

  @override
  String get irsPaperFillTimeoutBody => '系統已自動送出你的連答答案。';

  @override
  String get irsPaperFillSubmitSuccess => '連答答案已送出';

  @override
  String get irsPaperFillSubmitFailed => '連答送出失敗，請重試';

  @override
  String get autoLoginSigningIn => '正在使用已記住的帳號自動登入…';

  @override
  String get autoLoginChecking => '正在檢查登入狀態…';

  @override
  String get classReminderTitle => '上課提醒設定';

  @override
  String get classReminderGroupTitle => '課前與上課中提醒';

  @override
  String get classReminderUnifiedHint =>
      '上課中狀態會與 IRS 背景自動偵測自動整合於同一則常駐通知，不會在通知列重複跳出多則常駐通知。';

  @override
  String get classReminderCountdownTitle => '課前倒數提示';

  @override
  String get classReminderCountdownDesc => '上課前 30 分鐘起在通知列顯示距離上課還有幾分鐘與教室資訊';

  @override
  String get classReminderTenMinTitle => '課前 10 分鐘上課提醒';

  @override
  String get classReminderTenMinDesc => '上課前 10 分鐘發送高優先權提醒通知，避免忘記上課';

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
  String get setupPermOptionalNote => '你也可以先略過，日後隨時都能在「設定 → 系統權限」中調整。';

  @override
  String get setupStepReminderTitle => '選擇上課提醒方式';

  @override
  String get setupStepReminderSubtitle =>
      '依照你的課表自動排程提醒，所有項目之後皆可在「設定 → 上課提醒」修改。';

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
  String get irsBgSearchHint => '搜尋課程名稱或授課老師…';

  @override
  String get pressBackAgainToExit => '再按一次返回鍵離開 Ikmu Plus';

  @override
  String get welcomeTitle => '歡迎使用 Ikmu Plus';

  @override
  String get welcomeMessage => '專為高雄醫學大學師生打造的行動校園助手，整合個人課表、上課提醒與 IRS 即時答題監控。';

  @override
  String get welcomeFeatureSchedule => '個人課表';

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
  String get updateChecking => '正在檢查更新…';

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
  String get mailBodyHint => '撰寫郵件內容…';

  @override
  String get mailNoSubject => '（無主旨）';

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
      '預設使用高醫登入帳密，學生帳號格式為 u學號@kmu.edu.tw；若你為教職員或另設信箱密碼，可在此手動修改。';

  @override
  String get mailAddressLabel => '電子郵件地址';

  @override
  String get mailServerAdvanced => '進階伺服器設定';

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

  @override
  String get irsHistoryNoQuestionsYet => '該課程尚無提問紀錄';

  @override
  String get irsHistorySelectCourseHint => '選擇課程後會顯示作答紀錄';

  @override
  String get irsBgSelectAll => '全選';

  @override
  String get irsAskTitle => '提問老師';

  @override
  String get irsAskHint => '輸入你想問的問題…';

  @override
  String get irsAskAnonymous => '匿名提問';

  @override
  String get irsAskSend => '送出提問';

  @override
  String get irsAskSending => '送出中…';

  @override
  String get mailSwipeSettingsTitle => '滑動手勢設定';

  @override
  String get mailSwipeCustomizeTitle => '自訂信件滑動手勢';

  @override
  String get mailSwipeCustomizeDesc => '在信件清單中左右滑動信件時要執行的動作。';

  @override
  String get mailSwipeRight => '向右滑動';

  @override
  String get mailSwipeLeft => '向左滑動';

  @override
  String get mailSwipeToggleRead => '切換已讀／未讀';

  @override
  String get mailSwipeToggleStar => '切換星號';

  @override
  String get mailSwipeMoveToInbox => '移至收件匣';

  @override
  String get mailSwipeMoveToTrash => '移至垃圾桶';

  @override
  String get mailSwipeNone => '無動作';

  @override
  String get l10nAuto_15728c7c => '個人 QR Code';

  @override
  String get l10nAuto_95438b77 => '今日下一堂課';

  @override
  String get l10nAuto_89e9ba34 => '高雄醫學大學';

  @override
  String get l10nAuto_4e66ec8e => '未登入';

  @override
  String get l10nAuto_83e113c3 => '帳號管理中心';

  @override
  String get l10nAuto_74aec809 => '帳號資訊';

  @override
  String get l10nAuto_78c34204 => '學號 / 帳號';

  @override
  String get l10nAuto_461b58cf => '系所';

  @override
  String get l10nAuto_b85a02fe => '年級';

  @override
  String get l10nAuto_d0b3084f => '校園電子郵件';

  @override
  String get l10nAuto_edcee96a => '校園電子郵件 (Google)';

  @override
  String get l10nAuto_09b3424a => '安全性與資料';

  @override
  String get l10nAuto_297b4661 => 'Ikmu Plus 創作者';

  @override
  String get l10nAuto_362561e5 => '開啟 GitHub 主頁';

  @override
  String get l10nAuto_9a476449 => '開啟個人網站';

  @override
  String get l10nAuto_8c2c017a => '封測指南';

  @override
  String get l10nAuto_874cc141 => '創作者';

  @override
  String get l10nAuto_f16253a4 => '更多資訊';

  @override
  String get l10nAuto_1e21fe37 => '版本日誌';

  @override
  String get l10nAuto_1a5ed0ee => '智慧與輔助功能';

  @override
  String get l10nAuto_8434919f => 'Exam Suite 輔助套件';

  @override
  String get l10nAuto_75bb0ced => '功能、提醒與權限';

  @override
  String get l10nAuto_87050f4d => '密碼重設';

  @override
  String get l10nAuto_26d1d318 => '職號／學號';

  @override
  String get l10nAuto_746bd0e9 => '請輸入職號或學號';

  @override
  String get l10nAuto_8bd8c307 => '送出';

  @override
  String get l10nAuto_5edaa52b => '斷開 IRS 連線';

  @override
  String get l10nAuto_ac39608c => '確定斷開';

  @override
  String get l10nAuto_5ab65111 => '斷開';

  @override
  String get l10nAuto_f059dd67 => '正在載入課程清單...';

  @override
  String get l10nAuto_89a06393 => '無詳細資料';

  @override
  String get l10nAuto_daf9b47a => '課程代碼';

  @override
  String get l10nAuto_6d412f28 => '學分';

  @override
  String get l10nAuto_59d227d4 => '必選修';

  @override
  String get l10nAuto_9fdf78e6 => '開課系所';

  @override
  String get l10nAuto_126990fc => '授課教師';

  @override
  String get l10nAuto_165fbcee => '教室';

  @override
  String get l10nAuto_f951c6f9 => '精簡顯示今日課程與時間';

  @override
  String get l10nAuto_4392516d => '三日課表（中）';

  @override
  String get l10nAuto_958401f7 => '今日與未來兩天課程總覽';

  @override
  String get l10nAuto_3f363dc8 => '週課表（大）';

  @override
  String get l10nAuto_85bf03c8 => '完整週一至週五格狀課表';

  @override
  String get l10nAuto_77f2da3d => '加入桌面小工具';

  @override
  String get l10nAuto_0ec06ff3 => '高雄醫學大學行動課表';

  @override
  String get l10nAuto_3b6585a4 => '本學期學分統計';

  @override
  String get l10nAuto_6d10c91f => 'yyyy 年 M 月';

  @override
  String get l10nAuto_cd93d11d => 'yyyy 年 M 月 d 日 EEEE';

  @override
  String get l10nUi_ca5e8d48 => '還原至收件匣';

  @override
  String get l10nUi_25226fcd => '永久刪除';

  @override
  String get l10nUi_0acb6831 => '已永久刪除信件';

  @override
  String get l10nUi_43bd7c46 => '連線逾時';

  @override
  String get l10nUi_fe788809 => '無法連線至學校伺服器';

  @override
  String get l10nUi_0c830cfa => '載入失敗';

  @override
  String get l10nUi_cd0c8358 => '目前無課程';

  @override
  String get l10nUi_4ed5f9a4 => '題目';

  @override
  String get l10nUi_308e00f0 => '選項';

  @override
  String get l10nUi_6b078ba1 => '作答';

  @override
  String get l10nAuto_ed170098 => '於 E-Learning 注入 Exam Suite 面板';

  @override
  String get l10nAuto_b64ca73b => '智慧推薦、Exam Suite、上課提醒與權限';

  @override
  String get l10nAuto_824b481f => '帳號與資訊管理';

  @override
  String get l10nAuto_0e657c74 => '以離線模式進入';

  @override
  String get l10nAuto_4083c833 => '請檢查您的備用校外電子郵件信箱，並於一小時內完成後續操作。';

  @override
  String get l10nAuto_a4bcabd3 =>
      '若您先前已註冊備用的校外電子郵件信箱，請輸入您的職號或學號，系統將寄出有效期限為一小時的重設通知信。';

  @override
  String get l10nAuto_cce4cce3 =>
      '此課程目前正在背景自動偵測中，斷開連線將會同步停止背景監控，之後有新題目將不會自動通知。確定要斷開嗎？';

  @override
  String get l10nAuto_90e17999 => '尚未載入課程清單，點擊重新載入';

  @override
  String get l10nAuto_cb5bcc55 => '時間：';

  @override
  String get l10nAuto_5f582762 => '尚未載入老師清單，點擊重試';

  @override
  String get l10nAuto_4bce8c1c => '大綱';

  @override
  String get l10nAuto_8b1692be => '教科書';

  @override
  String get l10nAuto_a78ddf58 => '此桌面啟動器不支援一鍵釘選，請長按桌面空白處手動新增「Ikmu Plus」小工具';

  @override
  String get l10nUi_2e0700c1 => '目前沒有進行中的即時題目';

  @override
  String get l10nUi_10507b53 => '學生發問';

  @override
  String get l10nUi_5f62e562 => '教師回覆';

  @override
  String get l10nUi_209696a1 => '快問快答已開始，請作答！';

  @override
  String get l10nUi_9ddc2909 => '今天沒有行程';

  @override
  String get l10nUi_35083da7 => '這一天沒有行程';

  @override
  String get l10nUi_0606deff => '享受輕鬆的一天吧！';

  @override
  String get l10nUi_9d947ec4 => '一般活動';

  @override
  String get l10nUi_665dfc0c => '專案演講';

  @override
  String get l10nUi_ee298bc6 => '校園活動';

  @override
  String get l10nUi_1bb8a985 => '競賽活動';

  @override
  String get l10nUi_0d98c747 => '其他';

  @override
  String get l10nUi_f2e04981 => '考試';

  @override
  String l10nAuto_87540dff(Object p0) {
    return '上課中 · 剩餘 $p0 分鐘';
  }

  @override
  String l10nAuto_2493d9fc(Object p0) {
    return '下一堂課 · $p0 分鐘後';
  }

  @override
  String l10nAuto_2590ff82(Object p0) {
    return '$p0 年級';
  }

  @override
  String l10nAuto_f70d2f4b(Object p0) {
    return '學號 $p0';
  }

  @override
  String l10nAuto_ec94de8e(Object p0) {
    return '已複製 $p0';
  }

  @override
  String l10nAuto_2990271e(Object p0) {
    return '$p0 · 今天';
  }

  @override
  String l10nAuto_00c4327b(Object p0, Object p1) {
    return '$p0 · $p1 天前';
  }

  @override
  String l10nAuto_80776da1(Object p0, Object p1) {
    return '$p0 · $p1 個月前';
  }

  @override
  String get l10nAuto_17ad56a1 => '最新更新';

  @override
  String get l10nAuto_20fd5acb => '歷史版本';

  @override
  String get l10nAuto_dd3e9af9 => '版本說明';

  @override
  String get l10nAuto_a05ec2c7 => '儲存空間與快取';

  @override
  String get l10nAuto_a4ba287c => '可清除快取總計';

  @override
  String get l10nAuto_64f8ef2a => '清除全部快取';

  @override
  String get l10nAuto_0e850385 => '可清除快取項目';

  @override
  String get l10nAuto_023945a0 => '課表與全校目錄快取';

  @override
  String get l10nAuto_c8a0258d => '行事曆快取';

  @override
  String get l10nAuto_a069b003 => '校園資訊與最新消息';

  @override
  String get l10nAuto_198bd7c8 => '暫存檔案（圖片匯出等）';

  @override
  String get l10nAuto_e15e3524 => '受保護資料（無法個別刪除）';

  @override
  String get l10nAuto_436a1327 => '登入憑證與工作階段';

  @override
  String get l10nAuto_ecc034a2 => '系統加密儲存 · 僅於登出或重設時清除';

  @override
  String get l10nAuto_45e0dae5 => '已加密';

  @override
  String get l10nAuto_963d51b4 => '偏好設定與提醒清單';

  @override
  String get l10nAuto_217ec283 => '主題、語言、上課提醒與 IRS 監控清單';

  @override
  String get l10nAuto_0d4958a8 => '高醫藍';

  @override
  String get l10nAuto_fc3520f3 => '鼠尾草綠';

  @override
  String get l10nAuto_86a4dd2a => '暖琥珀';

  @override
  String get l10nAuto_7c32cd2f => '薰衣草紫';

  @override
  String get l10nAuto_fec213f0 => '玫瑰紅';

  @override
  String get l10nAuto_6336fe33 => '外觀與主題';

  @override
  String get l10nAuto_ea2eedad => '即時主題預覽';

  @override
  String get l10nAuto_dd7e1e46 => 'Material You 桌布動態取色';

  @override
  String get l10nAuto_2acf8c63 => '自訂 M3E 色票';

  @override
  String get l10nAuto_257a4761 => '範例按鈕';

  @override
  String get l10nAuto_7912639c => '主要卡片底色';

  @override
  String get l10nAuto_346639d1 => '強調色';

  @override
  String get l10nAuto_06ff5535 => '深淺色模式';

  @override
  String get l10nAuto_073c0d3f => '跟隨系統';

  @override
  String get l10nAuto_f7d858cd => '淺色';

  @override
  String get l10nAuto_16b85380 => '深色';

  @override
  String get l10nAuto_53353c4d => '色彩主題';

  @override
  String get l10nAuto_e1720e70 => '桌布動態取色（Android 12+）';

  @override
  String get l10nAuto_7f6d2269 => '自動擷取系統桌布色彩作為主題色';

  @override
  String get l10nAuto_40b96d8d => '精選 M3E 色票';

  @override
  String l10nAuto_8a039c82(Object p0) {
    return '$p0我的課表';
  }

  @override
  String l10nAuto_e4fc0e0e(Object p0, Object p1) {
    return '$p0 學期 · 共 $p1 門課';
  }

  @override
  String l10nAuto_c8b68aed(Object p0) {
    return '$p0 學分';
  }

  @override
  String l10nAuto_0b5b575d(Object p0) {
    return '$p0 門課';
  }

  @override
  String l10nAuto_98ad5e37(Object p0) {
    return '總學分 $p0';
  }

  @override
  String get l10nAuto_a7d60b55 => '搜尋公告標題...';

  @override
  String get l10nAuto_7020ab31 => '校園公告';

  @override
  String get l10nAuto_6fd085dc => '學務公告';

  @override
  String get l10nAuto_c1940568 => '教務公告';

  @override
  String get l10nAuto_34741383 => '我的收藏';

  @override
  String get l10nAuto_3d3798de => '目前沒有公告資料';

  @override
  String get l10nAuto_ee760d5d => '載入更多';

  @override
  String get l10nAuto_42514d05 => '尚未收藏任何公告';

  @override
  String get l10nAuto_471c3465 => '圖片中未偵測到 QR Code';

  @override
  String get l10nAuto_06e5e274 => '無法辨識所選圖片';

  @override
  String get l10nAuto_46152f50 => '高醫課堂點名';

  @override
  String get l10nAuto_a4729e99 => '高醫數位學習平台';

  @override
  String get l10nAuto_169ae5d0 => '掃描結果';

  @override
  String get l10nAuto_8697fb1f => '複製';

  @override
  String get l10nAuto_cedefc20 => '繼續掃描';

  @override
  String get l10nAuto_873d75c7 => '掃描點名 QR Code';

  @override
  String get l10nAuto_377ee1b6 => '手電筒';

  @override
  String get l10nAuto_e0f3889c => '切換鏡頭';

  @override
  String get l10nAuto_e70bb0ff => '需要相機權限';

  @override
  String get l10nAuto_253caf61 => '無法啟動相機';

  @override
  String get l10nAuto_dd0d49b5 => '請允許相機權限以掃描課堂點名 QR Code。';

  @override
  String get l10nAuto_3ebbd119 => '重新嘗試';

  @override
  String get l10nAuto_0d6ab349 => '對準高醫課堂點名 QR Code，掃描後自動登入';

  @override
  String get l10nAuto_c83372bc => '從相簿選取 QR Code 圖片';

  @override
  String get l10nAuto_914c7020 => '新增常用網站';

  @override
  String get l10nAuto_35d93833 => '網站名稱';

  @override
  String get l10nAuto_5b87c8b3 => '例如：高醫圖書館';

  @override
  String get l10nAuto_8307a946 => '網址';

  @override
  String get l10nAuto_aa52605b => '新增';

  @override
  String get l10nAuto_c5742048 => '新增網站';

  @override
  String get l10nAuto_cf53b4db => '高醫常用系統';

  @override
  String get l10nAuto_b7920475 => '自訂常用網站';

  @override
  String get l10nAuto_0ca846b7 => '自動登入';

  @override
  String get l10nAuto_95b40002 => '用外部瀏覽器開啟';

  @override
  String get l10nAuto_45c28f60 => '公告詳情';

  @override
  String get l10nAuto_5a19c5d7 => '收藏';

  @override
  String get l10nAuto_7ae6e65b => '在瀏覽器開啟';

  @override
  String get l10nAuto_b295a9dd => '找不到此公告';

  @override
  String get l10nAuto_03d06583 => '請點擊下方連結查看完整公告內容。';

  @override
  String get l10nAuto_1c0f8442 => '開啟原始公告網頁';

  @override
  String get l10nAuto_1ee83c2c => '相關附件';

  @override
  String l10nAuto_9dac235e(Object p0) {
    return '$p0 暫時無法使用';
  }

  @override
  String get l10nAuto_ec1bf88d => '目前為離線繞過模式，因學校伺服器暫時無法連線，需即時向校方系統查詢的功能已暫時鎖定。';

  @override
  String get l10nAuto_120e376d => '返回登入頁重試';

  @override
  String get l10nAuto_65c1c580 => '已複製網址';

  @override
  String get l10nAuto_7077fed0 => '電腦版網站';

  @override
  String get l10nAuto_e7892ecc => '使用外部瀏覽器開啟';

  @override
  String get l10nAuto_2b354e68 => 'Exam Suite 面板';

  @override
  String get l10nAuto_54614be2 => '取消編輯';

  @override
  String get l10nAuto_2f707a52 => '上一頁';

  @override
  String get l10nAuto_c6dcefc0 => '下一頁';

  @override
  String get l10nAuto_2efa7673 => '停止';

  @override
  String get l10nAuto_6d6aba0d => '搜尋或輸入網址';

  @override
  String get l10nAuto_dfa53d52 => '清除';

  @override
  String get l10nAuto_b033ae52 => '更多選項';

  @override
  String get l10nAuto_a247c22e => '正在自動登入校務系統...';

  @override
  String get webViewAutoLoginRollcall => '正在自動登入點名系統...';

  @override
  String get webViewAutoLoginElearning => '正在自動登入數位學習平台...';

  @override
  String get webViewConnectionLostTitle => '網頁連線中斷';

  @override
  String get webViewConnectionLostHint => '請確認網路連線後重新載入目前頁面';

  @override
  String get webViewReloadPage => '重新載入';

  @override
  String get l10nAuto_0fc95715 => '複製網址';

  @override
  String get l10nAuto_99a6d0f3 => '無法從 GitHub 載入文件';

  @override
  String l10nUi_eb36dc59(Object p0) {
    return 'Ikmu Plus $p0 更新內容';
  }

  @override
  String get l10nUi_b18cdd38 => '上課中';

  @override
  String l10nUi_f05525bf(Object p0, Object p1) {
    return '$p0/$p1 分';
  }

  @override
  String l10nUi_10848bf1(Object p0) {
    return 'MQTT 錯誤：$p0';
  }

  @override
  String l10nUi_c2f63eb3(Object p0) {
    return '自動連線失敗：$p0';
  }

  @override
  String l10nUi_a0e0c370(Object p0) {
    return '取得目前題目失敗：$p0';
  }

  @override
  String l10nUi_8c33a398(Object p0) {
    return '收到新題目：$p0';
  }

  @override
  String l10nUi_da3fb5bb(Object p0) {
    return '$p0 題';
  }

  @override
  String l10nUi_0624bdb8(Object p0) {
    return '載入行事曆失敗: $p0';
  }

  @override
  String get l10nUi_299874e1 => '事件 ID';

  @override
  String get l10nUi_5a5b17da => '無課表時段';

  @override
  String l10nUi_2f5dbae7(Object p0) {
    return '已將 $p0 封信件還原至收件匣';
  }

  @override
  String l10nUi_ebd7834b(Object p0) {
    return '已將 $p0 封信件移至收件匣';
  }

  @override
  String get l10nUi_fb896629 => '加上星號';

  @override
  String get l10nUi_df360c78 => '取消星號';

  @override
  String get l10nUi_363f6fc5 => '永久清空';

  @override
  String get l10nUi_4d2d110f => '已清空垃圾桶';

  @override
  String get l10nUi_73fe0b78 => '永久刪除信件';

  @override
  String l10nUi_81219be8(Object p0) {
    return '確定要永久刪除這 $p0 封信件嗎？刪除後將無法復原。';
  }

  @override
  String get l10nUi_cb5835aa => '此信件已在收件匣';

  @override
  String get l10nUi_af0f4fb1 => '已移至收件匣';

  @override
  String get l10nUi_c1e4edea => '已還原至收件匣';

  @override
  String get l10nUi_b3b14a3e => '確定要永久刪除這封信件嗎？刪除後將無法復原。';

  @override
  String l10nUi_a1ac2163(Object p0) {
    return '選擇檔案失敗: $p0';
  }

  @override
  String l10nUi_f4035317(Object p0) {
    return '載入詳情失敗：$p0';
  }

  @override
  String get l10nUi_d5ff8264 => '查看子題圖片';

  @override
  String get l10nUi_0c6fad5f => '快問快答時間到了';

  @override
  String get l10nUi_39b4eae1 => '作答時間到了';

  @override
  String get l10nUi_ba0fcf69 => '確定';

  @override
  String get l10nUi_eb9bcb5e => '作答完成';

  @override
  String get l10nUi_6fadade6 => '教師已收到您的答案！';

  @override
  String get l10nUi_69a54f4b => '快問快答答案已送出';

  @override
  String get l10nUi_242c3083 => '模擬即時作答已送出！';

  @override
  String l10nUi_d95b05f9(Object p0) {
    return '第 $p0 題尚未作答';
  }

  @override
  String get l10nUi_17a9f597 => '試卷確定送出?';

  @override
  String l10nUi_db722863(Object p0) {
    return '共 $p0 小題，送出後無法修改。';
  }

  @override
  String get l10nUi_6ca95591 => '請先作答';

  @override
  String get l10nUi_06dcba99 => '確定送出答案？';

  @override
  String get l10nUi_5ad48fcc => '答案已發送';

  @override
  String get l10nUi_750fb373 => '提問已送出';

  @override
  String get l10nUi_42b71eab => '點擊查看圖片題目';

  @override
  String get l10nUi_a2fd3dfe => '或輸入自訂答案';

  @override
  String get l10nUi_8ebb8847 => '請輸入答案';

  @override
  String get l10nUi_ba34bf4e => '送出中...';

  @override
  String get l10nUi_53c5b8b0 => '送出答案';

  @override
  String l10nUi_45d1d843(Object p0) {
    return '圖片下載失敗：$p0';
  }

  @override
  String get l10nUi_a505c442 => '尚未授權通知權限，背景偵測到新題目時將無法發出通知提醒';

  @override
  String get l10nUi_3336f4b0 => '搜尋課程名稱或授課老師...';

  @override
  String get l10nUi_40a3aebf => '監控中';

  @override
  String get l10nUi_ed5edd9b => '今日課表（小）';

  @override
  String get l10nUi_59dadf9f => '問卷不存在';

  @override
  String get l10nUi_939d5345 => '提交';

  @override
  String get l10nUi_cce4eb17 => '無題目';

  @override
  String get l10nUi_7bceadff => '提交成功！';

  @override
  String get l10nUi_41a99f5e => '提交失敗';

  @override
  String l10nUi_c7c3cd65(Object p0) {
    return '最多可選 $p0 項';
  }

  @override
  String get l10nUi_5c6684fd => '請輸入您的回答...';

  @override
  String get l10nUi_4943c71f => '上一題';

  @override
  String get l10nUi_1b9ef06e => '提交答卷';

  @override
  String get l10nUi_7fc1df17 => '下一題';

  @override
  String get irsExamAnswersSent => '試卷答案已發送';

  @override
  String get irsNotClassTimeTitle => '非上課時間';

  @override
  String get irsNotClassTimeSubtitle => '請於上課時間再重新連線。';

  @override
  String get irsRecheck => '重新檢查';

  @override
  String irsScoreLabel(Object myScore, Object totalScore) {
    return '得分：$myScore / $totalScore';
  }

  @override
  String get irsNotAnswered => '未作答';

  @override
  String get irsAnswerNotReleased => '尚未公佈';

  @override
  String get irsCorrect => '答對';

  @override
  String get irsWrong => '答錯';

  @override
  String irsMyAnswerPrefix(Object answer) {
    return '我的答案：$answer';
  }

  @override
  String irsExamDetailTitle(Object count) {
    return '試卷詳情 (共 $count 小題)';
  }

  @override
  String get irsStdAnswerNotReleased => '尚未公佈標準答案';

  @override
  String get irsCorrectAnswer => '正確答案';

  @override
  String get irsMyAnswer => '我的答案';

  @override
  String irsStdAnswerPrefix(Object answer) {
    return '標準答案：$answer';
  }

  @override
  String irsContainsImage(Object path) {
    return '含圖片：$path';
  }

  @override
  String get irsFillInBlank => '填空作答';

  @override
  String get irsImagePreview => '圖片預覽';

  @override
  String get irsImageLoadFailed => '無法載入圖片';

  @override
  String get irsRequiredField => '必填';

  @override
  String irsProgressLabel(Object current, Object total) {
    return '進度：$current / $total';
  }

  @override
  String get calendarTypeAssignment => '作業';

  @override
  String get calendarTypeMeeting => '會議';

  @override
  String get calendarTypeHoliday => '假期';

  @override
  String get calendarTypeEvent => '活動';

  @override
  String get calendarBasicInfo => '基本資訊';

  @override
  String get calendarTime => '時間';

  @override
  String get calendarLocation => '地點';

  @override
  String get calendarType => '類型';

  @override
  String get calendarAllDay => '全天事件';

  @override
  String get calendarYes => '是';

  @override
  String get calendarDescription => '詳細說明';

  @override
  String get calendarSystemInfo => '系統資訊';

  @override
  String get calendarSerialNo => '序號';

  @override
  String get calendarColorCode => '顏色代碼';

  @override
  String get mailDeselectAll => '取消全選';

  @override
  String get mailTrashBannerHint => '垃圾桶中的信件可開啟或選取後還原至收件匣。';

  @override
  String get mailEmptyTrashConfirm => '確定要永久刪除垃圾桶中的所有信件嗎？此動作無法復原。';

  @override
  String get mailEmptyTrashNow => '立即清空垃圾桶';

  @override
  String permNeedEnableTitle(Object permissionName) {
    return '需要開啟$permissionName';
  }

  @override
  String permNeedEnableBody(Object permissionName) {
    return '您先前已拒絕此權限，系統無法再次彈出授權視窗。請前往應用程式設定手動開啟「$permissionName」，完成後返回即可生效。';
  }

  @override
  String get routeLoadFailed => '頁面載入失敗';

  @override
  String get routeBackHome => '返回首頁';

  @override
  String get campusLinkWacTitle => '校務資訊系統（WAC）';

  @override
  String get campusLinkWacSubtitle => '選課、成績、請假與各項教務／學務整合系統';

  @override
  String get campusLinkElearningTitle => '數位學習平台';

  @override
  String get campusLinkElearningSubtitle => '課程教材、作業繳交、線上測驗與課程公告';

  @override
  String irsAnswerConfirmPrefix(Object answer) {
    return '答案：$answer';
  }

  @override
  String get homeGuestUser => '測試用戶';

  @override
  String get mailUndo => '復原';

  @override
  String get mailPinShortcutTitle => '建立桌面圖示';

  @override
  String get mailPinShortcutRequested => '已送出「高醫信箱」桌面圖示請求，請在桌面確認';

  @override
  String get mailPinShortcutUnsupported => '此桌面不支援建立圖示';

  @override
  String get loginSlowOfflineHint => '學校伺服器回應較慢，可先以離線模式進入，背景將繼續嘗試登入。';

  @override
  String get evaluationTitle => '教學評量';

  @override
  String get mailSelectConversation => '選取對話';

  @override
  String get mailSelectConversationHint => '點選左側信件以在此閱讀內容';

  @override
  String webViewDownloadStarted(Object fileName) {
    return '開始下載：$fileName';
  }

  @override
  String webViewDownloadCompleted(Object fileName) {
    return '已下載至「下載」資料夾：$fileName';
  }

  @override
  String webViewDownloadFailed(Object fileName) {
    return '下載失敗：$fileName';
  }
}
