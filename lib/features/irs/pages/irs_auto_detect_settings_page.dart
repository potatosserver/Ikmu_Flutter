// IRS 背景自動偵測設定頁（優化版）
// - 依課程分組（共授多師課程可一鍵全選或個別挑選老師）
// - 自動對照課表顯示每門課的上課星期、時間與教室
// - 顯示「上課中監控中 / 已排程待命 / 無課表時段」清楚狀態標籤
// - 提供搜尋與全選／全部取消功能

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/models/course_models.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/course_name_formatter.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/setting_group_card.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../settings/pages/permission_handler_page.dart';
import '../models/irs_models.dart';
import '../providers/irs_providers.dart';
import '../services/irs_background_monitor_service.dart';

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

class IrsAutoDetectSettingsPage extends ConsumerStatefulWidget {
  const IrsAutoDetectSettingsPage({super.key});

  @override
  ConsumerState<IrsAutoDetectSettingsPage> createState() =>
      _IrsAutoDetectSettingsPageState();
}

class _IrsAutoDetectSettingsPageState
    extends ConsumerState<IrsAutoDetectSettingsPage>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _notifGranted = false;
  bool _batteryIgnored = false;
  bool _checkingPerms = true;
  bool _loadingCourses = false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_loadCourses());
        unawaited(
          ref.read(irsBackgroundMonitorProvider.notifier).refreshNativeStatus(),
        );
      }
    });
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
      _refreshPermissions();
      unawaited(
        ref.read(irsBackgroundMonitorProvider.notifier).refreshNativeStatus(),
      );
    }
  }

  Future<void> _refreshPermissions() async {
    final perm = AppPermissionService.instance;
    final notif = await perm.isNotificationGranted();
    final battery = await perm.isBatteryOptimizationIgnored();
    if (!mounted) return;
    setState(() {
      _notifGranted = notif;
      _batteryIgnored = battery;
      _checkingPerms = false;
    });
  }

  Future<void> _loadCourses() async {
    setState(() => _loadingCourses = true);
    try {
      await ref.read(irsProvider.notifier).loadCurrentClasses();
      // 確保課表資料已載入，才能正確顯示每門課的上課時間與教室
      if (ref.read(scheduleProvider).courses.isEmpty) {
        await ref.read(scheduleProvider.notifier).refresh();
      }
    } finally {
      if (mounted) {
        setState(() => _loadingCourses = false);
      }
    }
  }

  Future<void> _openPermissionFlow({
    AppPermissionType initialType = AppPermissionType.notification,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PermissionHandlerPage(
          initialType: initialType,
          returnToPrevious: true,
        ),
      ),
    );
    await _refreshPermissions();
  }

  Future<void> _handleToggleEnabled(bool value) async {
    if (value && (!_notifGranted || (_isAndroid && !_batteryIgnored))) {
      await _openPermissionFlow(
        initialType: !_notifGranted
            ? AppPermissionType.notification
            : AppPermissionType.batteryOptimization,
      );
      if (!_notifGranted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).l10nUi_a505c442),
          ),
        );
      }
    }
    await ref
        .read(irsBackgroundMonitorProvider.notifier)
        .setEnabled(enabled: value);
  }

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

  static String _normCode(String? v) =>
      (v ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\[\]\s]'), '');

  static String _norm(String? v) => (v ?? '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\[[^\]]*\]'), '')
      .replaceAll(RegExp(r'[（(].*?[）)]'), '')
      .replaceAll(RegExp(r'\s+'), '');

  /// 從課表找出該課程的上課時段文字（如 "週二 10:10–12:00 · CS301"）
  List<String> _findScheduleLabels(
    List<WatchedIrsCourse> entries,
    List<Course> scheduleCourses,
  ) {
    if (scheduleCourses.isEmpty || entries.isEmpty) return const <String>[];
    final seqnos = entries
        .map((e) => _norm(e.seqno))
        .where((s) => s.isNotEmpty)
        .toSet();
    final classCode = _normCode(entries.first.classId);
    final className = _norm(entries.first.className);

    final matched = <Course>[];
    for (final c in scheduleCourses) {
      final cSeq = _norm(c.seqno);
      final cCono = _normCode(c.cono);
      final cName = _norm(c.name);
      final hitBySeq = cSeq.isNotEmpty && seqnos.contains(cSeq);
      final hitByCode = classCode.isNotEmpty &&
          cCono.isNotEmpty &&
          classCode == cCono;
      final hitByName = className.isNotEmpty &&
          cName.isNotEmpty &&
          (cName == className ||
              cName.contains(className) ||
              className.contains(cName));
      if (hitBySeq || hitByCode || hitByName) {
        matched.add(c);
      }
    }

    final labels = <String>{};
    for (final c in matched) {
      if (c.weekday < 1 || c.weekday > 7) continue;
      if (c.startTime.isEmpty || c.endTime.isEmpty) continue;
      final day = _weekdayName(AppLocalizations.of(context), c.weekday);
      final room = (c.classroom?.isNotEmpty == true) ? ' · ${c.classroom}' : '';
      labels.add('$day ${c.startTime}–${c.endTime}$room');
    }
    return labels.toList();
  }

  /// 將 IRS 課程依 classId 分組，並對齊課表時段與排序
  List<_GroupedCourseItem> _buildGroupedCourses(
    List<IrsStudentClass> classes,
    List<WatchedIrsCourse> existingWatched,
    List<Course> scheduleCourses,
  ) {
    final byClassId = <String, List<WatchedIrsCourse>>{};
    final classNames = <String, String>{};

    void addEntry(WatchedIrsCourse item) {
      final list = byClassId.putIfAbsent(item.classId, () => <WatchedIrsCourse>[]);
      if (!list.any((e) => e.key == item.key)) {
        list.add(item);
      }
      classNames.putIfAbsent(item.classId, () => item.className);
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
              teacherNo: t.id,
              teacherName: t.localizedName(locale),
              seqno: (t.seqno?.isNotEmpty == true) ? t.seqno : c.seqno,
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

    for (final w in existingWatched) {
      addEntry(w);
    }

    final now = DateTime.now();
    final activeKeys = IrsBackgroundMonitorNotifier.filterActiveWatchedCourses(
      watchedCourses: byClassId.values.expand((e) => e).toList(),
      scheduleCourses: scheduleCourses,
      now: now,
    ).map((e) => e.key).toSet();

    final groups = <_GroupedCourseItem>[];
    for (final entry in byClassId.entries) {
      final items = entry.value;
      final isInWindow = items.any((i) => activeKeys.contains(i.key));
      groups.add(
        _GroupedCourseItem(
          classId: entry.key,
          className: classNames[entry.key] ?? entry.key,
          entries: items,
          scheduleLabels: _findScheduleLabels(items, scheduleCourses),
          isInWindowNow: isInWindow,
        ),
      );
    }

    final watchedKeys = existingWatched.map((e) => e.key).toSet();
    groups.sort((a, b) {
      // 1. 正在上課優先
      if (a.isInWindowNow != b.isInWindowNow) {
        return a.isInWindowNow ? -1 : 1;
      }
      // 2. 已勾選優先
      final aChecked = a.entries.any((e) => watchedKeys.contains(e.key));
      final bChecked = b.entries.any((e) => watchedKeys.contains(e.key));
      if (aChecked != bChecked) return aChecked ? -1 : 1;
      // 3. 有課表時段優先
      if (a.hasSchedule != b.hasSchedule) return a.hasSchedule ? -1 : 1;
      return formatDisplayCourseName(a.className)
          .compareTo(formatDisplayCourseName(b.className));
    });

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      return groups.where((g) {
        if (g.className.toLowerCase().contains(q)) return true;
        if (g.classId.toLowerCase().contains(q)) return true;
        return g.entries.any(
          (e) => e.teacherName.toLowerCase().contains(q),
        );
      }).toList();
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final monitorState = ref.watch(irsBackgroundMonitorProvider);
    final irsState = ref.watch(irsProvider);
    final scheduleCourses = ref.watch(scheduleProvider).courses;

    final grouped = _buildGroupedCourses(
      irsState.currentClasses,
      monitorState.watchedCourses,
      scheduleCourses,
    );
    final allSelectableEntries = [
      for (final g in grouped)
        if (g.entries.isNotEmpty) g.entries.first,
    ];
    final allSelected = grouped.isNotEmpty &&
        grouped.every(
          (g) => g.entries.any(
            (e) => monitorState.isWatched(e.classId, e.teacherNo),
          ),
        );
    final allPermsReady = _notifGranted && (!_isAndroid || _batteryIgnored);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.irsBgPageTitle),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: _loadCourses,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. 權限狀態卡片
          Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: allPermsReady
                ? cs.secondaryContainer.withValues(alpha: 0.45)
                : cs.errorContainer.withValues(alpha: 0.45),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        allPermsReady
                            ? Icons.verified_user_outlined
                            : Icons.shield_outlined,
                        color: allPermsReady ? cs.tertiary : cs.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          allPermsReady
                              ? l10n.irsBgPermsReady
                              : l10n.irsBgPermsNeeded,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openPermissionFlow(),
                        child: Text(
                          allPermsReady
                              ? l10n.irsBgViewPerms
                              : l10n.irsBgSetupPerms,
                        ),
                      ),
                    ],
                  ),
                  if (!_checkingPerms) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _PermStatusChip(
                          label: l10n.irsBgPermNotif,
                          granted: _notifGranted,
                          grantedText: l10n.irsBgStatusGranted,
                          deniedText: l10n.irsBgStatusDenied,
                          onTap: () => _openPermissionFlow(
                            initialType: AppPermissionType.notification,
                          ),
                        ),
                        if (_isAndroid)
                          _PermStatusChip(
                            label: l10n.irsBgPermBattery,
                            granted: _batteryIgnored,
                            grantedText: l10n.irsBgStatusGranted,
                            deniedText: l10n.irsBgStatusDenied,
                            onTap: () => _openPermissionFlow(
                              initialType:
                                  AppPermissionType.batteryOptimization,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 2. 主開關卡片
          SettingGroupCard(
            title: l10n.settingsGroupIrs,
            children: [
              SwitchListTile(
                secondary: Icon(
                  Icons.notifications_active_outlined,
                  color: cs.primary,
                ),
                title: Text(l10n.irsBgMasterSwitch),
                subtitle: Text(
                  monitorState.enabled
                      ? (monitorState.watchedCourses.isEmpty
                          ? l10n.settingsIrsBgDetectEmpty
                          : monitorState.activeCourses.isNotEmpty
                              ? l10n.irsBgActiveCount(
                                  monitorState.activeCourses.length,
                                  monitorState.watchedCourses.length,
                                )
                              : l10n.irsBgStandbyCount(
                                  monitorState.watchedCourses.length,
                                ))
                      : l10n.settingsIrsBgDetectOff,
                ),
                value: monitorState.enabled,
                onChanged: _handleToggleEnabled,
              ),
              if (monitorState.lastDetectedLabel != null)
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.history_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                  title: Text(
                    monitorState.lastDetectedLabel!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),

          if (monitorState.enabled) ...[
            const SizedBox(height: 12),

            // 3. 課程選擇標題列 + 全選/取消 + 搜尋欄
            Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  l10n.irsBgSelectCoursesHeader(
                    monitorState.watchedCourses.length,
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (allSelectableEntries.isNotEmpty)
                TextButton(
                  onPressed: () {
                    if (allSelected) {
                      ref
                          .read(irsBackgroundMonitorProvider.notifier)
                          .clearCourses();
                    } else {
                      ref
                          .read(irsBackgroundMonitorProvider.notifier)
                          .setCoursesSelected(
                            allSelectableEntries,
                            selected: true,
                          );
                    }
                  },
                  child: Text(allSelected ? l10n.irsBgClearAll : AppLocalizations.of(context).irsBgSelectAll),
                ),
            ],
          ),

          if (irsState.currentClasses.length >= 4) ...[
            const SizedBox(height: 6),
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).l10nUi_3336f4b0,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: cs.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),

          if (_loadingCourses && grouped.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (grouped.isEmpty)
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 44,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.irsBgEmptyTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.irsBgEmptyDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...grouped.map((group) {
              final selectedCount = group.entries
                  .where(
                    (e) => monitorState.isWatched(e.classId, e.teacherNo),
                  )
                  .length;
              final isGroupSelected = selectedCount > 0;
              final isMonitoringNow = group.entries.any(
                (e) => monitorState.isActive(e.classId, e.teacherNo),
              );

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                color: selectedCount > 0
                    ? cs.primaryContainer.withValues(alpha: 0.45)
                    : cs.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          final notifier =
                              ref.read(irsBackgroundMonitorProvider.notifier);
                          if (isGroupSelected) {
                            notifier.setCoursesSelected(
                              group.entries,
                              selected: false,
                            );
                          } else if (group.entries.isNotEmpty) {
                            notifier.toggleCourse(group.entries.first);
                          }
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: isGroupSelected,
                              onChanged: (_) {
                                final notifier = ref.read(
                                  irsBackgroundMonitorProvider.notifier,
                                );
                                if (isGroupSelected) {
                                  notifier.setCoursesSelected(
                                    group.entries,
                                    selected: false,
                                  );
                                } else if (group.entries.isNotEmpty) {
                                  notifier.toggleCourse(group.entries.first);
                                }
                              },
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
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
                                        if (isMonitoringNow)
                                          _CourseStatePill(
                                            label: AppLocalizations.of(context).l10nUi_40a3aebf,
                                            bgColor: cs.tertiaryContainer,
                                            fgColor: cs.onTertiaryContainer,
                                          )
                                        else if (group.isInWindowNow)
                                          _CourseStatePill(
                                            label: AppLocalizations.of(context).l10nUi_b18cdd38,
                                            bgColor: cs.primaryContainer,
                                            fgColor: cs.onPrimaryContainer,
                                          )
                                        else if (!group.hasSchedule)
                                          _CourseStatePill(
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
                                                children: [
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
                                    if (group.entries.length == 1) ...[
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
                      // 若為多師共授課程，提供單選老師晶片（同課程僅能選擇一位老師）
                      if (group.entries.length > 1) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: group.entries.map((entry) {
                              final checked = monitorState.isWatched(
                                entry.classId,
                                entry.teacherNo,
                              );
                              return ChoiceChip(
                                side: BorderSide.none,
                                selected: checked,
                                label: Text(
                                  entry.teacherName.isNotEmpty
                                      ? entry.teacherName
                                      : entry.teacherNo,
                                  style: theme.textTheme.labelMedium,
                                ),
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => ref
                                    .read(irsBackgroundMonitorProvider.notifier)
                                    .toggleCourse(entry),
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

          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.irsBgFooterHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _CourseStatePill extends StatelessWidget {
  const _CourseStatePill({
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

class _PermStatusChip extends StatelessWidget {
  const _PermStatusChip({
    required this.label,
    required this.granted,
    required this.grantedText,
    required this.deniedText,
    required this.onTap,
  });

  final String label;
  final bool granted;
  final String grantedText;
  final String deniedText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(
        granted ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
        size: 16,
        color: granted ? cs.tertiary : cs.error,
      ),
      label: Text('$label：${granted ? grantedText : deniedText}'),
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
    );
  }
}
