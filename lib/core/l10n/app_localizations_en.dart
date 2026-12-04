// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ikmu Plus';

  @override
  String get appSubtitle => 'Kaohsiung Medical University Mobile Portal';

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navIrs => 'IRS';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDone => 'Done';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonLater => 'Later';

  @override
  String get commonOpenSettings => 'Open Settings';

  @override
  String homeWelcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String homeStudentId(String id) {
    return 'Student ID: $id';
  }

  @override
  String get homeWeatherTitle => 'Kaohsiung Weather';

  @override
  String get homeWeatherLocation => 'Sanmin Dist., Kaohsiung · KMU Campus';

  @override
  String get homeWeatherHumidity => 'Humidity';

  @override
  String get homeWeatherWind => 'Wind';

  @override
  String get homeWeatherFeelsLike => 'Feels like';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeActionCalendar => 'Calendar';

  @override
  String get homeActionClassroom => 'Classrooms';

  @override
  String get homeActionLinks => 'Quick Links';

  @override
  String get homeActionSchedule => 'Schedule';

  @override
  String get homeActionIrs => 'IRS Quiz';

  @override
  String get homeActionNews => 'Latest News';

  @override
  String get homeActionMail => 'KMU Mail';

  @override
  String get homeActionSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGroupAppearance => 'Appearance & Language';

  @override
  String get settingsGroupGeneral => 'Preferences';

  @override
  String get settingsGroupRemindersAndPerms => 'Reminders & Permissions';

  @override
  String get settingsAboutApp => 'About Ikmu Plus';

  @override
  String get settingsIrsBgOffShort => 'Off';

  @override
  String get settingsIrsBgEmptyShort => 'No courses';

  @override
  String settingsIrsBgCountShort(int count) {
    return '$count active';
  }

  @override
  String settingsClearCacheCountShort(int count) {
    return '$count items';
  }

  @override
  String get settingsClearCacheEmptyShort => 'Empty';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageZh => '繁體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsGroupIrs => 'IRS & Notifications';

  @override
  String get settingsIrsSmartRecommend => 'Smart Course Recommendation';

  @override
  String get settingsIrsSmartRecommendDesc =>
      'Suggest in-progress classes based on schedule when opening IRS';

  @override
  String get settingsIrsBgDetect => 'Background Auto-Detection';

  @override
  String get settingsIrsBgDetectOff =>
      'Detect new IRS questions for selected courses in background';

  @override
  String get settingsIrsBgDetectEmpty => 'Enabled · No courses selected';

  @override
  String settingsIrsBgDetectCount(int count) {
    return 'Enabled · Monitoring $count course(s)';
  }

  @override
  String get settingsPermissions => 'Permissions';

  @override
  String get settingsPermissionsDesc =>
      'Manage notification & battery optimization permissions';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsResetPassword => 'Reset Password';

  @override
  String get settingsResetPasswordDesc =>
      'Send password reset email to your backup email';

  @override
  String get settingsLogout => 'Sign Out';

  @override
  String get settingsLogoutConfirmTitle => 'Sign Out';

  @override
  String get settingsLogoutConfirmBody =>
      'Are you sure you want to sign out? This will also clear your local schedule cache, home screen schedule widgets, and IRS monitored courses.';

  @override
  String get settingsGroupStorage => 'Data & Storage';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearCacheCalculating => 'Calculating...';

  @override
  String settingsClearCacheCount(int count) {
    return 'Cached items: $count';
  }

  @override
  String get settingsClearCacheEmpty => 'No cached data';

  @override
  String get settingsClearCacheConfirmTitle => 'Clear Cache';

  @override
  String get settingsClearCacheConfirmBody =>
      'This will clear cached schedules, calendar events, announcements, and KMU Mail. Your sign-in session and preferences will remain intact.';

  @override
  String get settingsClearCacheDone => 'Cache cleared';

  @override
  String get settingsGroupAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsTerms => 'Terms of Service';

  @override
  String get resetPwConfirmTitle => 'Confirm Password Reset';

  @override
  String resetPwConfirmHeadline(String userId) {
    return 'Send a password reset request for account \"$userId\"?';
  }

  @override
  String get resetPwConfirmBody =>
      'A reset email will be sent to your registered backup external email on MyKMU (valid for 1 hour).';

  @override
  String get resetPwConfirmAction => 'Confirm Reset';

  @override
  String get resetPwSentTitle => 'Reset Email Sent';

  @override
  String get resetPwSentHeadline => 'Notification email sent!';

  @override
  String get resetPwSentBody =>
      'Please check your backup external email inbox and follow the instructions to reset your password (valid for 1 hour).';

  @override
  String get permGrantButton => 'Grant Permission';

  @override
  String get permSkipButton => 'Skip for now';

  @override
  String get permGrantedLabel => 'Authorized';

  @override
  String get permSkippedLabel => 'Skipped for now';

  @override
  String get permGrantNow => 'Grant now';

  @override
  String get permNotifTitle => 'Enable Notifications';

  @override
  String get permNotifDesc =>
      'Receive instant alerts when selected courses publish new IRS questions in the background, and tap to jump right to the answer page.';

  @override
  String get permBatteryTitle => 'Allow Background Activity';

  @override
  String get permBatteryDesc =>
      'Exempt iKMU from battery optimization so Android does not pause IRS question detection while the app is in the background.';

  @override
  String get permSkipNotifTitle => 'Skip Notification Permission?';

  @override
  String get permSkipNotifDesc =>
      'Without notifications, you won\'t be alerted when new IRS questions arrive in the background. You can enable it anytime in Settings > Permissions.';

  @override
  String get permSkipBatteryTitle => 'Skip Battery Optimization Exemption?';

  @override
  String get permSkipBatteryDesc =>
      'Without exemption, Android may pause background IRS detection during sleep. You can enable it anytime in Settings > Permissions.';

  @override
  String get permSkipConfirm => 'Skip Anyway';

  @override
  String get irsBgPageTitle => 'IRS Background Auto-Detection';

  @override
  String get irsBgPermsReady => 'Background permissions are ready';

  @override
  String get irsBgPermsNeeded => 'Permissions required for reliable alerts';

  @override
  String get irsBgViewPerms => 'View';

  @override
  String get irsBgSetupPerms => 'Authorize';

  @override
  String get irsBgPermNotif => 'Notifications';

  @override
  String get irsBgPermBattery => 'Battery Exemption';

  @override
  String get irsBgStatusGranted => 'Granted';

  @override
  String get irsBgStatusDenied => 'Not granted';

  @override
  String get irsBgMasterSwitch => 'Enable Background Auto-Detection';

  @override
  String irsBgSelectCoursesHeader(int count) {
    return 'Courses to Monitor ($count selected)';
  }

  @override
  String get irsBgClearAll => 'Clear All';

  @override
  String get irsBgEmptyTitle => 'No IRS courses available';

  @override
  String get irsBgEmptyDesc =>
      'Sign in with your KMU account and tap refresh to load courses.';

  @override
  String irsBgTeacherPrefix(String name) {
    return 'Instructor: $name';
  }

  @override
  String get irsBgFooterHint =>
      'Tip: Monitoring activates automatically from 5 minutes before class until 5 minutes after class, staying idle outside class hours and ignoring old retained questions.';

  @override
  String irsBgActiveCount(int active, int total) {
    return 'Monitoring · $active in-class ($total selected)';
  }

  @override
  String irsBgStandbyCount(int total) {
    return 'Standby · Auto-starts 5 min before class ($total selected)';
  }

  @override
  String get loginAccountLabel => 'Student / Employee ID';

  @override
  String get loginAccountRequired => 'Please enter your ID';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String get loginRememberMe => 'Remember me';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginSignIn => 'Sign In';

  @override
  String get scheduleTitle => 'My Schedule';

  @override
  String get scheduleEmptyTitle => 'No schedule data';

  @override
  String get scheduleEmptyDesc => 'Pull to refresh or switch semester';

  @override
  String get scheduleLoadFailed => 'Failed to load schedule';

  @override
  String get scheduleDayMon => 'Mon';

  @override
  String get scheduleDayTue => 'Tue';

  @override
  String get scheduleDayWed => 'Wed';

  @override
  String get scheduleDayThu => 'Thu';

  @override
  String get scheduleDayFri => 'Fri';

  @override
  String get scheduleDaySat => 'Sat';

  @override
  String get scheduleDaySun => 'Sun';

  @override
  String get schedulePeriodCol => 'Period';

  @override
  String get scheduleSwitchSemester => 'Switch semester';

  @override
  String get scheduleExportImage => 'Export schedule image';

  @override
  String get scheduleExportSuccess => 'Schedule image saved to gallery';

  @override
  String get scheduleExportFailed => 'Failed to export schedule image';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarDay => 'Day';

  @override
  String get calendarNoEvents => 'No events on this day';

  @override
  String get calendarAddEventTodo => 'Adding events is coming soon';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileIdLabel => 'ID';

  @override
  String get profileRoleLabel => 'Role';

  @override
  String get profileStudentRole => 'Student';

  @override
  String get classroomTitle => 'Classrooms';

  @override
  String get classroomSearchHint => 'Search room name, code, building...';

  @override
  String get classroomAll => 'All';

  @override
  String get classroomListView => 'List view';

  @override
  String get classroomGridView => 'Grid view';

  @override
  String classroomCount(int count) {
    return '$count classroom(s)';
  }

  @override
  String get classroomEmptyTitle => 'No classrooms found';

  @override
  String get irsTitle => 'IRS Quiz';

  @override
  String get irsRealtimeSettings => 'Live Quiz Setup';

  @override
  String get irsSelectCourse => 'Select Course';

  @override
  String get irsSelectTeacher => 'Select Instructor';

  @override
  String get irsRealtimeQuiz => 'Live Quiz';

  @override
  String get irsSelectPrompt => 'Select a course and instructor first';

  @override
  String get irsQuestionnaireList => 'Questionnaires';

  @override
  String get irsNoQuestionnaires => 'No questionnaires available';

  @override
  String get irsPullToRefresh => 'Pull down to refresh or try again later';

  @override
  String get irsHistoryTooltip => 'History';

  @override
  String get irsAutoDetectTooltip => 'Background auto-detection';

  @override
  String get irsHistoryTitle => 'IRS History';

  @override
  String get irsHistoryAnswerTab => 'Answers';

  @override
  String get irsHistoryAskTab => 'Questions';

  @override
  String get irsConnected => 'Connected';

  @override
  String get irsSubscribed => 'Subscribed';

  @override
  String get irsDisconnected => 'Disconnected';

  @override
  String get irsConnecting => 'Connecting...';

  @override
  String get irsSmartRecommendTitle => 'In Class Now';

  @override
  String get irsSmartRecommendAction => 'Quick Select';

  @override
  String get irsSmartRecommendBanner =>
      'Recommended by schedule (tap to select)';

  @override
  String get irsManualConnect => 'Connect';

  @override
  String get irsWaitingQuestion =>
      'Waiting for instructor to send a question...';

  @override
  String get irsUnscored => 'Unscored';

  @override
  String get irsHistoryRecordTitle => 'IRS Answer Record';

  @override
  String irsHistoryCount(int count) {
    return '$count record(s)';
  }

  @override
  String get irsHistoryNoAnswers => 'No answer records';

  @override
  String get irsHistoryNoAsks => 'No question records';

  @override
  String irsPaperFillTitle(int count) {
    return 'Multi-Question Quiz ($count Qs)';
  }

  @override
  String irsPaperFillTitleMax(int count) {
    return 'Multi-Question Quiz (Max $count)';
  }

  @override
  String irsPaperFillAutoSubmitRemaining(int seconds) {
    return 'Auto-submit in ${seconds}s';
  }

  @override
  String irsPaperFillInputHint(int index) {
    return 'Enter answer for Q$index';
  }

  @override
  String irsPaperFillInputLabel(int index) {
    return 'Answer for Q$index';
  }

  @override
  String get irsPaperFillAddQuestion => 'Add Question';

  @override
  String get irsPaperFillRemoveQuestion => 'Remove';

  @override
  String get irsPaperFillSubmitting => 'Submitting...';

  @override
  String get irsPaperFillSubmitAuto =>
      'Submit Answers (Auto-submits on timeout)';

  @override
  String get irsPaperFillSubmit => 'Submit Answers';

  @override
  String get irsPaperFillConfirmTitle => 'Submit Multi-Question Answers?';

  @override
  String irsPaperFillConfirmBody(int total, int filled) {
    return '$filled of $total question(s) answered. You cannot modify answers after submitting.';
  }

  @override
  String get irsPaperFillConfirmSubmit => 'Submit';

  @override
  String get irsPaperFillTimeoutTitle => 'Time\'s Up';

  @override
  String get irsPaperFillTimeoutBody =>
      'Your answers have been submitted automatically.';

  @override
  String get irsPaperFillSubmitSuccess => 'Answers submitted';

  @override
  String get irsPaperFillSubmitFailed =>
      'Failed to submit answers. Please try again.';

  @override
  String get autoLoginSigningIn => 'Signing you in automatically...';

  @override
  String get autoLoginChecking => 'Checking sign-in status...';

  @override
  String get classReminderTitle => 'Class Reminders';

  @override
  String get classReminderGroupTitle => 'Pre-Class & In-Class Alerts';

  @override
  String get classReminderUnifiedHint =>
      'In-class status automatically merges with IRS background monitoring into a single ongoing notification so your notification shade stays clean.';

  @override
  String get classReminderCountdownTitle => 'Pre-Class Countdown';

  @override
  String get classReminderCountdownDesc =>
      'Show minutes remaining until your next class starting 30 minutes beforehand';

  @override
  String get classReminderTenMinTitle => '10-Minute Pre-Class Alert';

  @override
  String get classReminderTenMinDesc =>
      'Send a high-priority notification 10 minutes before each class starts';

  @override
  String get classReminderInClassTitle => 'In-Class Status Banner';

  @override
  String get classReminderInClassDesc =>
      'Show current class & room during class hours (unified with IRS monitor when active)';

  @override
  String get settingsClassReminders => 'Class Reminders';

  @override
  String settingsClassRemindersSummary(int count) {
    return '$count reminder(s) enabled';
  }

  @override
  String get settingsClassRemindersOff => 'Disabled';

  @override
  String get setupWizardTitle => 'Quick Setup';

  @override
  String get setupWizardSkip => 'Skip';

  @override
  String get setupWizardBack => 'Back';

  @override
  String get setupWizardNext => 'Next';

  @override
  String get setupWizardFinish => 'Finish & Start';

  @override
  String setupWizardStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get setupStepPermTitle => 'Enable Permissions';

  @override
  String get setupStepPermSubtitle =>
      'Allow notifications and background access so class reminders and IRS alerts arrive on time.';

  @override
  String get setupPermGranted => 'Granted';

  @override
  String get setupPermAllow => 'Allow';

  @override
  String get setupPermOptionalNote =>
      'You can skip for now and adjust permissions anytime in Settings.';

  @override
  String get setupStepReminderTitle => 'Class Reminder Preferences';

  @override
  String get setupStepReminderSubtitle =>
      'Automatically scheduled from your timetable. You can change these anytime in Settings.';

  @override
  String get setupStepIrsTitle => 'IRS Background Monitor';

  @override
  String get setupStepIrsSubtitle =>
      'Automatically listens for live IRS quizzes only during selected class hours and stops after class.';

  @override
  String get setupStepIrsToggleDesc =>
      'Auto-detect new IRS questions during class hours';

  @override
  String get setupStepIrsSelectCourses => 'Courses to Monitor';

  @override
  String get setupStepIrsNoCourses =>
      'No IRS courses loaded yet. You can finish setup now and choose courses later in Settings → Background Auto-Detection.';

  @override
  String get setupSelectAll => 'Select All';

  @override
  String get irsBgSearchHint => 'Search course or instructor...';

  @override
  String get pressBackAgainToExit => 'Press back again to exit Ikmu Plus';

  @override
  String get welcomeTitle => 'Welcome to Ikmu Plus';

  @override
  String get welcomeMessage =>
      'Your Kaohsiung Medical University companion with timetable, smart class reminders, and live IRS quiz monitoring.';

  @override
  String get welcomeFeatureSchedule => 'Timetable';

  @override
  String get welcomeFeatureReminder => 'Class Reminders';

  @override
  String get welcomeFeatureIrs => 'IRS Monitor';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get settingsGroupReset => 'Reset App';

  @override
  String get settingsViewWelcome => 'View Welcome Page';

  @override
  String get settingsClearAllData => 'Clear All App Data';

  @override
  String get settingsClearAllDataDesc =>
      'This will erase all app data and settings, restoring the app to its initial state.';

  @override
  String get settingsClearAllConfirmTitle => 'Clear All App Data?';

  @override
  String get settingsClearAllConfirmBody =>
      'This will sign you out and permanently remove saved credentials, cached schedules, IRS monitored courses, class reminders, and all preferences. This action cannot be undone.';

  @override
  String get settingsClearAllConfirmAction => 'Clear All';

  @override
  String get settingsCheckUpdates => 'Check for Updates';

  @override
  String get settingsOpenGooglePlay => 'Open Google Play Store';

  @override
  String get updateChecking => 'Checking for updates...';

  @override
  String get updateAlreadyLatest => 'You\'re already on the latest version';

  @override
  String get updateCheckFailed => 'Update check failed';

  @override
  String get updateAvailableTitle => 'Update Available';

  @override
  String get updateNewVersionLabel => 'Latest version';

  @override
  String get updateReleaseDetailsFallback =>
      'A new version is available. Open GitHub to view release notes and download.';

  @override
  String get updateOpenGithub => 'Open GitHub';

  @override
  String get mailTitle => 'KMU Mail';

  @override
  String get mailFoldersTooltip => 'Folders';

  @override
  String mailSearchHint(String folder) {
    return 'Search in $folder';
  }

  @override
  String get mailFolderInbox => 'Inbox';

  @override
  String get mailFolderStarred => 'Starred';

  @override
  String get mailFolderSent => 'Sent';

  @override
  String get mailFolderDrafts => 'Drafts';

  @override
  String get mailFolderJunk => 'Spam';

  @override
  String get mailFolderTrash => 'Trash';

  @override
  String get mailFilterAll => 'All';

  @override
  String get mailFilterUnread => 'Unread';

  @override
  String get mailFilterStarred => 'Starred';

  @override
  String get mailFilterAttachments => 'Attachments';

  @override
  String get mailComposeAction => 'Compose';

  @override
  String get mailComposeTitle => 'Compose';

  @override
  String get mailSendAction => 'Send';

  @override
  String get mailAttachFile => 'Attach file';

  @override
  String get mailFromLabel => 'From';

  @override
  String get mailToLabel => 'To';

  @override
  String get mailCcLabel => 'Cc';

  @override
  String get mailBccLabel => 'Bcc';

  @override
  String get mailDateLabel => 'Date';

  @override
  String get mailSubjectHint => 'Subject';

  @override
  String get mailBodyHint => 'Compose email...';

  @override
  String get mailNoSubject => '(No subject)';

  @override
  String get mailYesterday => 'Yesterday';

  @override
  String get mailEmptyFolder => 'No emails in this folder';

  @override
  String get mailLoadMore => 'Load more emails';

  @override
  String get mailConnectFailedTitle => 'Unable to connect to KMU Mail';

  @override
  String get mailRecipientRequired => 'Please enter at least one recipient';

  @override
  String get mailSentSuccess => 'Email sent';

  @override
  String get mailSendFailed => 'Failed to send email';

  @override
  String get mailDeleted => 'Email deleted';

  @override
  String get mailMarkRead => 'Mark as read';

  @override
  String get mailMarkUnread => 'Mark as unread';

  @override
  String get mailDeleteAction => 'Delete';

  @override
  String get mailReplyAction => 'Reply';

  @override
  String get mailReplyAllAction => 'Reply all';

  @override
  String get mailForwardAction => 'Forward';

  @override
  String get mailViewHtml => 'View HTML';

  @override
  String get mailViewPlainText => 'View plain text';

  @override
  String get mailAttachmentsLabel => 'Attachments';

  @override
  String get mailDownloadAttachment => 'Download attachment';

  @override
  String get mailAttachmentSaved => 'Attachment saved';

  @override
  String get mailAttachmentUnavailable => 'Attachment unavailable';

  @override
  String get mailShowQuoted => 'Show quoted text';

  @override
  String get mailHideQuoted => 'Hide quoted text';

  @override
  String get mailDiscardDraftTitle => 'Save draft?';

  @override
  String get mailDiscardDraftBody =>
      'Would you like to save this message as a draft before closing?';

  @override
  String get mailDiscardAction => 'Discard';

  @override
  String get mailSaveDraftAction => 'Save draft';

  @override
  String get mailDraftSaved => 'Saved to drafts';

  @override
  String get mailSettingsTitle => 'Mail Account Settings';

  @override
  String get mailSettingsHint =>
      'Defaults to your KMU login (u<ID>@kmu.edu.tw) with imap.kmu.edu.tw (993) and smtp.kmu.edu.tw (465). Customize below if you use a staff address or separate password.';

  @override
  String get mailAddressLabel => 'Email address';

  @override
  String get mailServerAdvanced => 'Advanced Server Settings (IMAP / SMTP)';

  @override
  String get mailTestConnection => 'Test Connection';

  @override
  String get mailSaveAndConnect => 'Save & Connect';

  @override
  String get mailResetDefault => 'Reset Default';

  @override
  String get mailSettingsIncomplete => 'Please enter both email and password';

  @override
  String get mailTestSuccess => 'IMAP & SMTP connection succeeded';

  @override
  String get mailTestFailed => 'Connection test failed';
}
