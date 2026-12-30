// 登入後一站式初次設定引導頁
// - 權限步驟模仿 YouBike-Flutter 設計：一個權限一頁（置中主視覺、膠囊步驟點、個別略過確認）
// - IRS 監控選課步驟完全對齊 App 內 IrsAutoDetectSettingsPage（依課程分組、課表時段標籤、多師共授 FilterChip 勾選）

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/models/course_models.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/class_reminder_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/course_name_formatter.dart';
import '../../../routing/entry_navigation.dart';
import '../../../routing/route_paths.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../irs/models/irs_models.dart';
import '../../irs/providers/irs_providers.dart';
import '../../irs/services/irs_background_monitor_service.dart';

enum _SetupStep {
  notificationPermission,
  batteryPermission,
  classReminders,
  irsMonitor,
}

class _GroupedCourseItem {
  const _GroupedCourseItem({
    required this.classId,
    required this.className,
    required this.entries,
    required this.scheduleLabels,
    required this.isInWindowNow,
  });

  final String classId;
  final String className;
  final List<WatchedIrsCourse> entries;
  final List<String> scheduleLabels;
  final bool isInWindowNow;

  bool get hasSchedule => scheduleLabels.isNotEmpty;
}

class PostLoginSetupPage extends ConsumerStatefulWidget {
  const PostLoginSetupPage({super.key});

  @override
  ConsumerState<PostLoginSetupPage> createState() => _PostLoginSetupPageState();
}

