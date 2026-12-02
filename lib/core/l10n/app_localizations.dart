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

  /// No description provided for @homeActionCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get homeActionCalendar;

  /// No description provided for @homeActionClassroom.
  ///
  /// In en, this message translates to:
  /// **'Classrooms'**
  String get homeActionClassroom;

  /// No description provided for @homeActionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get homeActionSchedule;

  /// No description provided for @homeActionIrs.
  ///
  /// In en, this message translates to:
  /// **'IRS Quiz'**
  String get homeActionIrs;

  /// No description provided for @homeActionNews.
  ///
  /// In en, this message translates to:
  /// **'Campus News'**
  String get homeActionNews;

  /// No description provided for @homeActionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeActionSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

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

  /// No description provided for @settingsIrsBgOffShort.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsIrsBgOffShort;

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

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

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

  /// No description provided for @settingsClearCacheConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCacheConfirmTitle;

  /// No description provided for @settingsClearCacheConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will clear cached schedules, calendar events, classrooms, and news. Your sign-in session and preferences will remain intact.'**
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
  /// **'Exempt iKMU from battery optimization so Android does not pause IRS question detection while the app is in the background.'**
  String get permBatteryDesc;

  /// No description provided for @permSkipNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip Notification Permission?'**
  String get permSkipNotifTitle;

  /// No description provided for @permSkipNotifDesc.
  ///
  /// In en, this message translates to:
  /// **'Without notifications, you won\'t be alerted when new IRS questions arrive in the background. You can enable it anytime in Settings > Permissions.'**
  String get permSkipNotifDesc;

  /// No description provided for @permSkipBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip Battery Optimization Exemption?'**
  String get permSkipBatteryTitle;

  /// No description provided for @permSkipBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Without exemption, Android may pause background IRS detection during sleep. You can enable it anytime in Settings > Permissions.'**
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

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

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

  /// No description provided for @classroomTitle.
  ///
  /// In en, this message translates to:
  /// **'Classrooms'**
  String get classroomTitle;

  /// No description provided for @classroomSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search room name, code, building...'**
  String get classroomSearchHint;

  /// No description provided for @classroomAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get classroomAll;

  /// No description provided for @classroomListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get classroomListView;

  /// No description provided for @classroomGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get classroomGridView;

  /// No description provided for @classroomCount.
  ///
  /// In en, this message translates to:
  /// **'{count} classroom(s)'**
  String classroomCount(int count);

  /// No description provided for @classroomEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No classrooms found'**
  String get classroomEmptyTitle;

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

  /// No description provided for @irsPaperFillSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get irsPaperFillSubmitting;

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

  /// No description provided for @setupPermGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get setupPermGranted;

  /// No description provided for @setupPermAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get setupPermAllow;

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
  /// **'Automatically scheduled from your timetable. You can change these anytime in Settings.'**
  String get setupStepReminderSubtitle;

  /// No description provided for @setupStepIrsTitle.
  ///
  /// In en, this message translates to:
  /// **'IRS Background Monitor'**
  String get setupStepIrsTitle;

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

  /// No description provided for @setupSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get setupSelectAll;

  /// No description provided for @irsBgSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search course or instructor...'**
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
  /// **'Your Kaohsiung Medical University companion with timetable, smart class reminders, and live IRS quiz monitoring.'**
  String get welcomeMessage;

  /// No description provided for @welcomeFeatureSchedule.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get welcomeFeatureSchedule;

  /// No description provided for @welcomeFeatureReminder.
  ///
  /// In en, this message translates to:
  /// **'Class Reminders'**
  String get welcomeFeatureReminder;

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
