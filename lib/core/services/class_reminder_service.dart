// 上課提醒與登入後初次設定引導狀態管理
// 整合：
// 1. 課前倒數提示（上課前 30 分鐘起在通知列顯示剩餘幾分鐘）
// 2. 課前 10 分鐘上課提醒通知（高優先級提醒）
// 3. 上課中狀態顯示（自動與 IRS 背景監控整合於單一常駐通知）
// 4. 登入後初次設定引導是否已完成或已略過

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/models/course_models.dart';
import '../auth/auth_controller.dart';
import '../cache/cache_service.dart';
import '../config/app_environment.dart';
import '../providers.dart';
import '../utils/logger.dart';
import '../../features/courses/pages/my_schedule_page.dart';
import 'notification_service.dart';

class ClassReminderState {
  const ClassReminderState({
    this.showPreClassCountdown = true,
    this.enableTenMinAlert = true,
    this.showInClassStatus = true,
    this.hasSeenWelcome = false,
    this.postLoginSetupDone = false,
    this.loaded = false,
  });

  /// 上課前 30 分鐘起在通知列顯示「距離上課還有 XX 分鐘」
  final bool showPreClassCountdown;

  /// 上課前 10 分鐘跳出提醒通知
  final bool enableTenMinAlert;

  /// 上課時於通知列顯示「上課中」（若有 IRS 監控會整合在同一則通知）
  final bool showInClassStatus;

  /// 是否已看過首次啟動歡迎頁面
  final bool hasSeenWelcome;

  /// 登入後初次設定引導是否已完成或被使用者略過
  final bool postLoginSetupDone;

  /// 是否已從 SharedPreferences 讀取完畢
  final bool loaded;

  ClassReminderState copyWith({
    bool? showPreClassCountdown,
    bool? enableTenMinAlert,
    bool? showInClassStatus,
    bool? hasSeenWelcome,
    bool? postLoginSetupDone,
    bool? loaded,
  }) {
    return ClassReminderState(
      showPreClassCountdown:
          showPreClassCountdown ?? this.showPreClassCountdown,
      enableTenMinAlert: enableTenMinAlert ?? this.enableTenMinAlert,
      showInClassStatus: showInClassStatus ?? this.showInClassStatus,
      hasSeenWelcome: hasSeenWelcome ?? this.hasSeenWelcome,
      postLoginSetupDone: postLoginSetupDone ?? this.postLoginSetupDone,
      loaded: loaded ?? this.loaded,
    );
  }
}

class ClassReminderNotifier extends Notifier<ClassReminderState> {
  static const String _prefPreClassCountdown = 'class_reminder_pre_countdown';
  static const String _prefTenMinAlert = 'class_reminder_ten_min_alert';
  static const String _prefInClassStatus = 'class_reminder_in_class_status';
  static const String _prefHasSeenWelcome = 'has_seen_welcome_v1';
  static const String _prefPostLoginSetupDone = 'post_login_setup_done_v1';

  static const MethodChannel _nativeChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  static bool _readBoolPref(
    SharedPreferences? prefs,
    String key,
    bool fallback,
  ) {
    if (prefs == null) return fallback;
    try {
      return prefs.getBool(key) ?? fallback;
    } catch (e) {
      logger.w('[ClassReminder] 讀取 $key 失敗，改用預設值 ($fallback)', error: e);
      return fallback;
    }
  }

  static ClassReminderState _stateFromPrefs(
    SharedPreferences? prefs, {
    required bool isWebSimulator,
  }) {
    return ClassReminderState(
      showPreClassCountdown: _readBoolPref(prefs, _prefPreClassCountdown, true),
      enableTenMinAlert: _readBoolPref(prefs, _prefTenMinAlert, true),
      showInClassStatus: _readBoolPref(prefs, _prefInClassStatus, true),
      hasSeenWelcome: _readBoolPref(prefs, _prefHasSeenWelcome, isWebSimulator),
      postLoginSetupDone:
          _readBoolPref(prefs, _prefPostLoginSetupDone, isWebSimulator),
      loaded: true,
    );
  }