class _PostLoginSetupPageState extends ConsumerState<PostLoginSetupPage>
    with WidgetsBindingObserver {
  final AppPermissionService _perm = AppPermissionService.instance;
  final TextEditingController _searchController = TextEditingController();

  int _stepIndex = 0;
  bool _notifGranted = false;
  bool _notifSkipped = false;
  bool _batteryGranted = false;
  bool _batterySkipped = false;
  bool _loadingCourses = false;
  bool _saving = false;
  String _searchQuery = '';

  // 上課提醒暫存開關
  bool _showPreClassCountdown = true;
  bool _enableTenMinAlert = true;
  bool _showInClassStatus = true;

  // IRS 背景監控暫存開關與選中課程
  bool _irsMonitorEnabled = true;
  final Map<String, WatchedIrsCourse> _selectedIrsCourses =
      <String, WatchedIrsCourse>{};
  bool _initializedFromState = false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  List<_SetupStep> get _steps => <_SetupStep>[
        _SetupStep.notificationPermission,
        if (_isAndroid) _SetupStep.batteryPermission,
        _SetupStep.classReminders,
        _SetupStep.irsMonitor,
      ];

  _SetupStep get _currentStep =>
      _steps[_stepIndex.clamp(0, _steps.length - 1)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshPermissions());
    Future.microtask(_loadInitialData);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshPermissions());
    }
  }

  Future<void> _refreshPermissions() async {
    final notif = await _perm.isNotificationGranted();
    final battery =
        _isAndroid ? await _perm.isBatteryOptimizationIgnored() : true;
    if (!mounted) return;
    setState(() {
      _notifGranted = notif;
      if (notif) _notifSkipped = false;
      _batteryGranted = battery;
      if (battery) _batterySkipped = false;
    });
  }

  Future<void> _loadInitialData() async {
    final reminderState = ref.read(classReminderProvider);
    final irsMonitorState = ref.read(irsBackgroundMonitorProvider);
    if (!_initializedFromState && mounted) {
      setState(() {
        _showPreClassCountdown = reminderState.showPreClassCountdown;
        _enableTenMinAlert = reminderState.enableTenMinAlert;
        _showInClassStatus = reminderState.showInClassStatus;
        _irsMonitorEnabled =
            irsMonitorState.enabled || irsMonitorState.watchedCourses.isEmpty;
        for (final c in irsMonitorState.watchedCourses) {
          _selectedIrsCourses[c.key] = c;
        }
        _initializedFromState = true;
      });
    }

    setState(() => _loadingCourses = true);
    try {
      await ref.read(irsProvider.notifier).loadCurrentClasses();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingCourses = false);
    }
  }

  Future<void> _requestCurrentPermission() async {
    final l10n = AppLocalizations.of(context);
    final isNotif = _currentStep == _SetupStep.notificationPermission;
    final result = isNotif
        ? await _perm.requestNotification()
        : await _perm.requestIgnoreBatteryOptimization();
    if (!mounted) return;
    if (result == AppPermissionResult.permanentlyDenied) {
      await _perm.showPermanentlyDeniedDialog(
        context,
        permissionName: isNotif ? l10n.permNotifTitle : l10n.permBatteryTitle,
      );
    }
    await _refreshPermissions();
  }

  Future<void> _showSkipPermissionDialog() async {
    final l10n = AppLocalizations.of(context);
    final isNotif = _currentStep == _SetupStep.notificationPermission;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isNotif ? l10n.permSkipNotifTitle : l10n.permSkipBatteryTitle,
        ),
        content: Text(
          isNotif ? l10n.permSkipNotifDesc : l10n.permSkipBatteryDesc,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.permSkipConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      if (isNotif) {
        _notifSkipped = true;
      } else {
        _batterySkipped = true;
      }
      if (_stepIndex < _steps.length - 1) {
        _stepIndex++;
      }
    });
  }

  static String _normalize(String? value) =>
      (value ?? '').replaceAll(RegExp(r'\s+'), '').trim().toLowerCase();

  static String _normalizeCode(String? value) =>
      (value ?? '').replaceAll(RegExp(r'[^0-9A-Za-z]'), '').toLowerCase();

  String _weekdayName(AppLocalizations l10n, int weekday) => switch (weekday) {
    1 => l10n.scheduleDayMon,
    2 => l10n.scheduleDayTue,
    3 => l10n.scheduleDayWed,
    4 => l10n.scheduleDayThu,
    5 => l10n.scheduleDayFri,
    6 => l10n.scheduleDaySat,
    7 => l10n.scheduleDaySun,
    _ => '',
  };

  List<String> _findScheduleLabels(
    List<WatchedIrsCourse> entries,
    List<Course> scheduleCourses,
  ) {
    final labels = <String>[];
    final seen = <String>{};
    for (final w in entries) {
      final wSeq = _normalize(w.seqno);
      final wId = _normalizeCode(w.classId);
      final wName = _normalize(w.className);
      for (final s in scheduleCourses) {
        if (s.weekday < 1 || s.weekday > 7) continue;
        final sSeq = _normalize(s.seqno);
        final sCono = _normalizeCode(s.cono);
        final sName = _normalize(s.name);
        final matched = (wSeq.isNotEmpty && sSeq.isNotEmpty && wSeq == sSeq) ||
            (wId.isNotEmpty && sCono.isNotEmpty && wId == sCono) ||
            (wName.isNotEmpty &&
                sName.isNotEmpty &&
                (wName == sName ||
                    wName.contains(sName) ||
                    sName.contains(wName)));
        if (!matched) continue;
        final dayLabel = _weekdayName(AppLocalizations.of(context), s.weekday);
        final timeRange = s.startTime.isNotEmpty && s.endTime.isNotEmpty
            ? '${s.startTime}-${s.endTime}'
            : s.periods.join(',');
        final label = '$dayLabel $timeRange';
        if (seen.add(label)) labels.add(label);
      }
    }
    return labels;
  }

  List<_GroupedCourseItem> _buildGroupedCourses(
    List<IrsStudentClass> classes,
    List<Course> scheduleCourses,
  ) {
    final byClassId = <String, List<WatchedIrsCourse>>{};
    final classNames = <String, String>{};

    void addEntry(WatchedIrsCourse item) {
      if (item.classId.isEmpty || item.teacherNo.isEmpty) return;
      final list = byClassId.putIfAbsent(item.classId, () => <WatchedIrsCourse>[]);
      if (!list.any((e) => e.key == item.key)) {
        list.add(item);
      }
      classNames.putIfAbsent(
        item.classId,
        () => item.className.isNotEmpty ? item.className : item.classId,
      );
    }

    final locale = Localizations.localeOf(context);
    for (final c in classes) {
      final courseLabel = c.localizedName(locale);
      if (c.teacherList.isNotEmpty) {
        for (final t in c.teacherList) {
          addEntry(
            WatchedIrsCourse(
              classId: c.id,
              className: courseLabel,
              teacherNo: t.teacherNo,
              teacherName: t.localizedName(locale),
              seqno: (t.seqno != null && t.seqno!.isNotEmpty) ? t.seqno : c.seqno,
            ),
          );
        }
      } else if ((c.teacherNo ?? '').isNotEmpty) {
        addEntry(
          WatchedIrsCourse(
            classId: c.id,
            className: courseLabel,
            teacherNo: c.teacherNo!,
            teacherName: c.teacherName ?? '',
            seqno: c.seqno,
          ),
        );
      }
    }

    for (final w in _selectedIrsCourses.values) {
      addEntry(w);
    }

    final activeKeys = IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
      watchedCourses: byClassId.values.expand((e) => e).toList(),
      scheduleCourses: scheduleCourses,
      now: DateTime.now(),
    ).map((e) => e.key).toSet();

    final groups = <_GroupedCourseItem>[];
    for (final entry in byClassId.entries) {
      final items = entry.value;
      groups.add(
        _GroupedCourseItem(
          classId: entry.key,
          className: classNames[entry.key] ?? entry.key,
          entries: items,
          scheduleLabels: _findScheduleLabels(items, scheduleCourses),
          isInWindowNow: items.any((i) => activeKeys.contains(i.key)),
        ),
      );
    }

    groups.sort((a, b) {
      if (a.isInWindowNow != b.isInWindowNow) return a.isInWindowNow ? -1 : 1;
      final aChecked = a.entries.any((e) => _selectedIrsCourses.containsKey(e.key));
      final bChecked = b.entries.any((e) => _selectedIrsCourses.containsKey(e.key));
      if (aChecked != bChecked) return aChecked ? -1 : 1;
      if (a.hasSchedule != b.hasSchedule) return a.hasSchedule ? -1 : 1;
      return formatDisplayCourseName(a.className)
          .compareTo(formatDisplayCourseName(b.className));
    });

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      return groups.where((g) {
        if (g.className.toLowerCase().contains(q)) return true;
        if (g.classId.toLowerCase().contains(q)) return true;
        return g.entries.any((e) => e.teacherName.toLowerCase().contains(q));
      }).toList();
    }
    return groups;
  }

  Future<void> _skipAll() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(classReminderProvider.notifier).markPostLoginSetupDone();
    if (!mounted) return;
    final router = GoRouter.of(context);
    if (currentRouterPath(router) == RoutePaths.postLoginSetup) {
      router.go(RoutePaths.home);
    }
  }

  Future<void> _finishSetup() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(classReminderProvider.notifier).updateSettings(
            showPreClassCountdown: _showPreClassCountdown,
            enableTenMinAlert: _enableTenMinAlert,
            showInClassStatus: _showInClassStatus,
          );

      final irsNotifier = ref.read(irsBackgroundMonitorProvider.notifier);
      final selectedList = _selectedIrsCourses.values.toList();
      await irsNotifier.clearCourses();
      if (selectedList.isNotEmpty) {
        await irsNotifier.setCoursesSelected(selectedList, selected: true);
      }
      await irsNotifier.setEnabled(
        enabled: _irsMonitorEnabled && selectedList.isNotEmpty,
      );

      await ref.read(classReminderProvider.notifier).markPostLoginSetupDone();
      if (!mounted) return;
      final router = GoRouter.of(context);
      if (currentRouterPath(router) == RoutePaths.postLoginSetup) {
        router.go(RoutePaths.home);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final totalSteps = _steps.length;
    final isLastStep = _stepIndex == totalSteps - 1;
    final isPermissionStep = _currentStep == _SetupStep.notificationPermission ||
        _currentStep == _SetupStep.batteryPermission;

    final permGranted = _currentStep == _SetupStep.notificationPermission
        ? _notifGranted
        : _batteryGranted;
    final permSkipped = _currentStep == _SetupStep.notificationPermission
        ? _notifSkipped
        : _batterySkipped;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness:
            isLight ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: _stepIndex > 0
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _saving ? null : () => setState(() => _stepIndex--),
                )
              : null,
          title: Text(l10n.setupWizardTitle),
          actions: <Widget>[
            TextButton(
              onPressed: _saving ? null : _skipAll,
              child: Text(l10n.setupWizardSkip),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                children: <Widget>[
                  // YouBike 風格膠囊步驟指示器
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(totalSteps, (index) {
                        final active = index == _stepIndex;
                        final done = index < _stepIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? cs.primary
                                : (done
                                    ? cs.primary.withValues(alpha: 0.45)
                                    : cs.outlineVariant),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),

                  // 頁面主體
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: KeyedSubtree(
                        key: ValueKey<_SetupStep>(_currentStep),
                        child: switch (_currentStep) {
                          _SetupStep.notificationPermission =>
                            _buildSinglePermissionHero(
                              theme,
                              l10n,
                              icon: Icons.notifications_active_rounded,
                              title: l10n.permNotifTitle,
                              description: l10n.permNotifDesc,
                              granted: _notifGranted,
                              skipped: _notifSkipped,
                            ),
                          _SetupStep.batteryPermission =>
                            _buildSinglePermissionHero(
                              theme,
                              l10n,
                              icon: Icons.battery_saver_rounded,
                              title: l10n.permBatteryTitle,
                              description: l10n.permBatteryDesc,
                              granted: _batteryGranted,
                              skipped: _batterySkipped,
                            ),
                          _SetupStep.classReminders =>
                            _buildClassRemindersStep(theme, l10n),
                          _SetupStep.irsMonitor =>
                            _buildIrsMonitorStep(theme, l10n),
                        },
                      ),
                    ),
                  ),

                  // 底部全寬膠囊主按鈕（對齊 YouBike PermissionHandlerPage 風格）
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : (isPermissionStep && !permGranted && !permSkipped
                                ? _requestCurrentPermission
                                : () {
                                    if (!isLastStep) {
                                      setState(() => _stepIndex++);
                                    } else {
                                      unawaited(_finishSetup());
                                    }
                                  }),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const StadiumBorder(),
                        ),
                        child: _saving
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : Text(
                                isPermissionStep && !permGranted && !permSkipped
                                    ? l10n.permGrantButton
                                    : (!isLastStep
                                        ? l10n.commonContinue
                                        : l10n.setupWizardFinish),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// YouBike 風格：單一權限獨立置中主視覺頁
  Widget _buildSinglePermissionHero(
    ThemeData theme,
    AppLocalizations l10n, {
    required IconData icon,
    required String title,
    required String description,
    required bool granted,
    required bool skipped,
  }) {
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              color: (granted ? cs.tertiaryContainer : cs.primaryContainer)
                  .withValues(alpha: 0.72),
              shape: BoxShape.circle,
            ),
            child: Icon(
              granted ? Icons.check_circle_rounded : icon,
              size: 56,
              color: granted ? cs.tertiary : cs.primary,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Text(
            description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          if (granted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: cs.tertiaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.verified_rounded, color: cs.tertiary, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    l10n.permGrantedLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: cs.onTertiaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else if (skipped)
            Column(
              children: <Widget>[
                Text(
                  l10n.permSkippedLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _requestCurrentPermission,
                  icon: const Icon(Icons.shield_outlined, size: 18),
                  label: Text(l10n.permGrantNow),
                ),
              ],
            )
          else
            TextButton(
              onPressed: _showSkipPermissionDialog,
              child: Text(
                l10n.permSkipButton,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildClassRemindersStep(ThemeData theme, AppLocalizations l10n) {
    final cs = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.alarm_on_rounded,
                color: cs.onPrimaryContainer,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.setupWizardStepOf(_stepIndex + 1, _steps.length),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.setupStepReminderTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l10n.setupStepReminderSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              SwitchListTile(
                secondary: Icon(Icons.hourglass_top_rounded, color: cs.primary),
                title: Text(
                  l10n.classReminderCountdownTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(l10n.classReminderCountdownDesc),
                value: _showPreClassCountdown,
                onChanged: (v) => setState(() => _showPreClassCountdown = v),
              ),
              Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.4)),
              SwitchListTile(
                secondary: Icon(Icons.alarm_rounded, color: cs.primary),
                title: Text(
                  l10n.classReminderTenMinTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(l10n.classReminderTenMinDesc),
                value: _enableTenMinAlert,
                onChanged: (v) => setState(() => _enableTenMinAlert = v),
              ),
              Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.4)),
              SwitchListTile(
                secondary: Icon(Icons.school_outlined, color: cs.primary),
                title: Text(
                  l10n.classReminderInClassTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(l10n.classReminderInClassDesc),
                value: _showInClassStatus,
                onChanged: (v) => setState(() => _showInClassStatus = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            l10n.classReminderUnifiedHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  /// 對齊 App 內 IrsAutoDetectSettingsPage：依課程分組＋課表時段＋多師共授 FilterChip
  Widget _buildIrsMonitorStep(ThemeData theme, AppLocalizations l10n) {
    final cs = theme.colorScheme;
    final irsState = ref.watch(irsProvider);
    final scheduleCourses = ref.watch(scheduleProvider).courses;
    final grouped = _buildGroupedCourses(
      irsState.currentClasses,
      scheduleCourses,
    );
    final allSelectable = grouped.expand((g) => g.entries).toList();
    final allSelected = allSelectable.isNotEmpty &&
        allSelectable.every((e) => _selectedIrsCourses.containsKey(e.key));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.radar_rounded,
                color: cs.onPrimaryContainer,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.setupWizardStepOf(_stepIndex + 1, _steps.length),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.irsBgPageTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l10n.setupStepIrsSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          elevation: 0,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
          ),
          child: SwitchListTile(
            secondary: Icon(Icons.notifications_active_outlined, color: cs.primary),
            title: Text(
              l10n.irsBgMasterSwitch,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(l10n.setupStepIrsToggleDesc),
            value: _irsMonitorEnabled,
            onChanged: (v) => setState(() => _irsMonitorEnabled = v),
          ),
        ),
        if (_irsMonitorEnabled) ...<Widget>[
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Text(
                l10n.irsBgSelectCoursesHeader(_selectedIrsCourses.length),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (allSelectable.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (allSelected) {
                        _selectedIrsCourses.clear();
                      } else {
                        for (final e in allSelectable) {
                          _selectedIrsCourses[e.key] = e;
                        }
                      }
                    });
                  },
                  child: Text(
                    allSelected ? l10n.irsBgClearAll : l10n.irsBgSelectAll,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: l10n.irsBgSearchHint,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              isDense: true,
              filled: true,
              fillColor: cs.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingCourses)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (grouped.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                l10n.setupStepIrsNoCourses,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            )
          else
            ...grouped.map((group) {
              final selectedCount = group.entries
                  .where((e) => _selectedIrsCourses.containsKey(e.key))
                  .length;
              final isAllChecked = selectedCount == group.entries.length;
              final isPartiallyChecked =
                  selectedCount > 0 && selectedCount < group.entries.length;

              void toggleWholeGroup() {
                setState(() {
                  if (isAllChecked) {
                    for (final e in group.entries) {
                      _selectedIrsCourses.remove(e.key);
                    }
                  } else {
                    for (final e in group.entries) {
                      _selectedIrsCourses[e.key] = e;
                    }
                  }
                });
              }

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                color: selectedCount > 0
                    ? cs.primaryContainer.withValues(alpha: 0.22)
                    : cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: selectedCount > 0
                        ? cs.primary.withValues(alpha: 0.5)
                        : cs.outlineVariant,
                    width: selectedCount > 0 ? 1.2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: toggleWholeGroup,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Checkbox(
                              tristate: true,
                              value: isAllChecked
                                  ? true
                                  : (isPartiallyChecked ? null : false),
                              onChanged: (_) => toggleWholeGroup(),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            formatDisplayCourseName(
                                              group.className,
                                            ),
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (group.isInWindowNow)
                                          _SetupStatePill(
                                            label: AppLocalizations.of(context).l10nUi_b18cdd38,
                                            bgColor: cs.primaryContainer,
                                            fgColor: cs.onPrimaryContainer,
                                          )
                                        else if (!group.hasSchedule)
                                          _SetupStatePill(
                                            label: AppLocalizations.of(context).l10nUi_5a5b17da,
                                            bgColor: cs.surfaceContainerHighest,
                                            fgColor: cs.onSurfaceVariant,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    if (group.scheduleLabels.isNotEmpty)
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: group.scheduleLabels
                                            .map(
                                              (label) => Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Icon(
                                                    Icons.schedule_rounded,
                                                    size: 13,
                                                    color: cs.primary,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    label,
                                                    style: theme
                                                        .textTheme.bodySmall
                                                        ?.copyWith(
                                                      color:
                                                          cs.onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    if (group.entries.length == 1) ...<Widget>[
                                      const SizedBox(height: 2),
                                      Text(
                                        group.entries.first.teacherName
                                                .isNotEmpty
                                            ? l10n.irsBgTeacherPrefix(
                                                group.entries.first.teacherName,
                                              )
                                            : group.classId,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 多師共授課程：提供每位老師獨立 FilterChip 勾選
                      if (group.entries.length > 1) ...<Widget>[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: group.entries.map((entry) {
                              final checked =
                                  _selectedIrsCourses.containsKey(entry.key);
                              return FilterChip(
                                side: BorderSide.none,
                                selected: checked,
                                label: Text(
                                  entry.teacherName.isNotEmpty
                                      ? entry.teacherName
                                      : entry.teacherNo,
                                  style: theme.textTheme.labelMedium,
                                ),
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) {
                                  setState(() {
                                    if (checked) {
                                      _selectedIrsCourses.remove(entry.key);
                                    } else {
                                      _selectedIrsCourses[entry.key] = entry;
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _SetupStatePill extends StatelessWidget {
  const _SetupStatePill({
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
