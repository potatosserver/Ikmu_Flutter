// 原生 WAC 成績查詢頁面（資料來源：wac.kmu.edu.tw/stu/stuaca/stuq0007.php）
// 採用 Material 3 Expressive (M3E) Tonal 設計、下拉更新與完整中英文雙語支援。

import 'dart:async';

import 'package:flutter/material.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/offline_locked_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core.dart';
import '../../../core/api/services/wac_grades_service.dart';
import '../../../shared/widgets/m3_expressive.dart';

class WacGradesPage extends ConsumerStatefulWidget {
  const WacGradesPage({super.key});

  @override
  ConsumerState<WacGradesPage> createState() => _WacGradesPageState();
}

class _WacGradesPageState extends ConsumerState<WacGradesPage> {
  static const String _allSemestersKey = '__ALL__';
  static const String _allCategoriesKey = '全部';

  WacGradesReport? _report;
  String? _selectedSemester;
  String _selectedCategory = _allCategoriesKey;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (!ref.read(isOfflineBypassProvider)) {
      Future.microtask(() => _loadGrades(forceRefresh: false));
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadGrades({required bool forceRefresh}) async {
    if (ref.read(isOfflineBypassProvider)) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = null;
        });
      }
      return;
    }
    final creds = ref.read(currentUserCredentialsProvider);
    if (creds == null ||
        (creds['userId'] ?? '').trim().isEmpty ||
        (creds['password'] ?? '').isEmpty) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'LOGIN_REQUIRED';
      });
      return;
    }

    if (mounted && !forceRefresh && _report == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final report = await WacGradesService.instance.fetchGrades(
        userId: creds['userId']!,
        password: creds['password']!,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      final availableSemesters = _extractSemesterIds(report);
      final nextSelected = (_selectedSemester != null &&
              (_selectedSemester == _allSemestersKey ||
                  availableSemesters.contains(_selectedSemester)))
          ? _selectedSemester
          : (availableSemesters.isNotEmpty
              ? availableSemesters.first
              : _allSemestersKey);
      setState(() {
        _report = report;
        _selectedSemester = nextSelected;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  List<String> _extractSemesterIds(WacGradesReport report) {
    final ids = <String>[];
    for (final s in report.semesters) {
      if (s.semester.isNotEmpty && !ids.contains(s.semester)) {
        ids.add(s.semester);
      }
    }
    for (final c in report.courses) {
      if (c.semester.isNotEmpty && !ids.contains(c.semester)) {
        ids.add(c.semester);
      }
    }
    return ids;
  }

  String _localizeCategory(String cat, bool isEn) {
    if (!isEn) return cat;
    return switch (cat) {
      '全部' => 'All',
      '必修' => 'Required',
      '選修' => 'Elective',
      '通識' => 'General',
      _ => cat,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode.startsWith('en');
    final pageTitle = isEn ? 'Grades' : '成績查詢';

    // 監聽認證狀態：離線模式於背景升級為正式登入，或憑證就緒時自動重載成績
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      final upgradedFromOffline = previous?.isOfflineBypass == true &&
          !next.isOfflineBypass &&
          next.isLoggedIn;
      final tokenBecameReady = previous?.token == null &&
          next.token != null &&
          next.isLoggedIn &&
          !next.isOfflineBypass;
      if (upgradedFromOffline || tokenBecameReady) {
        unawaited(_loadGrades(forceRefresh: false));
      }
    });

    if (ref.watch(isOfflineBypassProvider)) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(pageTitle),
        ),
        body: OfflineLockedView(featureName: pageTitle),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(pageTitle),
      ),
      body: RefreshIndicator(
        color: cs.primary,
        backgroundColor: cs.surfaceContainerHigh,
        onRefresh: () => _loadGrades(forceRefresh: true),
        child: _buildScrollableBody(theme, cs, isEn),
      ),
    );
  }

  Widget _buildScrollableBody(ThemeData theme, ColorScheme cs, bool isEn) {
    if (_isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 220),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (_error != null && _report == null) {
      final errMsg = _error == 'LOGIN_REQUIRED'
          ? (isEn
              ? 'Please sign in with your KMU account first.'
              : '請先登入高醫帳號後再查詢成績')
          : (isEn
              ? 'Unable to load WAC grades: $_error'
              : '無法取得 WAC 成績資料：$_error');
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 120),
          Icon(Icons.error_outline_rounded, size: 52, color: cs.error),
          const SizedBox(height: 14),
          Text(
            errMsg,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              isEn ? 'Pull down to refresh' : '向下拉動即可重新整理',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.outline,
              ),
            ),
          ),
        ],
      );
    }

    final report = _report;
    if (report == null ||
        (report.semesters.isEmpty && report.courses.isEmpty)) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 140),
          Icon(Icons.school_outlined, size: 56, color: cs.outline),
          const SizedBox(height: 12),
          Center(
            child: Text(
              isEn ? 'No grade records found yet' : '目前尚無歷年成績資料',
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              isEn ? 'Pull down to refresh' : '向下拉動即可重新整理',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.outline,
              ),
            ),
          ),
        ],
      );
    }

    final semesterIds = _extractSemesterIds(report);
    final selected = _selectedSemester ??
        (semesterIds.isNotEmpty ? semesterIds.first : _allSemestersKey);
    final showAll = selected == _allSemestersKey;

    final selectedSummary = showAll
        ? null
        : report.semesters
            .where((s) => s.semester == selected)
            .cast<WacSemesterSummary?>()
            .firstOrNull;

    final semesterCourses = showAll
        ? report.courses
        : report.courses.where((c) => c.semester == selected).toList();

    final availableCategories = <String>[
      _allCategoriesKey,
      for (final cat in ['必修', '選修', '通識'])
        if (semesterCourses.any((c) => c.category == cat)) cat,
    ];
    final activeCategory = availableCategories.contains(_selectedCategory)
        ? _selectedCategory
        : _allCategoriesKey;

    final visibleCourses = activeCategory == _allCategoriesKey
        ? semesterCourses
        : semesterCourses.where((c) => c.category == activeCategory).toList();

    final gradedCount = semesterCourses.where((c) => !c.isPending).length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (selectedSummary != null) ...[
          M3EntranceMotion(
            child: _ExpressiveSummaryCard(
              summary: selectedSummary,
              isEn: isEn,
              onSelectSemester: () => _showSemesterPickerSheet(
                context,
                semesterIds,
                selected,
                isEn,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ] else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => _showSemesterPickerSheet(
                context,
                semesterIds,
                selected,
                isEn,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEn ? 'All Semesters' : '全部學期',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: cs.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Row(
            children: [
              Text(
                isEn ? 'Courses' : '課程成績',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  gradedCount == semesterCourses.length
                      ? (isEn
                          ? '${semesterCourses.length} courses'
                          : '${semesterCourses.length} 門')
                      : (isEn
                          ? 'Released $gradedCount / ${semesterCourses.length}'
                          : '已公布 $gradedCount / ${semesterCourses.length}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (availableCategories.length > 2) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: M3ConnectedButtonGroup<String>(
              items: [
                for (final cat in availableCategories)
                  M3ConnectedButtonItem<String>(
                    value: cat,
                    label: _localizeCategory(cat, isEn),
                  ),
              ],
              selectedValue: activeCategory,
              onSelected: (cat) => setState(() => _selectedCategory = cat),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (visibleCourses.isNotEmpty)
          M3SegmentedContainer(
            outerRadius: 24,
            innerRadius: 6,
            spacing: 3,
            children: [
              for (final course in visibleCourses)
                _CourseGradeRow(
                  course: course,
                  showSemester: showAll,
                  isEn: isEn,
                  categoryLabel: _localizeCategory(course.category, isEn),
                  onTap: () => _showCourseDetailSheet(context, course, isEn),
                ),
            ],
          ),
      ],
    );
  }

  void _showSemesterPickerSheet(
    BuildContext context,
    List<String> semesterIds,
    String currentSelected,
    bool isEn,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final options = <String>[
      ...semesterIds,
      if (semesterIds.length > 1) _allSemestersKey,
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: cs.surfaceContainerLow,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn ? 'Select Semester' : '選擇學年度與學期',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: SingleChildScrollView(
                    child: M3SegmentedContainer(
                      outerRadius: 20,
                      innerRadius: 6,
                      spacing: 3,
                      children: [
                        for (final opt in options)
                          InkWell(
                            onTap: () {
                              setState(() => _selectedSemester = opt);
                              Navigator.of(ctx).pop();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    opt == _allSemestersKey
                                        ? (isEn ? 'All Semesters' : '全部學期')
                                        : opt,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: opt == currentSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: opt == currentSelected
                                          ? cs.primary
                                          : cs.onSurface,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (opt == currentSelected)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 20,
                                      color: cs.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCourseDetailSheet(
    BuildContext context,
    WacCourseGrade course,
    bool isEn,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final catText = _localizeCategory(course.category, isEn);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: cs.surfaceContainerLow,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDisplayCourseName(course.courseName),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                M3SegmentedContainer(
                  outerRadius: 20,
                  innerRadius: 6,
                  spacing: 3,
                  children: [
                    _DetailRow(
                      label: isEn ? 'Semester' : '學年-期',
                      value: course.semester,
                    ),
                    _DetailRow(
                      label: isEn ? 'Course Code' : '開課序號',
                      value: course.courseCode,
                    ),
                    _DetailRow(
                      label: isEn ? 'Category' : '選必修 / 通識別',
                      value: course.generalCategory.isNotEmpty &&
                              course.generalCategory != '非通識'
                          ? '$catText・${course.generalCategory}'
                          : catText,
                    ),
                    _DetailRow(
                      label: isEn ? 'Credits' : '學分數',
                      value: course.credits,
                    ),
                    _DetailRow(
                      label: isEn ? 'Grade' : '成績',
                      value: course.isPending
                          ? (isEn ? 'Pending' : '待公布（${course.status}）')
                          : course.scoreText,
                    ),
                    if (course.officeConfirm.isNotEmpty)
                      _DetailRow(
                        label: isEn ? 'Office Status' : '教務確認',
                        value: course.officeConfirm,
                      ),
                    if (course.countsForGraduation.isNotEmpty)
                      _DetailRow(
                        label: isEn ? 'Graduation Credit' : '計入畢業學分',
                        value: course.countsForGraduation == 'Y'
                            ? (isEn ? 'Yes' : '是')
                            : (isEn ? 'No' : '否'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ExpressiveSummaryCard extends StatelessWidget {
  const _ExpressiveSummaryCard({
    required this.summary,
    required this.isEn,
    required this.onSelectSemester,
  });

  final WacSemesterSummary summary;
  final bool isEn;
  final VoidCallback onSelectSemester;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final avg = summary.averageScore.trim();
    final hasAvg = avg.isNotEmpty && avg != '--';

    final earned = double.tryParse(summary.earnedCredits) ?? 0;
    final attempted = double.tryParse(summary.attemptedCredits) ?? 0;
    final progress = attempted > 0 ? (earned / attempted).clamp(0.0, 1.0) : 0.0;

    final rankText = (summary.classRank.isEmpty || summary.classRank == '--')
        ? '--'
        : '${summary.classRank} / ${summary.classSize}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onSelectSemester,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        summary.semester,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: cs.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isEn ? 'Semester Summary' : '學期摘要',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Average' : '成績平均',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onPrimaryContainer.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasAvg ? avg : '--',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onPrimaryContainer,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isEn ? 'Class Rank' : '班級名次',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onPrimaryContainer.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rankText,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEn ? 'Credits (Earned / Attempted)' : '實得 / 總修學分',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onPrimaryContainer.withValues(alpha: 0.78),
                ),
              ),
              Text(
                '${summary.earnedCredits.isEmpty ? '0' : summary.earnedCredits} / ${summary.attemptedCredits.isEmpty ? '--' : summary.attemptedCredits}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: cs.onPrimaryContainer.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseGradeRow extends StatelessWidget {
  const _CourseGradeRow({
    required this.course,
    required this.showSemester,
    required this.isEn,
    required this.categoryLabel,
    required this.onTap,
  });

  final WacCourseGrade course;
  final bool showSemester;
  final bool isEn;
  final String categoryLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final (Color catBg, Color catFg) = switch (course.category) {
      '必修' => (cs.primaryContainer, cs.onPrimaryContainer),
      '選修' => (cs.secondaryContainer, cs.onSecondaryContainer),
      '通識' => (cs.tertiaryContainer, cs.onTertiaryContainer),
      _ => (cs.surfaceContainerHighest, cs.onSurfaceVariant),
    };

    final metaParts = <String>[
      if (course.credits.isNotEmpty)
        isEn ? '${course.credits} cr' : '${course.credits} 學分',
      if (course.generalCategory.isNotEmpty && course.generalCategory != '非通識')
        course.generalCategory,
      if (showSemester && course.semester.isNotEmpty) course.semester,
    ];

    final Color badgeBg;
    final Color badgeFg;
    if (course.isPending) {
      badgeBg = cs.surfaceContainerHighest;
      badgeFg = cs.onSurfaceVariant;
    } else if (course.isPassed) {
      badgeBg = cs.primaryContainer;
      badgeFg = cs.onPrimaryContainer;
    } else {
      badgeBg = cs.errorContainer;
      badgeFg = cs.onErrorContainer;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDisplayCourseName(course.courseName),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (categoryLabel.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: catBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            categoryLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: catFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (metaParts.isNotEmpty)
                        Flexible(
                          child: Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              constraints: const BoxConstraints(minWidth: 64),
              padding: EdgeInsets.symmetric(
                horizontal: course.isPending ? 12 : 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Text(
                course.isPending
                    ? (isEn ? 'Pending' : '待公布')
                    : (course.scoreText.isEmpty ? '-' : course.scoreText),
                style: (course.isPending
                        ? theme.textTheme.labelMedium
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: badgeFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value.isEmpty ? '--' : value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