  @override
  ClassReminderState build() {
    ref.listen<ScheduleState>(scheduleProvider, (previous, next) {
      if (state.loaded && next.courses.isNotEmpty) {
        unawaited(_syncToPlatform(next.courses));
      }
    });

    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (previous?.isLoggedIn == true &&
          !next.isLoggedIn &&
          next.cachedProfile == null) {
        unawaited(_clearPlatformReminders());
      } else if (next.isLoggedIn && state.loaded) {
        final courses = ref.read(scheduleProvider).courses;
        if (courses.isNotEmpty) {
          unawaited(_syncToPlatform(courses));
        }
      }
    });

    ref.listen<Locale?>(localeProvider, (previous, next) {
      if (state.loaded && ref.read(authControllerProvider).isLoggedIn) {
        final courses = ref.read(scheduleProvider).courses;
        if (courses.isNotEmpty) {
          unawaited(_syncToPlatform(courses));
        }
      }
    });

    final cachedPrefs = CacheService.instance.prefsOrNull;
    if (cachedPrefs != null) {
      final initialState = _stateFromPrefs(
        cachedPrefs,
        isWebSimulator: AppEnvironment.isWebSimulator,
      );
      if (!kIsWeb) {
        Future.microtask(_syncInitialCoursesIfLoggedIn);
      }
      return initialState;
    }

    unawaited(_load());
    return const ClassReminderState();
  }

  Future<void> _syncInitialCoursesIfLoggedIn() async {
    final courses = ref.read(scheduleProvider).courses;
    if (ref.read(authControllerProvider).isLoggedIn && courses.isNotEmpty) {
      await _syncToPlatform(courses);
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = _stateFromPrefs(
        prefs,
        isWebSimulator: AppEnvironment.isWebSimulator,
      );

      if (!kIsWeb) {
        final courses = ref.read(scheduleProvider).courses;
        if (ref.read(authControllerProvider).isLoggedIn && courses.isNotEmpty) {
          await _syncToPlatform(courses);
        }
      }
    } catch (e) {
      logger.w('[ClassReminder] 讀取設定失敗', error: e);
      state = _stateFromPrefs(
        null,
        isWebSimulator: AppEnvironment.isWebSimulator,
      );
    }
  }

  Future<void> updateSettings({
    bool? showPreClassCountdown,
    bool? enableTenMinAlert,
    bool? showInClassStatus,
  }) async {
    final next = state.copyWith(
      showPreClassCountdown: showPreClassCountdown,
      enableTenMinAlert: enableTenMinAlert,
      showInClassStatus: showInClassStatus,
    );
    state = next;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefPreClassCountdown, next.showPreClassCountdown);
      await prefs.setBool(_prefTenMinAlert, next.enableTenMinAlert);
      await prefs.setBool(_prefInClassStatus, next.showInClassStatus);
    } catch (e) {
      logger.w('[ClassReminder] 儲存設定失敗', error: e);
    }

    final courses = ref.read(scheduleProvider).courses;
    await _syncToPlatform(courses);
  }

  Future<void> markWelcomeSeen() async {
    if (state.hasSeenWelcome) return;
    state = state.copyWith(hasSeenWelcome: true, loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefHasSeenWelcome, true);
    } catch (e) {
      logger.w('[ClassReminder] 儲存歡迎頁已讀旗標失敗', error: e);
    }
  }

  Future<void> markPostLoginSetupDone() async {
    if (state.postLoginSetupDone) return;
    state = state.copyWith(postLoginSetupDone: true, loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefPostLoginSetupDone, true);
    } catch (e) {
      logger.w('[ClassReminder] 儲存初次設定完成旗標失敗', error: e);
    }
  }

  /// 僅重設登入後引導旗標（供從歡迎頁重新進入權限與提醒引導時使用）
  Future<void> resetPostLoginSetupOnly() async {
    state = state.copyWith(postLoginSetupDone: false, loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefPostLoginSetupDone);
    } catch (_) {}
  }

  /// 還原至初始狀態（供「清除所有應用程式資料」使用）
  Future<void> resetToInitial() async {
    await _clearPlatformReminders();
    state = const ClassReminderState(
      showPreClassCountdown: true,
      enableTenMinAlert: true,
      showInClassStatus: true,
      hasSeenWelcome: false,
      postLoginSetupDone: false,
      loaded: true,
    );
  }

  Future<void> syncNow() async {
    final courses = ref.read(scheduleProvider).courses;
    await _syncToPlatform(courses);
  }

  Future<void> _syncToPlatform(List<Course> courses) async {
    if (kIsWeb) return;
    final auth = ref.read(authControllerProvider);
    if (!auth.isLoggedIn) return;

    final effectiveLocale =
        ref.read(localeProvider) ?? PlatformDispatcher.instance.locale;
    final slots = buildMergedClassSlots(courses, locale: effectiveLocale);

    if (Platform.isAndroid) {
      try {
        await _nativeChannel.invokeMethod<bool>(
          'syncClassReminders',
          <String, dynamic>{
            'showPreClassCountdown': state.showPreClassCountdown,
            'enableTenMinAlert': state.enableTenMinAlert,
            'showInClassStatus': state.showInClassStatus,
            'classSlotsJson': jsonEncode(slots),
          },
        );
      } catch (e) {
        logger.w('[ClassReminder] 同步 Android 原生上課提醒失敗', error: e);
      }
      return;
    }

    if (Platform.isIOS) {
      if (state.enableTenMinAlert && slots.isNotEmpty) {
        await NotificationService.instance.syncIosClassReminders(slots);
      } else {
        await NotificationService.instance.cancelIosClassReminders();
      }
    }
  }

  Future<void> _clearPlatformReminders() async {
    if (kIsWeb) return;
    if (Platform.isAndroid) {
      try {
        await _nativeChannel.invokeMethod<bool>(
          'syncClassReminders',
          <String, dynamic>{
            'showPreClassCountdown': false,
            'enableTenMinAlert': false,
            'showInClassStatus': false,
            'classSlotsJson': '[]',
          },
        );
      } catch (_) {}
    } else if (Platform.isIOS) {
      await NotificationService.instance.cancelIosClassReminders();
    }
  }

  /// 將同一課程在同星期的連續節次合併為單一時段，避免連堂課重複提醒
  static List<Map<String, dynamic>> buildMergedClassSlots(
    List<Course> courses, {
    Locale? locale,
  }) {
    final effectiveLocale = locale ?? PlatformDispatcher.instance.locale;
    final periods = KmuPeriod.all;
    final periodIdx = <String, int>{
      for (int i = 0; i < periods.length; i++) periods[i].code: i,
    };

    final slots = <Map<String, dynamic>>[];
    final seen = <String>{};

    for (final c in courses) {
      if (!c.hasScheduledTime) continue;
      final localizedTitle = c.localizedName(effectiveLocale);

      if (c.periods.isNotEmpty) {
        final idxs = c.periods
            .map((p) => periodIdx[p])
            .whereType<int>()
            .toSet()
            .toList()
          ..sort();
        if (idxs.isNotEmpty) {
          int startIdx = idxs.first;
          int prevIdx = startIdx;
          for (int i = 1; i <= idxs.length; i++) {
            final isBreak = i == idxs.length || idxs[i] != prevIdx + 1;
            if (isBreak) {
              final startMin = _parseMinutes(
                KmuPeriod.startTimeOf(periods[startIdx].code) ?? c.startTime,
              );
              final endMin = _parseMinutes(
                KmuPeriod.endTimeOf(periods[prevIdx].code) ?? c.endTime,
              );
              if (startMin != null && endMin != null) {
                final key = '${c.name}_${c.weekday}_${startMin}_$endMin';
                if (seen.add(key)) {
                  slots.add(<String, dynamic>{
                    'className': localizedTitle,
                    'classroom': c.classroom?.trim() ?? '',
                    'weekday': c.weekday,
                    'startMin': startMin,
                    'endMin': endMin,
                  });
                }
              }
              if (i < idxs.length) {
                startIdx = idxs[i];
                prevIdx = startIdx;
              }
            } else {
              prevIdx = idxs[i];
            }
          }
          continue;
        }
      }

      final startMin = _parseMinutes(c.startTime);
      final endMin = _parseMinutes(c.endTime);
      if (startMin == null || endMin == null) continue;
      final key = '${c.name}_${c.weekday}_${startMin}_$endMin';
      if (seen.add(key)) {
        slots.add(<String, dynamic>{
          'className': localizedTitle,
          'classroom': c.classroom?.trim() ?? '',
          'weekday': c.weekday,
          'startMin': startMin,
          'endMin': endMin,
        });
      }
    }

    return slots;
  }

  static int? _parseMinutes(String raw) {
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw.trim());
    if (m == null) return null;
    final hh = int.tryParse(m.group(1)!);
    final mm = int.tryParse(m.group(2)!);
    if (hh == null || mm == null) return null;
    return hh * 60 + mm;
  }
}

final classReminderProvider =
    NotifierProvider<ClassReminderNotifier, ClassReminderState>(
  ClassReminderNotifier.new,
  name: 'classReminderProvider',
);
