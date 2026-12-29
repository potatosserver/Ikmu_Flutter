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
  String get homeActionLinks => 'Quick Links';

  @override
  String get homeActionNews => 'Latest News';

  @override
  String get homeActionMail => 'KMU Mail';

  @override
  String get homeActionSettings => 'Settings';

  @override
  String get settingsGroupAppearance => 'Appearance & Language';

  @override
  String get settingsGroupGeneral => 'Preferences';

  @override
  String get settingsGroupRemindersAndPerms => 'Reminders & Permissions';

  @override
  String get settingsAboutApp => 'About Ikmu Plus';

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
      'Exempt Ikmu Plus from battery optimization so Android does not pause IRS question detection while the app is in the background.';

  @override
  String get permSkipNotifTitle => 'Skip Notification Permission?';

  @override
  String get permSkipNotifDesc =>
      'Without notifications, you won\'t be alerted when new IRS questions arrive in the background. You can enable it anytime in Settings → Permissions.';

  @override
  String get permSkipBatteryTitle => 'Skip Battery Optimization Exemption?';

  @override
  String get permSkipBatteryDesc =>
      'Without exemption, Android may pause background IRS detection during sleep. You can enable it anytime in Settings → Permissions.';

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
  String get classroomAll => 'All';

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
  String get setupPermOptionalNote =>
      'You can skip for now and adjust permissions anytime in Settings.';

  @override
  String get setupStepReminderTitle => 'Class Reminder Preferences';

  @override
  String get setupStepReminderSubtitle =>
      'Automatically scheduled from your schedule. You can change these anytime in Settings.';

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
  String get irsBgSearchHint => 'Search course or instructor…';

  @override
  String get pressBackAgainToExit => 'Press back again to exit Ikmu Plus';

  @override
  String get welcomeTitle => 'Welcome to Ikmu Plus';

  @override
  String get welcomeMessage =>
      'Your Kaohsiung Medical University companion with schedule, smart class reminders, and live IRS quiz monitoring.';

  @override
  String get welcomeFeatureSchedule => 'Schedule';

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

  @override
  String get irsHistoryNoQuestionsYet =>
      'No questions asked in this course yet';

  @override
  String get irsHistorySelectCourseHint =>
      'Select a course to view answer records';

  @override
  String get irsBgSelectAll => 'Select All';

  @override
  String get irsAskTitle => 'Ask Instructor';

  @override
  String get irsAskHint => 'Enter your question…';

  @override
  String get irsAskAnonymous => 'Ask Anonymously';

  @override
  String get irsAskSend => 'Send Question';

  @override
  String get irsAskSending => 'Sending…';

  @override
  String get mailSwipeSettingsTitle => 'Swipe Actions';

  @override
  String get mailSwipeCustomizeTitle => 'Customize Swipe Actions';

  @override
  String get mailSwipeCustomizeDesc =>
      'Choose actions when swiping left or right on a message.';

  @override
  String get mailSwipeRight => 'Swipe Right';

  @override
  String get mailSwipeLeft => 'Swipe Left';

  @override
  String get mailSwipeToggleRead => 'Toggle Read / Unread';

  @override
  String get mailSwipeToggleStar => 'Toggle Star';

  @override
  String get mailSwipeMoveToInbox => 'Move to Inbox';

  @override
  String get mailSwipeMoveToTrash => 'Move to trash';

  @override
  String get mailSwipeNone => 'None';

  @override
  String get l10nAuto_15728c7c => 'Personal QR Code';

  @override
  String get l10nAuto_95438b77 => 'Next Class Today';

  @override
  String get l10nAuto_89e9ba34 => 'KMU';

  @override
  String get l10nAuto_4e66ec8e => 'Guest';

  @override
  String get l10nAuto_83e113c3 => 'Accounts Center';

  @override
  String get l10nAuto_74aec809 => 'Account Info';

  @override
  String get l10nAuto_78c34204 => 'Student / Staff ID';

  @override
  String get l10nAuto_461b58cf => 'Department';

  @override
  String get l10nAuto_b85a02fe => 'Year';

  @override
  String get l10nAuto_d0b3084f => 'KMU Email';

  @override
  String get l10nAuto_edcee96a => 'KMU Email (Google)';

  @override
  String get l10nAuto_09b3424a => 'Security & Data';

  @override
  String get l10nAuto_297b4661 => 'Creator of Ikmu Plus';

  @override
  String get l10nAuto_362561e5 => 'Open GitHub Profile';

  @override
  String get l10nAuto_9a476449 => 'Open Personal Website';

  @override
  String get l10nAuto_8c2c017a => 'CBT Guide';

  @override
  String get l10nAuto_874cc141 => 'Creator';

  @override
  String get l10nAuto_f16253a4 => 'More';

  @override
  String get l10nAuto_1e21fe37 => 'Changelog';

  @override
  String get l10nAuto_1a5ed0ee => 'Smart Features';

  @override
  String get l10nAuto_8434919f => 'Exam Suite';

  @override
  String get l10nAuto_75bb0ced => 'Features, Reminders & Perms';

  @override
  String get l10nAuto_87050f4d => 'Reset Password';

  @override
  String get l10nAuto_26d1d318 => 'Student / Employee ID';

  @override
  String get l10nAuto_746bd0e9 => 'Please enter your ID';

  @override
  String get l10nAuto_8bd8c307 => 'Submit';

  @override
  String get l10nAuto_5edaa52b => 'Disconnect IRS';

  @override
  String get l10nAuto_ac39608c => 'Disconnect';

  @override
  String get l10nAuto_5ab65111 => 'Disconnect';

  @override
  String get l10nAuto_f059dd67 => 'Loading courses...';

  @override
  String get l10nAuto_89a06393 => 'No details available';

  @override
  String get l10nAuto_daf9b47a => 'Course Code';

  @override
  String get l10nAuto_6d412f28 => 'Credits';

  @override
  String get l10nAuto_59d227d4 => 'Type';

  @override
  String get l10nAuto_9fdf78e6 => 'Department';

  @override
  String get l10nAuto_126990fc => 'Instructor';

  @override
  String get l10nAuto_165fbcee => 'Room';

  @override
  String get l10nAuto_f951c6f9 => 'Compact daily list';

  @override
  String get l10nAuto_4392516d => '3-Day Schedule (Medium)';

  @override
  String get l10nAuto_958401f7 => 'Today + next 2 days';

  @override
  String get l10nAuto_3f363dc8 => '5-Day Weekly Schedule (Large)';

  @override
  String get l10nAuto_85bf03c8 => 'Full Mon–Fri timetable grid';

  @override
  String get l10nAuto_77f2da3d => 'Add Home Screen Widget';

  @override
  String get l10nAuto_0ec06ff3 => 'KMU Mobile Schedule';

  @override
  String get l10nAuto_3b6585a4 => 'Credit Summary';

  @override
  String get l10nAuto_6d10c91f => 'MMMM yyyy';

  @override
  String get l10nAuto_cd93d11d => 'EEE, MMM d, yyyy';

  @override
  String get l10nUi_ca5e8d48 => 'Restore to Inbox';

  @override
  String get l10nUi_25226fcd => 'Delete Permanently';

  @override
  String get l10nUi_0acb6831 => 'Message permanently deleted';

  @override
  String get l10nUi_43bd7c46 => 'Connection timed out';

  @override
  String get l10nUi_fe788809 => 'Unable to connect to school server';

  @override
  String get l10nUi_0c830cfa => 'Failed to load';

  @override
  String get l10nUi_cd0c8358 => 'No courses';

  @override
  String get l10nUi_4ed5f9a4 => 'Question';

  @override
  String get l10nUi_308e00f0 => 'Option';

  @override
  String get l10nUi_6b078ba1 => 'Answer';

  @override
  String get l10nAuto_ed170098 => 'Inject Exam Suite panel on E-Learning';

  @override
  String get l10nAuto_b64ca73b =>
      'Smart features, class reminders & permissions';

  @override
  String get l10nAuto_824b481f => 'Account & info management';

  @override
  String get l10nAuto_0e657c74 => 'Enter Offline Mode';

  @override
  String get l10nAuto_4083c833 =>
      'Please check your backup email and complete the reset within one hour.';

  @override
  String get l10nAuto_a4bcabd3 =>
      'Enter your Student or Employee ID to receive a password reset email at your registered backup address. The link expires in one hour.';

  @override
  String get l10nAuto_cce4cce3 =>
      'Background auto-detection is currently active. Disconnecting will also stop background monitoring, and new quizzes will not trigger automatic notifications. Continue?';

  @override
  String get l10nAuto_90e17999 => 'No courses loaded · Tap to reload';

  @override
  String get l10nAuto_cb5bcc55 => 'Time: ';

  @override
  String get l10nAuto_5f582762 => 'No instructors loaded · Tap to retry';

  @override
  String get l10nAuto_4bce8c1c => 'Syllabus';

  @override
  String get l10nAuto_8b1692be => 'Textbooks';

  @override
  String get l10nAuto_a78ddf58 =>
      'Please long-press your home screen and add the Ikmu Plus widget manually.';

  @override
  String get l10nUi_2e0700c1 => 'No active live quiz at the moment';

  @override
  String get l10nUi_10507b53 => 'Student Question';

  @override
  String get l10nUi_5f62e562 => 'Instructor Reply';

  @override
  String get l10nUi_209696a1 => 'Quick quiz started, please answer!';

  @override
  String get l10nUi_9ddc2909 => 'No events today';

  @override
  String get l10nUi_35083da7 => 'No events on this day';

  @override
  String get l10nUi_0606deff => 'Enjoy a relaxing day!';

  @override
  String get l10nUi_9d947ec4 => 'General Event';

  @override
  String get l10nUi_665dfc0c => 'Seminar / Lecture';

  @override
  String get l10nUi_ee298bc6 => 'Campus Event';

  @override
  String get l10nUi_1bb8a985 => 'Competition';

  @override
  String get l10nUi_0d98c747 => 'Other';

  @override
  String get l10nUi_f2e04981 => 'Exam';

  @override
  String l10nAuto_87540dff(Object p0) {
    return 'In Class · $p0 min left';
  }

  @override
  String l10nAuto_2493d9fc(Object p0) {
    return 'Next Class · in $p0 min';
  }

  @override
  String l10nAuto_2590ff82(Object p0) {
    return 'Year $p0';
  }

  @override
  String l10nAuto_f70d2f4b(Object p0) {
    return 'ID $p0';
  }

  @override
  String l10nAuto_ec94de8e(Object p0) {
    return 'Copied $p0';
  }

  @override
  String l10nAuto_2990271e(Object p0) {
    return '$p0 · Today';
  }

  @override
  String l10nAuto_00c4327b(Object p0, Object p1) {
    return '$p0 · $p1 d ago';
  }

  @override
  String l10nAuto_80776da1(Object p0, Object p1) {
    return '$p0 · $p1 mo ago';
  }

  @override
  String get l10nAuto_17ad56a1 => 'Latest';

  @override
  String get l10nAuto_20fd5acb => 'Past Releases';

  @override
  String get l10nAuto_dd3e9af9 => 'Release notes';

  @override
  String get l10nAuto_a05ec2c7 => 'Storage & Cache';

  @override
  String get l10nAuto_a4ba287c => 'Clearable Cache';

  @override
  String get l10nAuto_64f8ef2a => 'Clear All Cache';

  @override
  String get l10nAuto_0e850385 => 'Cache Items';

  @override
  String get l10nAuto_023945a0 => 'Schedule & Catalog';

  @override
  String get l10nAuto_c8a0258d => 'Academic Calendar';

  @override
  String get l10nAuto_a069b003 => 'Campus Info & News';

  @override
  String get l10nAuto_198bd7c8 => 'Temporary Files';

  @override
  String get l10nAuto_e15e3524 => 'Protected Data (Read-Only)';

  @override
  String get l10nAuto_436a1327 => 'Credentials & Session';

  @override
  String get l10nAuto_ecc034a2 => 'Encrypted storage · cleared on sign out';

  @override
  String get l10nAuto_45e0dae5 => 'Protected';

  @override
  String get l10nAuto_963d51b4 => 'Preferences & Reminders';

  @override
  String get l10nAuto_217ec283 => 'Theme, language, IRS monitor list';

  @override
  String get l10nAuto_0d4958a8 => 'KMU Blue';

  @override
  String get l10nAuto_fc3520f3 => 'Sage';

  @override
  String get l10nAuto_86a4dd2a => 'Amber';

  @override
  String get l10nAuto_7c32cd2f => 'Lavender';

  @override
  String get l10nAuto_fec213f0 => 'Rose';

  @override
  String get l10nAuto_6336fe33 => 'Appearance';

  @override
  String get l10nAuto_ea2eedad => 'Live Preview';

  @override
  String get l10nAuto_dd7e1e46 => 'Material You Dynamic Color';

  @override
  String get l10nAuto_2acf8c63 => 'Custom Seed Palette';

  @override
  String get l10nAuto_257a4761 => 'Sample';

  @override
  String get l10nAuto_7912639c => 'Primary Surface';

  @override
  String get l10nAuto_346639d1 => 'Accent';

  @override
  String get l10nAuto_06ff5535 => 'Theme Mode';

  @override
  String get l10nAuto_073c0d3f => 'System';

  @override
  String get l10nAuto_f7d858cd => 'Light';

  @override
  String get l10nAuto_16b85380 => 'Dark';

  @override
  String get l10nAuto_53353c4d => 'Color Palette';

  @override
  String get l10nAuto_e1720e70 => 'Wallpaper Dynamic Color';

  @override
  String get l10nAuto_7f6d2269 => 'Automatically match your system wallpaper';

  @override
  String get l10nAuto_40b96d8d => 'Preset Palettes';

  @override
  String l10nAuto_8a039c82(Object p0) {
    return '${p0}My Schedule';
  }

  @override
  String l10nAuto_e4fc0e0e(Object p0, Object p1) {
    return 'Semester $p0 · $p1 courses';
  }

  @override
  String l10nAuto_c8b68aed(Object p0) {
    return '$p0 cr';
  }

  @override
  String l10nAuto_0b5b575d(Object p0) {
    return '$p0 courses';
  }

  @override
  String l10nAuto_98ad5e37(Object p0) {
    return 'Total $p0 cr';
  }

  @override
  String get l10nAuto_a7d60b55 => 'Search announcements...';

  @override
  String get l10nAuto_7020ab31 => 'Campus';

  @override
  String get l10nAuto_6fd085dc => 'Student';

  @override
  String get l10nAuto_c1940568 => 'Academic';

  @override
  String get l10nAuto_34741383 => 'Saved';

  @override
  String get l10nAuto_3d3798de => 'No announcements found';

  @override
  String get l10nAuto_ee760d5d => 'Load more';

  @override
  String get l10nAuto_42514d05 => 'No saved announcements yet';

  @override
  String get l10nAuto_471c3465 => 'No QR code found in the selected image';

  @override
  String get l10nAuto_06e5e274 => 'Unable to read the selected image';

  @override
  String get l10nAuto_46152f50 => 'KMU Attendance';

  @override
  String get l10nAuto_a4729e99 => 'KMU E-Learning';

  @override
  String get l10nAuto_169ae5d0 => 'Scanned Content';

  @override
  String get l10nAuto_8697fb1f => 'Copy';

  @override
  String get l10nAuto_cedefc20 => 'Scan Again';

  @override
  String get l10nAuto_873d75c7 => 'Scan Attendance QR';

  @override
  String get l10nAuto_377ee1b6 => 'Flashlight';

  @override
  String get l10nAuto_e0f3889c => 'Switch camera';

  @override
  String get l10nAuto_e70bb0ff => 'Camera permission required';

  @override
  String get l10nAuto_253caf61 => 'Unable to start camera';

  @override
  String get l10nAuto_dd0d49b5 =>
      'Please allow camera access in system settings to scan QR codes.';

  @override
  String get l10nAuto_3ebbd119 => 'Retry';

  @override
  String get l10nAuto_0d6ab349 =>
      'Point at KMU roll-call QR code to auto sign-in';

  @override
  String get l10nAuto_c83372bc => 'Scan from Gallery';

  @override
  String get l10nAuto_914c7020 => 'Add Quick Link';

  @override
  String get l10nAuto_35d93833 => 'Name';

  @override
  String get l10nAuto_5b87c8b3 => 'e.g. KMU Library';

  @override
  String get l10nAuto_8307a946 => 'URL';

  @override
  String get l10nAuto_aa52605b => 'Add';

  @override
  String get l10nAuto_c5742048 => 'Add Link';

  @override
  String get l10nAuto_cf53b4db => 'KMU Services';

  @override
  String get l10nAuto_b7920475 => 'My Bookmarks';

  @override
  String get l10nAuto_0ca846b7 => 'Auto';

  @override
  String get l10nAuto_95b40002 => 'External browser';

  @override
  String get l10nAuto_45c28f60 => 'Announcement';

  @override
  String get l10nAuto_5a19c5d7 => 'Save';

  @override
  String get l10nAuto_7ae6e65b => 'Open in browser';

  @override
  String get l10nAuto_b295a9dd => 'Announcement not found';

  @override
  String get l10nAuto_03d06583 =>
      'Please open the original link for full details.';

  @override
  String get l10nAuto_1c0f8442 => 'View Original Post';

  @override
  String get l10nAuto_1ee83c2c => 'Attachments';

  @override
  String l10nAuto_9dac235e(Object p0) {
    return '$p0 Unavailable';
  }

  @override
  String get l10nAuto_ec1bf88d =>
      'You are currently in Offline Mode because the school server is unavailable. Features that require live university server access are temporarily locked.';

  @override
  String get l10nAuto_120e376d => 'Back to Sign In';

  @override
  String get l10nAuto_65c1c580 => 'Link copied';

  @override
  String get l10nAuto_7077fed0 => 'Desktop site';

  @override
  String get l10nAuto_e7892ecc => 'Open in external browser';

  @override
  String get l10nAuto_2b354e68 => 'Exam Suite Panel';

  @override
  String get l10nAuto_54614be2 => 'Cancel';

  @override
  String get l10nAuto_2f707a52 => 'Back';

  @override
  String get l10nAuto_c6dcefc0 => 'Forward';

  @override
  String get l10nAuto_2efa7673 => 'Stop';

  @override
  String get l10nAuto_6d6aba0d => 'Search or type URL';

  @override
  String get l10nAuto_dfa53d52 => 'Clear';

  @override
  String get l10nAuto_b033ae52 => 'More options';

  @override
  String get l10nAuto_a247c22e => 'Signing in automatically...';

  @override
  String get webViewAutoLoginRollcall => 'Signing in to attendance...';

  @override
  String get webViewAutoLoginElearning => 'Signing in to E-Learning...';

  @override
  String get webViewConnectionLostTitle => 'Connection lost';

  @override
  String get webViewConnectionLostHint =>
      'Check your connection and reload this page';

  @override
  String get webViewReloadPage => 'Reload';

  @override
  String get l10nAuto_0fc95715 => 'Copy link';

  @override
  String get l10nAuto_99a6d0f3 => 'Failed to load document from GitHub';

  @override
  String l10nUi_eb36dc59(Object p0) {
    return 'What\'s New in Ikmu Plus $p0';
  }

  @override
  String get l10nUi_b18cdd38 => 'In Class';

  @override
  String l10nUi_f05525bf(Object p0, Object p1) {
    return '$p0/$p1 pts';
  }

  @override
  String l10nUi_10848bf1(Object p0) {
    return 'MQTT Error: $p0';
  }

  @override
  String l10nUi_c2f63eb3(Object p0) {
    return 'Auto-connect failed: $p0';
  }

  @override
  String l10nUi_a0e0c370(Object p0) {
    return 'Failed to load current question: $p0';
  }

  @override
  String l10nUi_8c33a398(Object p0) {
    return 'New question: $p0';
  }

  @override
  String l10nUi_da3fb5bb(Object p0) {
    return '$p0 questions';
  }

  @override
  String l10nUi_0624bdb8(Object p0) {
    return 'Failed to load calendar: $p0';
  }

  @override
  String get l10nUi_299874e1 => 'Event ID';

  @override
  String get l10nUi_5a5b17da => 'No class slots';

  @override
  String l10nUi_2f5dbae7(Object p0) {
    return 'Restored $p0 message(s) to Inbox';
  }

  @override
  String l10nUi_ebd7834b(Object p0) {
    return 'Moved $p0 message(s) to Inbox';
  }

  @override
  String get l10nUi_fb896629 => 'Add Star';

  @override
  String get l10nUi_df360c78 => 'Remove Star';

  @override
  String get l10nUi_363f6fc5 => 'Empty Permanently';

  @override
  String get l10nUi_4d2d110f => 'Trash emptied';

  @override
  String get l10nUi_73fe0b78 => 'Delete Permanently';

  @override
  String l10nUi_81219be8(Object p0) {
    return 'Permanently delete these $p0 message(s)? This cannot be undone.';
  }

  @override
  String get l10nUi_cb5835aa => 'This message is already in Inbox';

  @override
  String get l10nUi_af0f4fb1 => 'Moved to Inbox';

  @override
  String get l10nUi_c1e4edea => 'Restored to Inbox';

  @override
  String get l10nUi_b3b14a3e =>
      'Permanently delete this message? This cannot be undone.';

  @override
  String l10nUi_a1ac2163(Object p0) {
    return 'Failed to select file: $p0';
  }

  @override
  String l10nUi_f4035317(Object p0) {
    return 'Failed to load details: $p0';
  }

  @override
  String get l10nUi_d5ff8264 => 'View Sub-question Image';

  @override
  String get l10nUi_0c6fad5f => 'Quick Quiz Time\'s Up';

  @override
  String get l10nUi_39b4eae1 => 'Time\'s Up';

  @override
  String get l10nUi_ba0fcf69 => 'Confirm';

  @override
  String get l10nUi_eb9bcb5e => 'Quiz Completed';

  @override
  String get l10nUi_6fadade6 => 'Your answer has been received!';

  @override
  String get l10nUi_69a54f4b => 'Quick quiz answer submitted';

  @override
  String get l10nUi_242c3083 => 'Simulated live answer submitted!';

  @override
  String l10nUi_d95b05f9(Object p0) {
    return 'Question $p0 is unanswered';
  }

  @override
  String get l10nUi_17a9f597 => 'Submit exam?';

  @override
  String l10nUi_db722863(Object p0) {
    return '$p0 sub-questions in total. Cannot be modified after submission.';
  }

  @override
  String get l10nUi_6ca95591 => 'Please answer first';

  @override
  String get l10nUi_06dcba99 => 'Submit answer?';

  @override
  String get l10nUi_5ad48fcc => 'Answer sent';

  @override
  String get l10nUi_750fb373 => 'Question sent';

  @override
  String get l10nUi_42b71eab => 'Tap to view image question';

  @override
  String get l10nUi_a2fd3dfe => 'Or enter a custom answer';

  @override
  String get l10nUi_8ebb8847 => 'Please enter an answer';

  @override
  String get l10nUi_ba34bf4e => 'Submitting…';

  @override
  String get l10nUi_53c5b8b0 => 'Submit Answer';

  @override
  String l10nUi_45d1d843(Object p0) {
    return 'Failed to download image: $p0';
  }

  @override
  String get l10nUi_a505c442 =>
      'Notification permission not granted; background detection cannot send alerts.';

  @override
  String get l10nUi_3336f4b0 => 'Search course or instructor…';

  @override
  String get l10nUi_40a3aebf => 'Monitoring';

  @override
  String get l10nUi_ed5edd9b => 'Today\'s Schedule (Small)';

  @override
  String get l10nUi_59dadf9f => 'Questionnaire not found';

  @override
  String get l10nUi_939d5345 => 'Submit';

  @override
  String get l10nUi_cce4eb17 => 'No questions';

  @override
  String get l10nUi_7bceadff => 'Submitted!';

  @override
  String get l10nUi_41a99f5e => 'Submission failed';

  @override
  String l10nUi_c7c3cd65(Object p0) {
    return 'Select up to $p0';
  }

  @override
  String get l10nUi_5c6684fd => 'Enter your answer…';

  @override
  String get l10nUi_4943c71f => 'Previous';

  @override
  String get l10nUi_1b9ef06e => 'Submit Quiz';

  @override
  String get l10nUi_7fc1df17 => 'Next';

  @override
  String get irsExamAnswersSent => 'Exam answers sent';

  @override
  String get irsNotClassTimeTitle => 'Not Class Time';

  @override
  String get irsNotClassTimeSubtitle => 'Please reconnect during class time.';

  @override
  String get irsRecheck => 'Recheck';

  @override
  String irsScoreLabel(Object myScore, Object totalScore) {
    return 'Score: $myScore / $totalScore';
  }

  @override
  String get irsNotAnswered => 'Not answered';

  @override
  String get irsAnswerNotReleased => 'Not released';

  @override
  String get irsCorrect => 'Correct';

  @override
  String get irsWrong => 'Incorrect';

  @override
  String irsMyAnswerPrefix(Object answer) {
    return 'My answer: $answer';
  }

  @override
  String irsExamDetailTitle(Object count) {
    return 'Quiz Details ($count questions)';
  }

  @override
  String get irsStdAnswerNotReleased => 'Standard answer not released yet';

  @override
  String get irsCorrectAnswer => 'Correct answer';

  @override
  String get irsMyAnswer => 'My answer';

  @override
  String irsStdAnswerPrefix(Object answer) {
    return 'Standard answer: $answer';
  }

  @override
  String irsContainsImage(Object path) {
    return 'Image: $path';
  }

  @override
  String get irsFillInBlank => 'Fill-in-the-blank';

  @override
  String get irsImagePreview => 'Image Preview';

  @override
  String get irsImageLoadFailed => 'Failed to load image';

  @override
  String get irsRequiredField => 'Required';

  @override
  String irsProgressLabel(Object current, Object total) {
    return 'Progress: $current / $total';
  }

  @override
  String get calendarTypeAssignment => 'Assignment';

  @override
  String get calendarTypeMeeting => 'Meeting';

  @override
  String get calendarTypeHoliday => 'Holiday';

  @override
  String get calendarTypeEvent => 'Event';

  @override
  String get calendarBasicInfo => 'Basic Info';

  @override
  String get calendarTime => 'Time';

  @override
  String get calendarLocation => 'Location';

  @override
  String get calendarType => 'Type';

  @override
  String get calendarAllDay => 'All-day event';

  @override
  String get calendarYes => 'Yes';

  @override
  String get calendarDescription => 'Description';

  @override
  String get calendarSystemInfo => 'System Info';

  @override
  String get calendarSerialNo => 'Serial No.';

  @override
  String get calendarColorCode => 'Color Code';

  @override
  String get mailDeselectAll => 'Deselect All';

  @override
  String get mailTrashBannerHint =>
      'Messages in Trash can be opened or selected to restore to Inbox.';

  @override
  String get mailEmptyTrashConfirm =>
      'Permanently delete all messages in Trash? This action cannot be undone.';

  @override
  String get mailEmptyTrashNow => 'Empty Trash Now';

  @override
  String permNeedEnableTitle(Object permissionName) {
    return 'Enable $permissionName';
  }

  @override
  String permNeedEnableBody(Object permissionName) {
    return 'You previously denied this permission. Please open App Settings and enable \"$permissionName\" manually, then return to the app.';
  }

  @override
  String get routeLoadFailed => 'Failed to load page';

  @override
  String get routeBackHome => 'Back to Home';

  @override
  String get campusLinkWacTitle => 'KMU Portal (WAC)';

  @override
  String get campusLinkWacSubtitle =>
      'Course selection, grades, leave & academic services';

  @override
  String get campusLinkElearningTitle => 'KMU E-Learning';

  @override
  String get campusLinkElearningSubtitle =>
      'Course materials, assignments, quizzes & announcements';

  @override
  String irsAnswerConfirmPrefix(Object answer) {
    return 'Answer: $answer';
  }

  @override
  String get homeGuestUser => 'Test User';

  @override
  String get mailUndo => 'Undo';

  @override
  String get mailPinShortcutTitle => 'Add to Home Screen';

  @override
  String get mailPinShortcutRequested =>
      'KMU Mail shortcut request sent. Please confirm on your home screen.';

  @override
  String get mailPinShortcutUnsupported =>
      'This launcher does not support pinning shortcuts.';

  @override
  String get loginSlowOfflineHint =>
      'School server is responding slowly. You can enter offline mode while sign-in continues in the background.';

  @override
  String get evaluationTitle => 'Teaching Evaluation';

  @override
  String get mailSelectConversation => 'Select a conversation';

  @override
  String get mailSelectConversationHint =>
      'Choose a message from the list to read it here';

  @override
  String webViewDownloadStarted(Object fileName) {
    return 'Downloading: $fileName';
  }

  @override
  String webViewDownloadCompleted(Object fileName) {
    return 'Downloaded to Downloads: $fileName';
  }

  @override
  String webViewDownloadFailed(Object fileName) {
    return 'Download failed: $fileName';
  }
}
