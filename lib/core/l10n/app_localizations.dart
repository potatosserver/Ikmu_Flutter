import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ikmu Plus'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kaohsiung Medical University Mobile Portal'**
  String get appSubtitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navIrs.
  ///
  /// In en, this message translates to:
  /// **'IRS'**
  String get navIrs;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLater;

  /// No description provided for @commonOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get commonOpenSettings;

  /// No description provided for @homeWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String homeWelcomeBack(String name);

  /// No description provided for @homeStudentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID: {id}'**
  String homeStudentId(String id);

  /// No description provided for @homeWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Kaohsiung Weather'**
  String get homeWeatherTitle;

  /// No description provided for @homeWeatherLocation.
  ///
  /// In en, this message translates to:
  /// **'Sanmin Dist., Kaohsiung · KMU Campus'**
  String get homeWeatherLocation;

  /// No description provided for @homeWeatherHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get homeWeatherHumidity;

  /// No description provided for @homeWeatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get homeWeatherWind;

  /// No description provided for @homeWeatherFeelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get homeWeatherFeelsLike;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeActionLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get homeActionLinks;

  /// No description provided for @homeActionNews.
  ///
  /// In en, this message translates to:
  /// **'Latest News'**
  String get homeActionNews;

  /// No description provided for @homeActionMail.
  ///
  /// In en, this message translates to:
  /// **'KMU Mail'**
  String get homeActionMail;

  /// No description provided for @homeActionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeActionSettings;

  /// No description provided for @settingsGroupAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get settingsGroupAppearance;

  /// No description provided for @settingsGroupGeneral.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsGroupGeneral;

  /// No description provided for @settingsGroupRemindersAndPerms.
  ///
  /// In en, this message translates to:
  /// **'Reminders & Permissions'**
  String get settingsGroupRemindersAndPerms;

  /// No description provided for @settingsAboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Ikmu Plus'**
  String get settingsAboutApp;

  /// No description provided for @settingsIrsBgEmptyShort.
  ///
  /// In en, this message translates to:
  /// **'No courses'**
  String get settingsIrsBgEmptyShort;

  /// No description provided for @settingsIrsBgCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String settingsIrsBgCountShort(int count);

  /// No description provided for @settingsClearCacheCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String settingsClearCacheCountShort(int count);

  /// No description provided for @settingsClearCacheEmptyShort.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get settingsClearCacheEmptyShort;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageZh.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get settingsLanguageZh;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsGroupIrs.
  ///
  /// In en, this message translates to:
  /// **'IRS & Notifications'**
  String get settingsGroupIrs;

  /// No description provided for @settingsIrsSmartRecommend.
  ///
  /// In en, this message translates to:
  /// **'Smart Course Recommendation'**
  String get settingsIrsSmartRecommend;

  /// No description provided for @settingsIrsSmartRecommendDesc.
  ///
  /// In en, this message translates to:
  /// **'Suggest in-progress classes based on schedule when opening IRS'**
  String get settingsIrsSmartRecommendDesc;

  /// No description provided for @settingsIrsBgDetect.
  ///
  /// In en, this message translates to:
  /// **'Background Auto-Detection'**
  String get settingsIrsBgDetect;

  /// No description provided for @settingsIrsBgDetectOff.
  ///
  /// In en, this message translates to:
  /// **'Detect new IRS questions for selected courses in background'**
  String get settingsIrsBgDetectOff;

  /// No description provided for @settingsIrsBgDetectEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enabled · No courses selected'**
  String get settingsIrsBgDetectEmpty;

  /// No description provided for @settingsIrsBgDetectCount.
  ///
  /// In en, this message translates to:
  /// **'Enabled · Monitoring {count} course(s)'**
  String settingsIrsBgDetectCount(int count);

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get settingsPermissions;

  /// No description provided for @settingsPermissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage notification & battery optimization permissions'**
  String get settingsPermissionsDesc;

  /// No description provided for @settingsGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsGroupAccount;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get settingsResetPassword;

  /// No description provided for @settingsResetPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Send password reset email to your backup email'**
  String get settingsResetPasswordDesc;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsLogoutConfirmTitle;

  /// No description provided for @settingsLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out? This will also clear your local schedule cache, home screen schedule widgets, and IRS monitored courses.'**
  String get settingsLogoutConfirmBody;

  /// No description provided for @settingsGroupStorage.
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get settingsGroupStorage;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get settingsClearCacheCalculating;

  /// No description provided for @settingsClearCacheCount.
  ///
  /// In en, this message translates to:
  /// **'Cached items: {count}'**
  String settingsClearCacheCount(int count);

  /// No description provided for @settingsClearCacheEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cached data'**
  String get settingsClearCacheEmpty;

  /// No description provided for @settingsClearCacheConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will clear cached schedules, calendar events, announcements, and KMU Mail. Your sign-in session and preferences will remain intact.'**
  String get settingsClearCacheConfirmBody;

  /// No description provided for @settingsClearCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsClearCacheDone;

  /// No description provided for @settingsGroupAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsGroupAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTerms;

  /// No description provided for @resetPwConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password Reset'**
  String get resetPwConfirmTitle;

  /// No description provided for @resetPwConfirmHeadline.
  ///
  /// In en, this message translates to:
  /// **'Send a password reset request for account \"{userId}\"?'**
  String resetPwConfirmHeadline(String userId);

  /// No description provided for @resetPwConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'A reset email will be sent to your registered backup external email on MyKMU (valid for 1 hour).'**
  String get resetPwConfirmBody;

  /// No description provided for @resetPwConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reset'**
  String get resetPwConfirmAction;

  /// No description provided for @resetPwSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Email Sent'**
  String get resetPwSentTitle;

  /// No description provided for @resetPwSentHeadline.
  ///
  /// In en, this message translates to:
  /// **'Notification email sent!'**
  String get resetPwSentHeadline;

  /// No description provided for @resetPwSentBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your backup external email inbox and follow the instructions to reset your password (valid for 1 hour).'**
  String get resetPwSentBody;

  /// No description provided for @permGrantButton.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get permGrantButton;

  /// No description provided for @permSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get permSkipButton;

  /// No description provided for @permGrantedLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorized'**
  String get permGrantedLabel;

  /// No description provided for @permSkippedLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipped for now'**
  String get permSkippedLabel;

  /// No description provided for @permGrantNow.
  ///
  /// In en, this message translates to:
  /// **'Grant now'**
  String get permGrantNow;

  /// No description provided for @permNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get permNotifTitle;

  /// No description provided for @permNotifDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive instant alerts when selected courses publish new IRS questions in the background, and tap to jump right to the answer page.'**
  String get permNotifDesc;

  /// No description provided for @permBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow Background Activity'**
  String get permBatteryTitle;

  /// No description provided for @permBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Exempt Ikmu Plus from battery optimization so Android does not pause IRS question detection while the app is in the background.'**
  String get permBatteryDesc;

  /// No description provided for @permSkipNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip Notification Permission?'**
  String get permSkipNotifTitle;

  /// No description provided for @permSkipNotifDesc.
  ///
  /// In en, this message translates to:
  /// **'Without notifications, you won\'t be alerted when new IRS questions arrive in the background. You can enable it anytime in Settings → Permissions.'**
  String get permSkipNotifDesc;

  /// No description provided for @permSkipBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip Battery Optimization Exemption?'**
  String get permSkipBatteryTitle;

  /// No description provided for @permSkipBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Without exemption, Android may pause background IRS detection during sleep. You can enable it anytime in Settings → Permissions.'**
  String get permSkipBatteryDesc;

  /// No description provided for @permSkipConfirm.
  ///
  /// In en, this message translates to:
  /// **'Skip Anyway'**
  String get permSkipConfirm;

  /// No description provided for @irsBgPageTitle.
  ///
  /// In en, this message translates to:
  /// **'IRS Background Auto-Detection'**
  String get irsBgPageTitle;

  /// No description provided for @irsBgPermsReady.
  ///
  /// In en, this message translates to:
  /// **'Background permissions are ready'**
  String get irsBgPermsReady;

  /// No description provided for @irsBgPermsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Permissions required for reliable alerts'**
  String get irsBgPermsNeeded;

  /// No description provided for @irsBgViewPerms.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get irsBgViewPerms;

  /// No description provided for @irsBgSetupPerms.
  ///
  /// In en, this message translates to:
  /// **'Authorize'**
  String get irsBgSetupPerms;

  /// No description provided for @irsBgPermNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get irsBgPermNotif;

  /// No description provided for @irsBgPermBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery Exemption'**
  String get irsBgPermBattery;

  /// No description provided for @irsBgStatusGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get irsBgStatusGranted;

  /// No description provided for @irsBgStatusDenied.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get irsBgStatusDenied;

  /// No description provided for @irsBgMasterSwitch.
  ///
  /// In en, this message translates to:
  /// **'Enable Background Auto-Detection'**
  String get irsBgMasterSwitch;

  /// No description provided for @irsBgSelectCoursesHeader.
  ///
  /// In en, this message translates to:
  /// **'Courses to Monitor ({count} selected)'**
  String irsBgSelectCoursesHeader(int count);

  /// No description provided for @irsBgClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get irsBgClearAll;

  /// No description provided for @irsBgEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No IRS courses available'**
  String get irsBgEmptyTitle;

  /// No description provided for @irsBgEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your KMU account and tap refresh to load courses.'**
  String get irsBgEmptyDesc;

  /// No description provided for @irsBgTeacherPrefix.
  ///
  /// In en, this message translates to:
  /// **'Instructor: {name}'**
  String irsBgTeacherPrefix(String name);

  /// No description provided for @irsBgFooterHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: Monitoring activates automatically from 5 minutes before class until 5 minutes after class, staying idle outside class hours and ignoring old retained questions.'**
  String get irsBgFooterHint;

  /// No description provided for @irsBgActiveCount.
  ///
  /// In en, this message translates to:
  /// **'Monitoring · {active} in-class ({total} selected)'**
  String irsBgActiveCount(int active, int total);

  /// No description provided for @irsBgStandbyCount.
  ///
  /// In en, this message translates to:
  /// **'Standby · Auto-starts 5 min before class ({total} selected)'**
  String irsBgStandbyCount(int total);

  /// No description provided for @loginAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Student / Employee ID'**
  String get loginAccountLabel;

  /// No description provided for @loginAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your ID'**
  String get loginAccountRequired;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @loginRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get loginRememberMe;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginSignIn;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No schedule data'**
  String get scheduleEmptyTitle;

  /// No description provided for @scheduleEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh or switch semester'**
  String get scheduleEmptyDesc;

  /// No description provided for @scheduleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load schedule'**
  String get scheduleLoadFailed;

  /// No description provided for @scheduleDayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get scheduleDayMon;

  /// No description provided for @scheduleDayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get scheduleDayTue;

  /// No description provided for @scheduleDayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get scheduleDayWed;

  /// No description provided for @scheduleDayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get scheduleDayThu;

  /// No description provided for @scheduleDayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get scheduleDayFri;

  /// No description provided for @scheduleDaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get scheduleDaySat;

  /// No description provided for @scheduleDaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get scheduleDaySun;

  /// No description provided for @schedulePeriodCol.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get schedulePeriodCol;

  /// No description provided for @scheduleSwitchSemester.
  ///
  /// In en, this message translates to:
  /// **'Switch semester'**
  String get scheduleSwitchSemester;

  /// No description provided for @scheduleExportImage.
  ///
  /// In en, this message translates to:
  /// **'Export schedule image'**
  String get scheduleExportImage;

  /// No description provided for @scheduleExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Schedule image saved to gallery'**
  String get scheduleExportSuccess;

  /// No description provided for @scheduleExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export schedule image'**
  String get scheduleExportFailed;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarDay;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get calendarNoEvents;

  /// No description provided for @calendarAddEventTodo.
  ///
  /// In en, this message translates to:
  /// **'Adding events is coming soon'**
  String get calendarAddEventTodo;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get profileIdLabel;

  /// No description provided for @profileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRoleLabel;

  /// No description provided for @profileStudentRole.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get profileStudentRole;

  /// No description provided for @classroomAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get classroomAll;

  /// No description provided for @irsTitle.
  ///
  /// In en, this message translates to:
  /// **'IRS Quiz'**
  String get irsTitle;

  /// No description provided for @irsRealtimeSettings.
  ///
  /// In en, this message translates to:
  /// **'Live Quiz Setup'**
  String get irsRealtimeSettings;

  /// No description provided for @irsSelectCourse.
  ///
  /// In en, this message translates to:
  /// **'Select Course'**
  String get irsSelectCourse;

  /// No description provided for @irsSelectTeacher.
  ///
  /// In en, this message translates to:
  /// **'Select Instructor'**
  String get irsSelectTeacher;

  /// No description provided for @irsRealtimeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Live Quiz'**
  String get irsRealtimeQuiz;

  /// No description provided for @irsSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a course and instructor first'**
  String get irsSelectPrompt;

  /// No description provided for @irsQuestionnaireList.
  ///
  /// In en, this message translates to:
  /// **'Questionnaires'**
  String get irsQuestionnaireList;

  /// No description provided for @irsNoQuestionnaires.
  ///
  /// In en, this message translates to:
  /// **'No questionnaires available'**
  String get irsNoQuestionnaires;

  /// No description provided for @irsPullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh or try again later'**
  String get irsPullToRefresh;

  /// No description provided for @irsHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get irsHistoryTooltip;

  /// No description provided for @irsAutoDetectTooltip.
  ///
  /// In en, this message translates to:
  /// **'Background auto-detection'**
  String get irsAutoDetectTooltip;

  /// No description provided for @irsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'IRS History'**
  String get irsHistoryTitle;

  /// No description provided for @irsHistoryAnswerTab.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get irsHistoryAnswerTab;

  /// No description provided for @irsHistoryAskTab.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get irsHistoryAskTab;

  /// No description provided for @irsConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get irsConnected;

  /// No description provided for @irsSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get irsSubscribed;

  /// No description provided for @irsDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get irsDisconnected;

  /// No description provided for @irsConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get irsConnecting;

  /// No description provided for @irsSmartRecommendTitle.
  ///
  /// In en, this message translates to:
  /// **'In Class Now'**
  String get irsSmartRecommendTitle;

  /// No description provided for @irsSmartRecommendAction.
  ///
  /// In en, this message translates to:
  /// **'Quick Select'**
  String get irsSmartRecommendAction;

  /// No description provided for @irsSmartRecommendBanner.
  ///
  /// In en, this message translates to:
  /// **'Recommended by schedule (tap to select)'**
  String get irsSmartRecommendBanner;

  /// No description provided for @irsManualConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get irsManualConnect;

  /// No description provided for @irsWaitingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Waiting for instructor to send a question...'**
  String get irsWaitingQuestion;

  /// No description provided for @irsUnscored.
  ///
  /// In en, this message translates to:
  /// **'Unscored'**
  String get irsUnscored;

  /// No description provided for @irsHistoryRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'IRS Answer Record'**
  String get irsHistoryRecordTitle;

  /// No description provided for @irsHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} record(s)'**
  String irsHistoryCount(int count);

  /// No description provided for @irsHistoryNoAnswers.
  ///
  /// In en, this message translates to:
  /// **'No answer records'**
  String get irsHistoryNoAnswers;

  /// No description provided for @irsHistoryNoAsks.
  ///
  /// In en, this message translates to:
  /// **'No question records'**
  String get irsHistoryNoAsks;

  /// No description provided for @irsPaperFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Question Quiz ({count} Qs)'**
  String irsPaperFillTitle(int count);

  /// No description provided for @irsPaperFillTitleMax.
  ///
  /// In en, this message translates to:
  /// **'Multi-Question Quiz (Max {count})'**
  String irsPaperFillTitleMax(int count);

  /// No description provided for @irsPaperFillAutoSubmitRemaining.
  ///
  /// In en, this message translates to:
  /// **'Auto-submit in {seconds}s'**
  String irsPaperFillAutoSubmitRemaining(int seconds);

  /// No description provided for @irsPaperFillInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter answer for Q{index}'**
  String irsPaperFillInputHint(int index);

  /// No description provided for @irsPaperFillInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer for Q{index}'**
  String irsPaperFillInputLabel(int index);

  /// No description provided for @irsPaperFillAddQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add Question'**
  String get irsPaperFillAddQuestion;

  /// No description provided for @irsPaperFillRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get irsPaperFillRemoveQuestion;

  /// No description provided for @irsPaperFillSubmitAuto.
  ///
  /// In en, this message translates to:
  /// **'Submit Answers (Auto-submits on timeout)'**
  String get irsPaperFillSubmitAuto;

  /// No description provided for @irsPaperFillSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Answers'**
  String get irsPaperFillSubmit;

  /// No description provided for @irsPaperFillConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Multi-Question Answers?'**
  String get irsPaperFillConfirmTitle;

  /// No description provided for @irsPaperFillConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} question(s) answered. You cannot modify answers after submitting.'**
  String irsPaperFillConfirmBody(int total, int filled);

  /// No description provided for @irsPaperFillConfirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get irsPaperFillConfirmSubmit;

  /// No description provided for @irsPaperFillTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Time\'s Up'**
  String get irsPaperFillTimeoutTitle;

  /// No description provided for @irsPaperFillTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers have been submitted automatically.'**
  String get irsPaperFillTimeoutBody;

  /// No description provided for @irsPaperFillSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Answers submitted'**
  String get irsPaperFillSubmitSuccess;

  /// No description provided for @irsPaperFillSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit answers. Please try again.'**
  String get irsPaperFillSubmitFailed;

  /// No description provided for @autoLoginSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing you in automatically...'**
  String get autoLoginSigningIn;

  /// No description provided for @autoLoginChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking sign-in status...'**
  String get autoLoginChecking;

  /// No description provided for @classReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Reminders'**
  String get classReminderTitle;

  /// No description provided for @classReminderGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-Class & In-Class Alerts'**
  String get classReminderGroupTitle;

  /// No description provided for @classReminderUnifiedHint.
  ///
  /// In en, this message translates to:
  /// **'In-class status automatically merges with IRS background monitoring into a single ongoing notification so your notification shade stays clean.'**
  String get classReminderUnifiedHint;

  /// No description provided for @classReminderCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-Class Countdown'**
  String get classReminderCountdownTitle;

  /// No description provided for @classReminderCountdownDesc.
  ///
  /// In en, this message translates to:
  /// **'Show minutes remaining until your next class starting 30 minutes beforehand'**
  String get classReminderCountdownDesc;

  /// No description provided for @classReminderTenMinTitle.
  ///
  /// In en, this message translates to:
  /// **'10-Minute Pre-Class Alert'**
  String get classReminderTenMinTitle;

  /// No description provided for @classReminderTenMinDesc.
  ///
  /// In en, this message translates to:
  /// **'Send a high-priority notification 10 minutes before each class starts'**
  String get classReminderTenMinDesc;

  /// No description provided for @classReminderInClassTitle.
  ///
  /// In en, this message translates to:
  /// **'In-Class Status Banner'**
  String get classReminderInClassTitle;

  /// No description provided for @classReminderInClassDesc.
  ///
  /// In en, this message translates to:
  /// **'Show current class & room during class hours (unified with IRS monitor when active)'**
  String get classReminderInClassDesc;

  /// No description provided for @settingsClassReminders.
  ///
  /// In en, this message translates to:
  /// **'Class Reminders'**
  String get settingsClassReminders;

  /// No description provided for @settingsClassRemindersSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} reminder(s) enabled'**
  String settingsClassRemindersSummary(int count);

  /// No description provided for @settingsClassRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsClassRemindersOff;

  /// No description provided for @setupWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Setup'**
  String get setupWizardTitle;

  /// No description provided for @setupWizardSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get setupWizardSkip;

  /// No description provided for @setupWizardBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get setupWizardBack;

  /// No description provided for @setupWizardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupWizardNext;

  /// No description provided for @setupWizardFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish & Start'**
  String get setupWizardFinish;

  /// No description provided for @setupWizardStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String setupWizardStepOf(int current, int total);

  /// No description provided for @setupStepPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Permissions'**
  String get setupStepPermTitle;

  /// No description provided for @setupStepPermSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications and background access so class reminders and IRS alerts arrive on time.'**
  String get setupStepPermSubtitle;

  /// No description provided for @setupPermOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'You can skip for now and adjust permissions anytime in Settings.'**
  String get setupPermOptionalNote;

  /// No description provided for @setupStepReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Reminder Preferences'**
  String get setupStepReminderTitle;

  /// No description provided for @setupStepReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically scheduled from your schedule. You can change these anytime in Settings.'**
  String get setupStepReminderSubtitle;

  /// No description provided for @setupStepIrsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically listens for live IRS quizzes only during selected class hours and stops after class.'**
  String get setupStepIrsSubtitle;

  /// No description provided for @setupStepIrsToggleDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect new IRS questions during class hours'**
  String get setupStepIrsToggleDesc;

  /// No description provided for @setupStepIrsSelectCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses to Monitor'**
  String get setupStepIrsSelectCourses;

  /// No description provided for @setupStepIrsNoCourses.
  ///
  /// In en, this message translates to:
  /// **'No IRS courses loaded yet. You can finish setup now and choose courses later in Settings → Background Auto-Detection.'**
  String get setupStepIrsNoCourses;

  /// No description provided for @irsBgSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search course or instructor…'**
  String get irsBgSearchHint;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit Ikmu Plus'**
  String get pressBackAgainToExit;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ikmu Plus'**
  String get welcomeTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Kaohsiung Medical University companion with schedule, smart class reminders, and live IRS quiz monitoring.'**
  String get welcomeMessage;

  /// No description provided for @welcomeFeatureSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get welcomeFeatureSchedule;

  /// No description provided for @welcomeFeatureIrs.
  ///
  /// In en, this message translates to:
  /// **'IRS Monitor'**
  String get welcomeFeatureIrs;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @settingsGroupReset.
  ///
  /// In en, this message translates to:
  /// **'Reset App'**
  String get settingsGroupReset;

  /// No description provided for @settingsViewWelcome.
  ///
  /// In en, this message translates to:
  /// **'View Welcome Page'**
  String get settingsViewWelcome;

  /// No description provided for @settingsClearAllData.
  ///
  /// In en, this message translates to:
  /// **'Clear All App Data'**
  String get settingsClearAllData;

  /// No description provided for @settingsClearAllDataDesc.
  ///
  /// In en, this message translates to:
  /// **'This will erase all app data and settings, restoring the app to its initial state.'**
  String get settingsClearAllDataDesc;

  /// No description provided for @settingsClearAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All App Data?'**
  String get settingsClearAllConfirmTitle;

  /// No description provided for @settingsClearAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will sign you out and permanently remove saved credentials, cached schedules, IRS monitored courses, class reminders, and all preferences. This action cannot be undone.'**
  String get settingsClearAllConfirmBody;

  /// No description provided for @settingsClearAllConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get settingsClearAllConfirmAction;

  /// No description provided for @settingsCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get settingsCheckUpdates;

  /// No description provided for @settingsOpenGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play Store'**
  String get settingsOpenGooglePlay;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get updateChecking;

  /// No description provided for @updateAlreadyLatest.
  ///
  /// In en, this message translates to:
  /// **'You\'re already on the latest version'**
  String get updateAlreadyLatest;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get updateCheckFailed;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get updateAvailableTitle;

  /// No description provided for @updateNewVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get updateNewVersionLabel;

  /// No description provided for @updateReleaseDetailsFallback.
  ///
  /// In en, this message translates to:
  /// **'A new version is available. Open GitHub to view release notes and download.'**
  String get updateReleaseDetailsFallback;

  /// No description provided for @updateOpenGithub.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub'**
  String get updateOpenGithub;

  /// No description provided for @mailTitle.
  ///
  /// In en, this message translates to:
  /// **'KMU Mail'**
  String get mailTitle;

  /// No description provided for @mailFoldersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get mailFoldersTooltip;

  /// No description provided for @mailSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in {folder}'**
  String mailSearchHint(String folder);

  /// No description provided for @mailFolderInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get mailFolderInbox;

  /// No description provided for @mailFolderStarred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get mailFolderStarred;

  /// No description provided for @mailFolderSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get mailFolderSent;

  /// No description provided for @mailFolderDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get mailFolderDrafts;

  /// No description provided for @mailFolderJunk.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get mailFolderJunk;

  /// No description provided for @mailFolderTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get mailFolderTrash;

  /// No description provided for @mailFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get mailFilterUnread;

  /// No description provided for @mailFilterStarred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get mailFilterStarred;

  /// No description provided for @mailFilterAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get mailFilterAttachments;

  /// No description provided for @mailComposeAction.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get mailComposeAction;

  /// No description provided for @mailComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get mailComposeTitle;

  /// No description provided for @mailSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get mailSendAction;

  /// No description provided for @mailAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get mailAttachFile;

  /// No description provided for @mailFromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get mailFromLabel;

  /// No description provided for @mailToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get mailToLabel;

  /// No description provided for @mailCcLabel.
  ///
  /// In en, this message translates to:
  /// **'Cc'**
  String get mailCcLabel;

  /// No description provided for @mailBccLabel.
  ///
  /// In en, this message translates to:
  /// **'Bcc'**
  String get mailBccLabel;

  /// No description provided for @mailDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get mailDateLabel;

  /// No description provided for @mailSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get mailSubjectHint;

  /// No description provided for @mailBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Compose email...'**
  String get mailBodyHint;

  /// No description provided for @mailNoSubject.
  ///
  /// In en, this message translates to:
  /// **'(No subject)'**
  String get mailNoSubject;

  /// No description provided for @mailYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get mailYesterday;

  /// No description provided for @mailEmptyFolder.
  ///
  /// In en, this message translates to:
  /// **'No emails in this folder'**
  String get mailEmptyFolder;

  /// No description provided for @mailLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more emails'**
  String get mailLoadMore;

  /// No description provided for @mailConnectFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to KMU Mail'**
  String get mailConnectFailedTitle;

  /// No description provided for @mailRecipientRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least one recipient'**
  String get mailRecipientRequired;

  /// No description provided for @mailSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get mailSentSuccess;

  /// No description provided for @mailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send email'**
  String get mailSendFailed;

  /// No description provided for @mailDeleted.
  ///
  /// In en, this message translates to:
  /// **'Email deleted'**
  String get mailDeleted;

  /// No description provided for @mailMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get mailMarkRead;

  /// No description provided for @mailMarkUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get mailMarkUnread;

  /// No description provided for @mailDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mailDeleteAction;

  /// No description provided for @mailReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get mailReplyAction;

  /// No description provided for @mailReplyAllAction.
  ///
  /// In en, this message translates to:
  /// **'Reply all'**
  String get mailReplyAllAction;

  /// No description provided for @mailForwardAction.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get mailForwardAction;

  /// No description provided for @mailViewHtml.
  ///
  /// In en, this message translates to:
  /// **'View HTML'**
  String get mailViewHtml;

  /// No description provided for @mailViewPlainText.
  ///
  /// In en, this message translates to:
  /// **'View plain text'**
  String get mailViewPlainText;

  /// No description provided for @mailAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get mailAttachmentsLabel;

  /// No description provided for @mailDownloadAttachment.
  ///
  /// In en, this message translates to:
  /// **'Download attachment'**
  String get mailDownloadAttachment;

  /// No description provided for @mailAttachmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Attachment saved'**
  String get mailAttachmentSaved;

  /// No description provided for @mailAttachmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Attachment unavailable'**
  String get mailAttachmentUnavailable;

  /// No description provided for @mailShowQuoted.
  ///
  /// In en, this message translates to:
  /// **'Show quoted text'**
  String get mailShowQuoted;

  /// No description provided for @mailHideQuoted.
  ///
  /// In en, this message translates to:
  /// **'Hide quoted text'**
  String get mailHideQuoted;

  /// No description provided for @mailDiscardDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Save draft?'**
  String get mailDiscardDraftTitle;

  /// No description provided for @mailDiscardDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Would you like to save this message as a draft before closing?'**
  String get mailDiscardDraftBody;

  /// No description provided for @mailDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get mailDiscardAction;

  /// No description provided for @mailSaveDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get mailSaveDraftAction;

  /// No description provided for @mailDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to drafts'**
  String get mailDraftSaved;

  /// No description provided for @mailSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mail Account Settings'**
  String get mailSettingsTitle;

  /// No description provided for @mailSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Defaults to your KMU login (u<ID>@kmu.edu.tw) with imap.kmu.edu.tw (993) and smtp.kmu.edu.tw (465). Customize below if you use a staff address or separate password.'**
  String get mailSettingsHint;

  /// No description provided for @mailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get mailAddressLabel;

  /// No description provided for @mailServerAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Server Settings (IMAP / SMTP)'**
  String get mailServerAdvanced;

  /// No description provided for @mailTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get mailTestConnection;

  /// No description provided for @mailSaveAndConnect.
  ///
  /// In en, this message translates to:
  /// **'Save & Connect'**
  String get mailSaveAndConnect;

  /// No description provided for @mailResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset Default'**
  String get mailResetDefault;

  /// No description provided for @mailSettingsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please enter both email and password'**
  String get mailSettingsIncomplete;

  /// No description provided for @mailTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'IMAP & SMTP connection succeeded'**
  String get mailTestSuccess;

  /// No description provided for @mailTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection test failed'**
  String get mailTestFailed;

  /// No description provided for @irsHistoryNoQuestionsYet.
  ///
  /// In en, this message translates to:
  /// **'No questions asked in this course yet'**
  String get irsHistoryNoQuestionsYet;

  /// No description provided for @irsHistorySelectCourseHint.
  ///
  /// In en, this message translates to:
  /// **'Select a course to view answer records'**
  String get irsHistorySelectCourseHint;

  /// No description provided for @irsBgSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get irsBgSelectAll;

  /// No description provided for @irsAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Instructor'**
  String get irsAskTitle;

  /// No description provided for @irsAskHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your question…'**
  String get irsAskHint;

  /// No description provided for @irsAskAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Ask Anonymously'**
  String get irsAskAnonymous;

  /// No description provided for @irsAskSend.
  ///
  /// In en, this message translates to:
  /// **'Send Question'**
  String get irsAskSend;

  /// No description provided for @irsAskSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get irsAskSending;

  /// No description provided for @mailSwipeSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe Actions'**
  String get mailSwipeSettingsTitle;

  /// No description provided for @mailSwipeCustomizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Swipe Actions'**
  String get mailSwipeCustomizeTitle;

  /// No description provided for @mailSwipeCustomizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose actions when swiping left or right on a message.'**
  String get mailSwipeCustomizeDesc;

  /// No description provided for @mailSwipeRight.
  ///
  /// In en, this message translates to:
  /// **'Swipe Right'**
  String get mailSwipeRight;

  /// No description provided for @mailSwipeLeft.
  ///
  /// In en, this message translates to:
  /// **'Swipe Left'**
  String get mailSwipeLeft;

  /// No description provided for @mailSwipeToggleRead.
  ///
  /// In en, this message translates to:
  /// **'Toggle Read / Unread'**
  String get mailSwipeToggleRead;

  /// No description provided for @mailSwipeToggleStar.
  ///
  /// In en, this message translates to:
  /// **'Toggle Star'**
  String get mailSwipeToggleStar;

  /// No description provided for @mailSwipeMoveToInbox.
  ///
  /// In en, this message translates to:
  /// **'Move to Inbox'**
  String get mailSwipeMoveToInbox;

  /// No description provided for @mailSwipeMoveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get mailSwipeMoveToTrash;

  /// No description provided for @mailSwipeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mailSwipeNone;

  /// No description provided for @l10nAuto_15728c7c.
  ///
  /// In en, this message translates to:
  /// **'Personal QR Code'**
  String get l10nAuto_15728c7c;

  /// No description provided for @l10nAuto_95438b77.
  ///
  /// In en, this message translates to:
  /// **'Next Class Today'**
  String get l10nAuto_95438b77;

  /// No description provided for @l10nAuto_89e9ba34.
  ///
  /// In en, this message translates to:
  /// **'KMU'**
  String get l10nAuto_89e9ba34;

  /// No description provided for @l10nAuto_4e66ec8e.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get l10nAuto_4e66ec8e;

  /// No description provided for @l10nAuto_83e113c3.
  ///
  /// In en, this message translates to:
  /// **'Accounts Center'**
  String get l10nAuto_83e113c3;

  /// No description provided for @l10nAuto_74aec809.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get l10nAuto_74aec809;

  /// No description provided for @l10nAuto_78c34204.
  ///
  /// In en, this message translates to:
  /// **'Student / Staff ID'**
  String get l10nAuto_78c34204;

  /// No description provided for @l10nAuto_461b58cf.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get l10nAuto_461b58cf;

  /// No description provided for @l10nAuto_b85a02fe.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get l10nAuto_b85a02fe;

  /// No description provided for @l10nAuto_d0b3084f.
  ///
  /// In en, this message translates to:
  /// **'KMU Email'**
  String get l10nAuto_d0b3084f;

  /// No description provided for @l10nAuto_edcee96a.
  ///
  /// In en, this message translates to:
  /// **'KMU Email (Google)'**
  String get l10nAuto_edcee96a;

  /// No description provided for @l10nAuto_09b3424a.
  ///
  /// In en, this message translates to:
  /// **'Security & Data'**
  String get l10nAuto_09b3424a;

  /// No description provided for @l10nAuto_297b4661.
  ///
  /// In en, this message translates to:
  /// **'Creator of Ikmu Plus'**
  String get l10nAuto_297b4661;

  /// No description provided for @l10nAuto_362561e5.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub Profile'**
  String get l10nAuto_362561e5;

  /// No description provided for @l10nAuto_9a476449.
  ///
  /// In en, this message translates to:
  /// **'Open Personal Website'**
  String get l10nAuto_9a476449;

  /// No description provided for @l10nAuto_8c2c017a.
  ///
  /// In en, this message translates to:
  /// **'CBT Guide'**
  String get l10nAuto_8c2c017a;

  /// No description provided for @l10nAuto_874cc141.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get l10nAuto_874cc141;

  /// No description provided for @l10nAuto_f16253a4.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get l10nAuto_f16253a4;

  /// No description provided for @l10nAuto_1e21fe37.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get l10nAuto_1e21fe37;

  /// No description provided for @l10nAuto_1a5ed0ee.
  ///
  /// In en, this message translates to:
  /// **'Smart Features'**
  String get l10nAuto_1a5ed0ee;

  /// No description provided for @l10nAuto_8434919f.
  ///
  /// In en, this message translates to:
  /// **'Exam Suite'**
  String get l10nAuto_8434919f;

  /// No description provided for @l10nAuto_75bb0ced.
  ///
  /// In en, this message translates to:
  /// **'Features, Reminders & Perms'**
  String get l10nAuto_75bb0ced;

  /// No description provided for @l10nAuto_87050f4d.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get l10nAuto_87050f4d;

  /// No description provided for @l10nAuto_26d1d318.
  ///
  /// In en, this message translates to:
  /// **'Student / Employee ID'**
  String get l10nAuto_26d1d318;

  /// No description provided for @l10nAuto_746bd0e9.
  ///
  /// In en, this message translates to:
  /// **'Please enter your ID'**
  String get l10nAuto_746bd0e9;

  /// No description provided for @l10nAuto_8bd8c307.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get l10nAuto_8bd8c307;

  /// No description provided for @l10nAuto_5edaa52b.
  ///
  /// In en, this message translates to:
  /// **'Disconnect IRS'**
  String get l10nAuto_5edaa52b;

  /// No description provided for @l10nAuto_ac39608c.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get l10nAuto_ac39608c;

  /// No description provided for @l10nAuto_5ab65111.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get l10nAuto_5ab65111;

  /// No description provided for @l10nAuto_f059dd67.
  ///
  /// In en, this message translates to:
  /// **'Loading courses...'**
  String get l10nAuto_f059dd67;

  /// No description provided for @l10nAuto_89a06393.
  ///
  /// In en, this message translates to:
  /// **'No details available'**
  String get l10nAuto_89a06393;

  /// No description provided for @l10nAuto_daf9b47a.
  ///
  /// In en, this message translates to:
  /// **'Course Code'**
  String get l10nAuto_daf9b47a;

  /// No description provided for @l10nAuto_6d412f28.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get l10nAuto_6d412f28;

  /// No description provided for @l10nAuto_59d227d4.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get l10nAuto_59d227d4;

  /// No description provided for @l10nAuto_9fdf78e6.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get l10nAuto_9fdf78e6;

  /// No description provided for @l10nAuto_126990fc.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get l10nAuto_126990fc;

  /// No description provided for @l10nAuto_165fbcee.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get l10nAuto_165fbcee;

  /// No description provided for @l10nAuto_f951c6f9.
  ///
  /// In en, this message translates to:
  /// **'Compact daily list'**
  String get l10nAuto_f951c6f9;

  /// No description provided for @l10nAuto_4392516d.
  ///
  /// In en, this message translates to:
  /// **'3-Day Schedule (Medium)'**
  String get l10nAuto_4392516d;

  /// No description provided for @l10nAuto_958401f7.
  ///
  /// In en, this message translates to:
  /// **'Today + next 2 days'**
  String get l10nAuto_958401f7;

  /// No description provided for @l10nAuto_3f363dc8.
  ///
  /// In en, this message translates to:
  /// **'5-Day Weekly Schedule (Large)'**
  String get l10nAuto_3f363dc8;

  /// No description provided for @l10nAuto_85bf03c8.
  ///
  /// In en, this message translates to:
  /// **'Full Mon–Fri timetable grid'**
  String get l10nAuto_85bf03c8;

  /// No description provided for @l10nAuto_77f2da3d.
  ///
  /// In en, this message translates to:
  /// **'Add Home Screen Widget'**
  String get l10nAuto_77f2da3d;

  /// No description provided for @l10nAuto_0ec06ff3.
  ///
  /// In en, this message translates to:
  /// **'KMU Mobile Schedule'**
  String get l10nAuto_0ec06ff3;

  /// No description provided for @l10nAuto_3b6585a4.
  ///
  /// In en, this message translates to:
  /// **'Credit Summary'**
  String get l10nAuto_3b6585a4;

  /// No description provided for @l10nAuto_6d10c91f.
  ///
  /// In en, this message translates to:
  /// **'MMMM yyyy'**
  String get l10nAuto_6d10c91f;

  /// No description provided for @l10nAuto_cd93d11d.
  ///
  /// In en, this message translates to:
  /// **'EEE, MMM d, yyyy'**
  String get l10nAuto_cd93d11d;

  /// No description provided for @l10nUi_ca5e8d48.
  ///
  /// In en, this message translates to:
  /// **'Restore to Inbox'**
  String get l10nUi_ca5e8d48;

  /// No description provided for @l10nUi_25226fcd.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get l10nUi_25226fcd;

  /// No description provided for @l10nUi_0acb6831.
  ///
  /// In en, this message translates to:
  /// **'Message permanently deleted'**
  String get l10nUi_0acb6831;

  /// No description provided for @l10nUi_43bd7c46.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get l10nUi_43bd7c46;

  /// No description provided for @l10nUi_fe788809.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to school server'**
  String get l10nUi_fe788809;

  /// No description provided for @l10nUi_0c830cfa.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get l10nUi_0c830cfa;

  /// No description provided for @l10nUi_cd0c8358.
  ///
  /// In en, this message translates to:
  /// **'No courses'**
  String get l10nUi_cd0c8358;

  /// No description provided for @l10nUi_4ed5f9a4.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get l10nUi_4ed5f9a4;

  /// No description provided for @l10nUi_308e00f0.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get l10nUi_308e00f0;

  /// No description provided for @l10nUi_6b078ba1.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get l10nUi_6b078ba1;

  /// No description provided for @l10nAuto_ed170098.
  ///
  /// In en, this message translates to:
  /// **'Inject Exam Suite panel on E-Learning'**
  String get l10nAuto_ed170098;

  /// No description provided for @l10nAuto_b64ca73b.
  ///
  /// In en, this message translates to:
  /// **'Smart features, class reminders & permissions'**
  String get l10nAuto_b64ca73b;

  /// No description provided for @l10nAuto_824b481f.
  ///
  /// In en, this message translates to:
  /// **'Account & info management'**
  String get l10nAuto_824b481f;

  /// No description provided for @l10nAuto_0e657c74.
  ///
  /// In en, this message translates to:
  /// **'Enter Offline Mode'**
  String get l10nAuto_0e657c74;

  /// No description provided for @l10nAuto_4083c833.
  ///
  /// In en, this message translates to:
  /// **'Please check your backup email and complete the reset within one hour.'**
  String get l10nAuto_4083c833;

  /// No description provided for @l10nAuto_a4bcabd3.
  ///
  /// In en, this message translates to:
  /// **'Enter your Student or Employee ID to receive a password reset email at your registered backup address. The link expires in one hour.'**
  String get l10nAuto_a4bcabd3;

  /// No description provided for @l10nAuto_cce4cce3.
  ///
  /// In en, this message translates to:
  /// **'Background auto-detection is currently active. Disconnecting will also stop background monitoring, and new quizzes will not trigger automatic notifications. Continue?'**
  String get l10nAuto_cce4cce3;

  /// No description provided for @l10nAuto_90e17999.
  ///
  /// In en, this message translates to:
  /// **'No courses loaded · Tap to reload'**
  String get l10nAuto_90e17999;

  /// No description provided for @l10nAuto_cb5bcc55.
  ///
  /// In en, this message translates to:
  /// **'Time: '**
  String get l10nAuto_cb5bcc55;

  /// No description provided for @l10nAuto_5f582762.
  ///
  /// In en, this message translates to:
  /// **'No instructors loaded · Tap to retry'**
  String get l10nAuto_5f582762;

  /// No description provided for @l10nAuto_4bce8c1c.
  ///
  /// In en, this message translates to:
  /// **'Syllabus'**
  String get l10nAuto_4bce8c1c;

  /// No description provided for @l10nAuto_8b1692be.
  ///
  /// In en, this message translates to:
  /// **'Textbooks'**
  String get l10nAuto_8b1692be;

  /// No description provided for @l10nAuto_a78ddf58.
  ///
  /// In en, this message translates to:
  /// **'Please long-press your home screen and add the Ikmu Plus widget manually.'**
  String get l10nAuto_a78ddf58;

  /// No description provided for @l10nUi_2e0700c1.
  ///
  /// In en, this message translates to:
  /// **'No active live quiz at the moment'**
  String get l10nUi_2e0700c1;

  /// No description provided for @l10nUi_10507b53.
  ///
  /// In en, this message translates to:
  /// **'Student Question'**
  String get l10nUi_10507b53;

  /// No description provided for @l10nUi_5f62e562.
  ///
  /// In en, this message translates to:
  /// **'Instructor Reply'**
  String get l10nUi_5f62e562;

  /// No description provided for @l10nUi_209696a1.
  ///
  /// In en, this message translates to:
  /// **'Quick quiz started, please answer!'**
  String get l10nUi_209696a1;

  /// No description provided for @l10nUi_9ddc2909.
  ///
  /// In en, this message translates to:
  /// **'No events today'**
  String get l10nUi_9ddc2909;

  /// No description provided for @l10nUi_35083da7.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get l10nUi_35083da7;

  /// No description provided for @l10nUi_0606deff.
  ///
  /// In en, this message translates to:
  /// **'Enjoy a relaxing day!'**
  String get l10nUi_0606deff;

  /// No description provided for @l10nUi_9d947ec4.
  ///
  /// In en, this message translates to:
  /// **'General Event'**
  String get l10nUi_9d947ec4;

  /// No description provided for @l10nUi_665dfc0c.
  ///
  /// In en, this message translates to:
  /// **'Seminar / Lecture'**
  String get l10nUi_665dfc0c;

  /// No description provided for @l10nUi_ee298bc6.
  ///
  /// In en, this message translates to:
  /// **'Campus Event'**
  String get l10nUi_ee298bc6;

  /// No description provided for @l10nUi_1bb8a985.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get l10nUi_1bb8a985;

  /// No description provided for @l10nUi_0d98c747.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get l10nUi_0d98c747;

  /// No description provided for @l10nUi_f2e04981.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get l10nUi_f2e04981;

  /// No description provided for @l10nAuto_87540dff.
  ///
  /// In en, this message translates to:
  /// **'In Class · {p0} min left'**
  String l10nAuto_87540dff(Object p0);

  /// No description provided for @l10nAuto_2493d9fc.
  ///
  /// In en, this message translates to:
  /// **'Next Class · in {p0} min'**
  String l10nAuto_2493d9fc(Object p0);

  /// No description provided for @l10nAuto_2590ff82.
  ///
  /// In en, this message translates to:
  /// **'Year {p0}'**
  String l10nAuto_2590ff82(Object p0);

  /// No description provided for @l10nAuto_f70d2f4b.
  ///
  /// In en, this message translates to:
  /// **'ID {p0}'**
  String l10nAuto_f70d2f4b(Object p0);

  /// No description provided for @l10nAuto_ec94de8e.
  ///
  /// In en, this message translates to:
  /// **'Copied {p0}'**
  String l10nAuto_ec94de8e(Object p0);

  /// No description provided for @l10nAuto_2990271e.
  ///
  /// In en, this message translates to:
  /// **'{p0} · Today'**
  String l10nAuto_2990271e(Object p0);

  /// No description provided for @l10nAuto_00c4327b.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} d ago'**
  String l10nAuto_00c4327b(Object p0, Object p1);

  /// No description provided for @l10nAuto_80776da1.
  ///
  /// In en, this message translates to:
  /// **'{p0} · {p1} mo ago'**
  String l10nAuto_80776da1(Object p0, Object p1);

  /// No description provided for @l10nAuto_17ad56a1.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get l10nAuto_17ad56a1;

  /// No description provided for @l10nAuto_20fd5acb.
  ///
  /// In en, this message translates to:
  /// **'Past Releases'**
  String get l10nAuto_20fd5acb;

  /// No description provided for @l10nAuto_dd3e9af9.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get l10nAuto_dd3e9af9;

  /// No description provided for @l10nAuto_a05ec2c7.
  ///
  /// In en, this message translates to:
  /// **'Storage & Cache'**
  String get l10nAuto_a05ec2c7;

  /// No description provided for @l10nAuto_a4ba287c.
  ///
  /// In en, this message translates to:
  /// **'Clearable Cache'**
  String get l10nAuto_a4ba287c;

  /// No description provided for @l10nAuto_64f8ef2a.
  ///
  /// In en, this message translates to:
  /// **'Clear All Cache'**
  String get l10nAuto_64f8ef2a;

  /// No description provided for @l10nAuto_0e850385.
  ///
  /// In en, this message translates to:
  /// **'Cache Items'**
  String get l10nAuto_0e850385;

  /// No description provided for @l10nAuto_023945a0.
  ///
  /// In en, this message translates to:
  /// **'Schedule & Catalog'**
  String get l10nAuto_023945a0;

  /// No description provided for @l10nAuto_c8a0258d.
  ///
  /// In en, this message translates to:
  /// **'Academic Calendar'**
  String get l10nAuto_c8a0258d;

  /// No description provided for @l10nAuto_a069b003.
  ///
  /// In en, this message translates to:
  /// **'Campus Info & News'**
  String get l10nAuto_a069b003;

  /// No description provided for @l10nAuto_198bd7c8.
  ///
  /// In en, this message translates to:
  /// **'Temporary Files'**
  String get l10nAuto_198bd7c8;

  /// No description provided for @l10nAuto_e15e3524.
  ///
  /// In en, this message translates to:
  /// **'Protected Data (Read-Only)'**
  String get l10nAuto_e15e3524;

  /// No description provided for @l10nAuto_436a1327.
  ///
  /// In en, this message translates to:
  /// **'Credentials & Session'**
  String get l10nAuto_436a1327;

  /// No description provided for @l10nAuto_ecc034a2.
  ///
  /// In en, this message translates to:
  /// **'Encrypted storage · cleared on sign out'**
  String get l10nAuto_ecc034a2;

  /// No description provided for @l10nAuto_45e0dae5.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get l10nAuto_45e0dae5;

  /// No description provided for @l10nAuto_963d51b4.
  ///
  /// In en, this message translates to:
  /// **'Preferences & Reminders'**
  String get l10nAuto_963d51b4;

  /// No description provided for @l10nAuto_217ec283.
  ///
  /// In en, this message translates to:
  /// **'Theme, language, IRS monitor list'**
  String get l10nAuto_217ec283;

  /// No description provided for @l10nAuto_0d4958a8.
  ///
  /// In en, this message translates to:
  /// **'KMU Blue'**
  String get l10nAuto_0d4958a8;

  /// No description provided for @l10nAuto_fc3520f3.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get l10nAuto_fc3520f3;

  /// No description provided for @l10nAuto_86a4dd2a.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get l10nAuto_86a4dd2a;

  /// No description provided for @l10nAuto_7c32cd2f.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get l10nAuto_7c32cd2f;

  /// No description provided for @l10nAuto_fec213f0.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get l10nAuto_fec213f0;

  /// No description provided for @l10nAuto_6336fe33.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get l10nAuto_6336fe33;

  /// No description provided for @l10nAuto_ea2eedad.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get l10nAuto_ea2eedad;

  /// No description provided for @l10nAuto_dd7e1e46.
  ///
  /// In en, this message translates to:
  /// **'Material You Dynamic Color'**
  String get l10nAuto_dd7e1e46;

  /// No description provided for @l10nAuto_2acf8c63.
  ///
  /// In en, this message translates to:
  /// **'Custom Seed Palette'**
  String get l10nAuto_2acf8c63;

  /// No description provided for @l10nAuto_257a4761.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get l10nAuto_257a4761;

  /// No description provided for @l10nAuto_7912639c.
  ///
  /// In en, this message translates to:
  /// **'Primary Surface'**
  String get l10nAuto_7912639c;

  /// No description provided for @l10nAuto_346639d1.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get l10nAuto_346639d1;

  /// No description provided for @l10nAuto_06ff5535.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get l10nAuto_06ff5535;

  /// No description provided for @l10nAuto_073c0d3f.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get l10nAuto_073c0d3f;

  /// No description provided for @l10nAuto_f7d858cd.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get l10nAuto_f7d858cd;

  /// No description provided for @l10nAuto_16b85380.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get l10nAuto_16b85380;

  /// No description provided for @l10nAuto_53353c4d.
  ///
  /// In en, this message translates to:
  /// **'Color Palette'**
  String get l10nAuto_53353c4d;

  /// No description provided for @l10nAuto_e1720e70.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper Dynamic Color'**
  String get l10nAuto_e1720e70;

  /// No description provided for @l10nAuto_7f6d2269.
  ///
  /// In en, this message translates to:
  /// **'Automatically match your system wallpaper'**
  String get l10nAuto_7f6d2269;

  /// No description provided for @l10nAuto_40b96d8d.
  ///
  /// In en, this message translates to:
  /// **'Preset Palettes'**
  String get l10nAuto_40b96d8d;

  /// No description provided for @l10nAuto_8a039c82.
  ///
  /// In en, this message translates to:
  /// **'{p0}My Schedule'**
  String l10nAuto_8a039c82(Object p0);

  /// No description provided for @l10nAuto_e4fc0e0e.
  ///
  /// In en, this message translates to:
  /// **'Semester {p0} · {p1} courses'**
  String l10nAuto_e4fc0e0e(Object p0, Object p1);

  /// No description provided for @l10nAuto_c8b68aed.
  ///
  /// In en, this message translates to:
  /// **'{p0} cr'**
  String l10nAuto_c8b68aed(Object p0);

  /// No description provided for @l10nAuto_0b5b575d.
  ///
  /// In en, this message translates to:
  /// **'{p0} courses'**
  String l10nAuto_0b5b575d(Object p0);

  /// No description provided for @l10nAuto_98ad5e37.
  ///
  /// In en, this message translates to:
  /// **'Total {p0} cr'**
  String l10nAuto_98ad5e37(Object p0);

  /// No description provided for @l10nAuto_a7d60b55.
  ///
  /// In en, this message translates to:
  /// **'Search announcements...'**
  String get l10nAuto_a7d60b55;

  /// No description provided for @l10nAuto_7020ab31.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get l10nAuto_7020ab31;

  /// No description provided for @l10nAuto_6fd085dc.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get l10nAuto_6fd085dc;

  /// No description provided for @l10nAuto_c1940568.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get l10nAuto_c1940568;

  /// No description provided for @l10nAuto_34741383.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get l10nAuto_34741383;

  /// No description provided for @l10nAuto_3d3798de.
  ///
  /// In en, this message translates to:
  /// **'No announcements found'**
  String get l10nAuto_3d3798de;

  /// No description provided for @l10nAuto_ee760d5d.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get l10nAuto_ee760d5d;

  /// No description provided for @l10nAuto_42514d05.
  ///
  /// In en, this message translates to:
  /// **'No saved announcements yet'**
  String get l10nAuto_42514d05;

  /// No description provided for @l10nAuto_471c3465.
  ///
  /// In en, this message translates to:
  /// **'No QR code found in the selected image'**
  String get l10nAuto_471c3465;

  /// No description provided for @l10nAuto_06e5e274.
  ///
  /// In en, this message translates to:
  /// **'Unable to read the selected image'**
  String get l10nAuto_06e5e274;

  /// No description provided for @l10nAuto_46152f50.
  ///
  /// In en, this message translates to:
  /// **'KMU Attendance'**
  String get l10nAuto_46152f50;

  /// No description provided for @l10nAuto_a4729e99.
  ///
  /// In en, this message translates to:
  /// **'KMU E-Learning'**
  String get l10nAuto_a4729e99;

  /// No description provided for @l10nAuto_169ae5d0.
  ///
  /// In en, this message translates to:
  /// **'Scanned Content'**
  String get l10nAuto_169ae5d0;

  /// No description provided for @l10nAuto_8697fb1f.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get l10nAuto_8697fb1f;

  /// No description provided for @l10nAuto_cedefc20.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get l10nAuto_cedefc20;

  /// No description provided for @l10nAuto_873d75c7.
  ///
  /// In en, this message translates to:
  /// **'Scan Attendance QR'**
  String get l10nAuto_873d75c7;

  /// No description provided for @l10nAuto_377ee1b6.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get l10nAuto_377ee1b6;

  /// No description provided for @l10nAuto_e0f3889c.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get l10nAuto_e0f3889c;

  /// No description provided for @l10nAuto_e70bb0ff.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get l10nAuto_e70bb0ff;

  /// No description provided for @l10nAuto_253caf61.
  ///
  /// In en, this message translates to:
  /// **'Unable to start camera'**
  String get l10nAuto_253caf61;

  /// No description provided for @l10nAuto_dd0d49b5.
  ///
  /// In en, this message translates to:
  /// **'Please allow camera access in system settings to scan QR codes.'**
  String get l10nAuto_dd0d49b5;

  /// No description provided for @l10nAuto_3ebbd119.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get l10nAuto_3ebbd119;

  /// No description provided for @l10nAuto_0d6ab349.
  ///
  /// In en, this message translates to:
  /// **'Point at KMU roll-call QR code to auto sign-in'**
  String get l10nAuto_0d6ab349;

  /// No description provided for @l10nAuto_c83372bc.
  ///
  /// In en, this message translates to:
  /// **'Scan from Gallery'**
  String get l10nAuto_c83372bc;

  /// No description provided for @l10nAuto_914c7020.
  ///
  /// In en, this message translates to:
  /// **'Add Quick Link'**
  String get l10nAuto_914c7020;

  /// No description provided for @l10nAuto_35d93833.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get l10nAuto_35d93833;

  /// No description provided for @l10nAuto_5b87c8b3.
  ///
  /// In en, this message translates to:
  /// **'e.g. KMU Library'**
  String get l10nAuto_5b87c8b3;

  /// No description provided for @l10nAuto_8307a946.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get l10nAuto_8307a946;

  /// No description provided for @l10nAuto_aa52605b.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get l10nAuto_aa52605b;

  /// No description provided for @l10nAuto_c5742048.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get l10nAuto_c5742048;

  /// No description provided for @l10nAuto_cf53b4db.
  ///
  /// In en, this message translates to:
  /// **'KMU Services'**
  String get l10nAuto_cf53b4db;

  /// No description provided for @l10nAuto_b7920475.
  ///
  /// In en, this message translates to:
  /// **'My Bookmarks'**
  String get l10nAuto_b7920475;

  /// No description provided for @l10nAuto_0ca846b7.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get l10nAuto_0ca846b7;

  /// No description provided for @l10nAuto_95b40002.
  ///
  /// In en, this message translates to:
  /// **'External browser'**
  String get l10nAuto_95b40002;

  /// No description provided for @l10nAuto_45c28f60.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get l10nAuto_45c28f60;

  /// No description provided for @l10nAuto_5a19c5d7.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get l10nAuto_5a19c5d7;

  /// No description provided for @l10nAuto_7ae6e65b.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get l10nAuto_7ae6e65b;

  /// No description provided for @l10nAuto_b295a9dd.
  ///
  /// In en, this message translates to:
  /// **'Announcement not found'**
  String get l10nAuto_b295a9dd;

  /// No description provided for @l10nAuto_03d06583.
  ///
  /// In en, this message translates to:
  /// **'Please open the original link for full details.'**
  String get l10nAuto_03d06583;

  /// No description provided for @l10nAuto_1c0f8442.
  ///
  /// In en, this message translates to:
  /// **'View Original Post'**
  String get l10nAuto_1c0f8442;

  /// No description provided for @l10nAuto_1ee83c2c.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get l10nAuto_1ee83c2c;

  /// No description provided for @l10nAuto_9dac235e.
  ///
  /// In en, this message translates to:
  /// **'{p0} Unavailable'**
  String l10nAuto_9dac235e(Object p0);

  /// No description provided for @l10nAuto_ec1bf88d.
  ///
  /// In en, this message translates to:
  /// **'You are currently in Offline Mode because the school server is unavailable. Features that require live university server access are temporarily locked.'**
  String get l10nAuto_ec1bf88d;

  /// No description provided for @l10nAuto_120e376d.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get l10nAuto_120e376d;

  /// No description provided for @l10nAuto_65c1c580.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get l10nAuto_65c1c580;

  /// No description provided for @l10nAuto_7077fed0.
  ///
  /// In en, this message translates to:
  /// **'Desktop site'**
  String get l10nAuto_7077fed0;

  /// No description provided for @l10nAuto_e7892ecc.
  ///
  /// In en, this message translates to:
  /// **'Open in external browser'**
  String get l10nAuto_e7892ecc;

  /// No description provided for @l10nAuto_2b354e68.
  ///
  /// In en, this message translates to:
  /// **'Exam Suite Panel'**
  String get l10nAuto_2b354e68;

  /// No description provided for @l10nAuto_54614be2.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get l10nAuto_54614be2;

  /// No description provided for @l10nAuto_2f707a52.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get l10nAuto_2f707a52;

  /// No description provided for @l10nAuto_c6dcefc0.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get l10nAuto_c6dcefc0;

  /// No description provided for @l10nAuto_2efa7673.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get l10nAuto_2efa7673;

  /// No description provided for @l10nAuto_6d6aba0d.
  ///
  /// In en, this message translates to:
  /// **'Search or type URL'**
  String get l10nAuto_6d6aba0d;

  /// No description provided for @l10nAuto_dfa53d52.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get l10nAuto_dfa53d52;

  /// No description provided for @l10nAuto_b033ae52.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get l10nAuto_b033ae52;

  /// No description provided for @l10nAuto_a247c22e.
  ///
  /// In en, this message translates to:
  /// **'Signing in automatically...'**
  String get l10nAuto_a247c22e;

  /// No description provided for @webViewAutoLoginRollcall.
  ///
  /// In en, this message translates to:
  /// **'Signing in to attendance...'**
  String get webViewAutoLoginRollcall;

  /// No description provided for @webViewAutoLoginElearning.
  ///
  /// In en, this message translates to:
  /// **'Signing in to E-Learning...'**
  String get webViewAutoLoginElearning;

  /// No description provided for @webViewConnectionLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get webViewConnectionLostTitle;

  /// No description provided for @webViewConnectionLostHint.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and reload this page'**
  String get webViewConnectionLostHint;

  /// No description provided for @webViewReloadPage.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get webViewReloadPage;

  /// No description provided for @l10nAuto_0fc95715.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get l10nAuto_0fc95715;

  /// No description provided for @l10nAuto_99a6d0f3.
  ///
  /// In en, this message translates to:
  /// **'Failed to load document from GitHub'**
  String get l10nAuto_99a6d0f3;

  /// No description provided for @l10nUi_eb36dc59.
  ///
  /// In en, this message translates to:
  /// **'What\'s New in Ikmu Plus {p0}'**
  String l10nUi_eb36dc59(Object p0);

  /// No description provided for @l10nUi_b18cdd38.
  ///
  /// In en, this message translates to:
  /// **'In Class'**
  String get l10nUi_b18cdd38;

  /// No description provided for @l10nUi_f05525bf.
  ///
  /// In en, this message translates to:
  /// **'{p0}/{p1} pts'**
  String l10nUi_f05525bf(Object p0, Object p1);

  /// No description provided for @l10nUi_10848bf1.
  ///
  /// In en, this message translates to:
  /// **'MQTT Error: {p0}'**
  String l10nUi_10848bf1(Object p0);

  /// No description provided for @l10nUi_c2f63eb3.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect failed: {p0}'**
  String l10nUi_c2f63eb3(Object p0);

  /// No description provided for @l10nUi_a0e0c370.
  ///
  /// In en, this message translates to:
  /// **'Failed to load current question: {p0}'**
  String l10nUi_a0e0c370(Object p0);

  /// No description provided for @l10nUi_8c33a398.
  ///
  /// In en, this message translates to:
  /// **'New question: {p0}'**
  String l10nUi_8c33a398(Object p0);

  /// No description provided for @l10nUi_da3fb5bb.
  ///
  /// In en, this message translates to:
  /// **'{p0} questions'**
  String l10nUi_da3fb5bb(Object p0);

  /// No description provided for @l10nUi_0624bdb8.
  ///
  /// In en, this message translates to:
  /// **'Failed to load calendar: {p0}'**
  String l10nUi_0624bdb8(Object p0);

  /// No description provided for @l10nUi_299874e1.
  ///
  /// In en, this message translates to:
  /// **'Event ID'**
  String get l10nUi_299874e1;

  /// No description provided for @l10nUi_5a5b17da.
  ///
  /// In en, this message translates to:
  /// **'No class slots'**
  String get l10nUi_5a5b17da;

  /// No description provided for @l10nUi_2f5dbae7.
  ///
  /// In en, this message translates to:
  /// **'Restored {p0} message(s) to Inbox'**
  String l10nUi_2f5dbae7(Object p0);

  /// No description provided for @l10nUi_ebd7834b.
  ///
  /// In en, this message translates to:
  /// **'Moved {p0} message(s) to Inbox'**
  String l10nUi_ebd7834b(Object p0);

  /// No description provided for @l10nUi_fb896629.
  ///
  /// In en, this message translates to:
  /// **'Add Star'**
  String get l10nUi_fb896629;

  /// No description provided for @l10nUi_df360c78.
  ///
  /// In en, this message translates to:
  /// **'Remove Star'**
  String get l10nUi_df360c78;

  /// No description provided for @l10nUi_363f6fc5.
  ///
  /// In en, this message translates to:
  /// **'Empty Permanently'**
  String get l10nUi_363f6fc5;

  /// No description provided for @l10nUi_4d2d110f.
  ///
  /// In en, this message translates to:
  /// **'Trash emptied'**
  String get l10nUi_4d2d110f;

  /// No description provided for @l10nUi_73fe0b78.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get l10nUi_73fe0b78;

  /// No description provided for @l10nUi_81219be8.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete these {p0} message(s)? This cannot be undone.'**
  String l10nUi_81219be8(Object p0);

  /// No description provided for @l10nUi_cb5835aa.
  ///
  /// In en, this message translates to:
  /// **'This message is already in Inbox'**
  String get l10nUi_cb5835aa;

  /// No description provided for @l10nUi_af0f4fb1.
  ///
  /// In en, this message translates to:
  /// **'Moved to Inbox'**
  String get l10nUi_af0f4fb1;

  /// No description provided for @l10nUi_c1e4edea.
  ///
  /// In en, this message translates to:
  /// **'Restored to Inbox'**
  String get l10nUi_c1e4edea;

  /// No description provided for @l10nUi_b3b14a3e.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete this message? This cannot be undone.'**
  String get l10nUi_b3b14a3e;

  /// No description provided for @l10nUi_a1ac2163.
  ///
  /// In en, this message translates to:
  /// **'Failed to select file: {p0}'**
  String l10nUi_a1ac2163(Object p0);

  /// No description provided for @l10nUi_f4035317.
  ///
  /// In en, this message translates to:
  /// **'Failed to load details: {p0}'**
  String l10nUi_f4035317(Object p0);

  /// No description provided for @l10nUi_d5ff8264.
  ///
  /// In en, this message translates to:
  /// **'View Sub-question Image'**
  String get l10nUi_d5ff8264;

  /// No description provided for @l10nUi_0c6fad5f.
  ///
  /// In en, this message translates to:
  /// **'Quick Quiz Time\'s Up'**
  String get l10nUi_0c6fad5f;

  /// No description provided for @l10nUi_39b4eae1.
  ///
  /// In en, this message translates to:
  /// **'Time\'s Up'**
  String get l10nUi_39b4eae1;

  /// No description provided for @l10nUi_ba0fcf69.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get l10nUi_ba0fcf69;

  /// No description provided for @l10nUi_eb9bcb5e.
  ///
  /// In en, this message translates to:
  /// **'Quiz Completed'**
  String get l10nUi_eb9bcb5e;

  /// No description provided for @l10nUi_6fadade6.
  ///
  /// In en, this message translates to:
  /// **'Your answer has been received!'**
  String get l10nUi_6fadade6;

  /// No description provided for @l10nUi_69a54f4b.
  ///
  /// In en, this message translates to:
  /// **'Quick quiz answer submitted'**
  String get l10nUi_69a54f4b;

  /// No description provided for @l10nUi_242c3083.
  ///
  /// In en, this message translates to:
  /// **'Simulated live answer submitted!'**
  String get l10nUi_242c3083;

  /// No description provided for @l10nUi_d95b05f9.
  ///
  /// In en, this message translates to:
  /// **'Question {p0} is unanswered'**
  String l10nUi_d95b05f9(Object p0);

  /// No description provided for @l10nUi_17a9f597.
  ///
  /// In en, this message translates to:
  /// **'Submit exam?'**
  String get l10nUi_17a9f597;

  /// No description provided for @l10nUi_db722863.
  ///
  /// In en, this message translates to:
  /// **'{p0} sub-questions in total. Cannot be modified after submission.'**
  String l10nUi_db722863(Object p0);

  /// No description provided for @l10nUi_6ca95591.
  ///
  /// In en, this message translates to:
  /// **'Please answer first'**
  String get l10nUi_6ca95591;

  /// No description provided for @l10nUi_06dcba99.
  ///
  /// In en, this message translates to:
  /// **'Submit answer?'**
  String get l10nUi_06dcba99;

  /// No description provided for @l10nUi_5ad48fcc.
  ///
  /// In en, this message translates to:
  /// **'Answer sent'**
  String get l10nUi_5ad48fcc;

  /// No description provided for @l10nUi_750fb373.
  ///
  /// In en, this message translates to:
  /// **'Question sent'**
  String get l10nUi_750fb373;

  /// No description provided for @l10nUi_42b71eab.
  ///
  /// In en, this message translates to:
  /// **'Tap to view image question'**
  String get l10nUi_42b71eab;

  /// No description provided for @l10nUi_a2fd3dfe.
  ///
  /// In en, this message translates to:
  /// **'Or enter a custom answer'**
  String get l10nUi_a2fd3dfe;

  /// No description provided for @l10nUi_8ebb8847.
  ///
  /// In en, this message translates to:
  /// **'Please enter an answer'**
  String get l10nUi_8ebb8847;

  /// No description provided for @l10nUi_ba34bf4e.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get l10nUi_ba34bf4e;

  /// No description provided for @l10nUi_53c5b8b0.
  ///
  /// In en, this message translates to:
  /// **'Submit Answer'**
  String get l10nUi_53c5b8b0;

  /// No description provided for @l10nUi_45d1d843.
  ///
  /// In en, this message translates to:
  /// **'Failed to download image: {p0}'**
  String l10nUi_45d1d843(Object p0);

  /// No description provided for @l10nUi_a505c442.
  ///
  /// In en, this message translates to:
  /// **'Notification permission not granted; background detection cannot send alerts.'**
  String get l10nUi_a505c442;

  /// No description provided for @l10nUi_3336f4b0.
  ///
  /// In en, this message translates to:
  /// **'Search course or instructor…'**
  String get l10nUi_3336f4b0;

  /// No description provided for @l10nUi_40a3aebf.
  ///
  /// In en, this message translates to:
  /// **'Monitoring'**
  String get l10nUi_40a3aebf;

  /// No description provided for @l10nUi_ed5edd9b.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule (Small)'**
  String get l10nUi_ed5edd9b;

  /// No description provided for @l10nUi_59dadf9f.
  ///
  /// In en, this message translates to:
  /// **'Questionnaire not found'**
  String get l10nUi_59dadf9f;

  /// No description provided for @l10nUi_939d5345.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get l10nUi_939d5345;

  /// No description provided for @l10nUi_cce4eb17.
  ///
  /// In en, this message translates to:
  /// **'No questions'**
  String get l10nUi_cce4eb17;

  /// No description provided for @l10nUi_7bceadff.
  ///
  /// In en, this message translates to:
  /// **'Submitted!'**
  String get l10nUi_7bceadff;

  /// No description provided for @l10nUi_41a99f5e.
  ///
  /// In en, this message translates to:
  /// **'Submission failed'**
  String get l10nUi_41a99f5e;

  /// No description provided for @l10nUi_c7c3cd65.
  ///
  /// In en, this message translates to:
  /// **'Select up to {p0}'**
  String l10nUi_c7c3cd65(Object p0);

  /// No description provided for @l10nUi_5c6684fd.
  ///
  /// In en, this message translates to:
  /// **'Enter your answer…'**
  String get l10nUi_5c6684fd;

  /// No description provided for @l10nUi_4943c71f.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get l10nUi_4943c71f;

  /// No description provided for @l10nUi_1b9ef06e.
  ///
  /// In en, this message translates to:
  /// **'Submit Quiz'**
  String get l10nUi_1b9ef06e;

  /// No description provided for @l10nUi_7fc1df17.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get l10nUi_7fc1df17;

  /// No description provided for @irsExamAnswersSent.
  ///
  /// In en, this message translates to:
  /// **'Exam answers sent'**
  String get irsExamAnswersSent;

  /// No description provided for @irsNotClassTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Class Time'**
  String get irsNotClassTimeTitle;

  /// No description provided for @irsNotClassTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please reconnect during class time.'**
  String get irsNotClassTimeSubtitle;

  /// No description provided for @irsRecheck.
  ///
  /// In en, this message translates to:
  /// **'Recheck'**
  String get irsRecheck;

  /// No description provided for @irsScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score: {myScore} / {totalScore}'**
  String irsScoreLabel(Object myScore, Object totalScore);

  /// No description provided for @irsNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get irsNotAnswered;

  /// No description provided for @irsAnswerNotReleased.
  ///
  /// In en, this message translates to:
  /// **'Not released'**
  String get irsAnswerNotReleased;

  /// No description provided for @irsCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get irsCorrect;

  /// No description provided for @irsWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get irsWrong;

  /// No description provided for @irsMyAnswerPrefix.
  ///
  /// In en, this message translates to:
  /// **'My answer: {answer}'**
  String irsMyAnswerPrefix(Object answer);

  /// No description provided for @irsExamDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Details ({count} questions)'**
  String irsExamDetailTitle(Object count);

  /// No description provided for @irsStdAnswerNotReleased.
  ///
  /// In en, this message translates to:
  /// **'Standard answer not released yet'**
  String get irsStdAnswerNotReleased;

  /// No description provided for @irsCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get irsCorrectAnswer;

  /// No description provided for @irsMyAnswer.
  ///
  /// In en, this message translates to:
  /// **'My answer'**
  String get irsMyAnswer;

  /// No description provided for @irsStdAnswerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Standard answer: {answer}'**
  String irsStdAnswerPrefix(Object answer);

  /// No description provided for @irsContainsImage.
  ///
  /// In en, this message translates to:
  /// **'Image: {path}'**
  String irsContainsImage(Object path);

  /// No description provided for @irsFillInBlank.
  ///
  /// In en, this message translates to:
  /// **'Fill-in-the-blank'**
  String get irsFillInBlank;

  /// No description provided for @irsImagePreview.
  ///
  /// In en, this message translates to:
  /// **'Image Preview'**
  String get irsImagePreview;

  /// No description provided for @irsImageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get irsImageLoadFailed;

  /// No description provided for @irsRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get irsRequiredField;

  /// No description provided for @irsProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress: {current} / {total}'**
  String irsProgressLabel(Object current, Object total);

  /// No description provided for @calendarTypeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get calendarTypeAssignment;

  /// No description provided for @calendarTypeMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get calendarTypeMeeting;

  /// No description provided for @calendarTypeHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get calendarTypeHoliday;

  /// No description provided for @calendarTypeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get calendarTypeEvent;

  /// No description provided for @calendarBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Info'**
  String get calendarBasicInfo;

  /// No description provided for @calendarTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get calendarTime;

  /// No description provided for @calendarLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get calendarLocation;

  /// No description provided for @calendarType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get calendarType;

  /// No description provided for @calendarAllDay.
  ///
  /// In en, this message translates to:
  /// **'All-day event'**
  String get calendarAllDay;

  /// No description provided for @calendarYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get calendarYes;

  /// No description provided for @calendarDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get calendarDescription;

  /// No description provided for @calendarSystemInfo.
  ///
  /// In en, this message translates to:
  /// **'System Info'**
  String get calendarSystemInfo;

  /// No description provided for @calendarSerialNo.
  ///
  /// In en, this message translates to:
  /// **'Serial No.'**
  String get calendarSerialNo;

  /// No description provided for @calendarColorCode.
  ///
  /// In en, this message translates to:
  /// **'Color Code'**
  String get calendarColorCode;

  /// No description provided for @mailDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get mailDeselectAll;

  /// No description provided for @mailTrashBannerHint.
  ///
  /// In en, this message translates to:
  /// **'Messages in Trash can be opened or selected to restore to Inbox.'**
  String get mailTrashBannerHint;

  /// No description provided for @mailEmptyTrashConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete all messages in Trash? This action cannot be undone.'**
  String get mailEmptyTrashConfirm;

  /// No description provided for @mailEmptyTrashNow.
  ///
  /// In en, this message translates to:
  /// **'Empty Trash Now'**
  String get mailEmptyTrashNow;

  /// No description provided for @permNeedEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable {permissionName}'**
  String permNeedEnableTitle(Object permissionName);

  /// No description provided for @permNeedEnableBody.
  ///
  /// In en, this message translates to:
  /// **'You previously denied this permission. Please open App Settings and enable \"{permissionName}\" manually, then return to the app.'**
  String permNeedEnableBody(Object permissionName);

  /// No description provided for @routeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load page'**
  String get routeLoadFailed;

  /// No description provided for @routeBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get routeBackHome;

  /// No description provided for @campusLinkWacTitle.
  ///
  /// In en, this message translates to:
  /// **'KMU Portal (WAC)'**
  String get campusLinkWacTitle;

  /// No description provided for @campusLinkWacSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Course selection, grades, leave & academic services'**
  String get campusLinkWacSubtitle;

  /// No description provided for @campusLinkElearningTitle.
  ///
  /// In en, this message translates to:
  /// **'KMU E-Learning'**
  String get campusLinkElearningTitle;

  /// No description provided for @campusLinkElearningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Course materials, assignments, quizzes & announcements'**
  String get campusLinkElearningSubtitle;

  /// No description provided for @irsAnswerConfirmPrefix.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String irsAnswerConfirmPrefix(Object answer);

  /// No description provided for @homeGuestUser.
  ///
  /// In en, this message translates to:
  /// **'Test User'**
  String get homeGuestUser;

  /// No description provided for @mailUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get mailUndo;

  /// No description provided for @mailPinShortcutTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Home Screen'**
  String get mailPinShortcutTitle;

  /// No description provided for @mailPinShortcutRequested.
  ///
  /// In en, this message translates to:
  /// **'KMU Mail shortcut request sent. Please confirm on your home screen.'**
  String get mailPinShortcutRequested;

  /// No description provided for @mailPinShortcutUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This launcher does not support pinning shortcuts.'**
  String get mailPinShortcutUnsupported;

  /// No description provided for @loginSlowOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'School server is responding slowly. You can enter offline mode while sign-in continues in the background.'**
  String get loginSlowOfflineHint;

  /// No description provided for @evaluationTitle.
  ///
  /// In en, this message translates to:
  /// **'Teaching Evaluation'**
  String get evaluationTitle;

  /// No description provided for @mailSelectConversation.
  ///
  /// In en, this message translates to:
  /// **'Select a conversation'**
  String get mailSelectConversation;

  /// No description provided for @mailSelectConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a message from the list to read it here'**
  String get mailSelectConversationHint;

  /// No description provided for @webViewDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {fileName}'**
  String webViewDownloadStarted(Object fileName);

  /// No description provided for @webViewDownloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Downloaded to Downloads: {fileName}'**
  String webViewDownloadCompleted(Object fileName);

  /// No description provided for @webViewDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {fileName}'**
  String webViewDownloadFailed(Object fileName);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
