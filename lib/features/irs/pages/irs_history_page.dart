// IRS 學生歷史記錄頁面
// 對應 KMU IRS 學生端：作答記錄 / 提問記錄 / 考試詳情
// 完整對齊 IRSRecordActivity.java：getQAData + show99View

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/m3_expressive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../providers/irs_providers.dart';

class IrsHistoryPage extends ConsumerStatefulWidget {
  const IrsHistoryPage({super.key});

  @override
  ConsumerState<IrsHistoryPage> createState() => _IrsHistoryPageState();
}

class _IrsHistoryPageState extends ConsumerState<IrsHistoryPage> {
  @override
  void initState() {
    super.initState();
    // 僅於進入頁面時觸發一次載入，避免 studentClasses 為空時每次 rebuild 都無限重試閃爍
    Future.microtask(() {
      if (!mounted) return;
      final s = ref.read(irsProvider);
      if (s.studentClasses.isEmpty && !s.isLoadingHistory) {
        ref.read(irsProvider.notifier).loadStudentClasses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(irsProvider);
    final notifier = ref.read(irsProvider.notifier);

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.irsHistoryTitle),
      ),
      body: state.isLoadingHistory && state.studentClasses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.historyError != null
              ? _buildError(context, state.historyError!, notifier)
              : state.studentClasses.isEmpty
                  ? _buildEmptyState(context)
                  : _buildCourseSelector(context, state, notifier, ref),
    );
  }

  Widget _buildError(BuildContext context, String error, IrsNotifier notifier) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).l10nUi_0c830cfa,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => notifier.loadStudentClasses(),
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).commonRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.class_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).l10nUi_cd0c8358,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).irsPullToRefresh,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseSelector(BuildContext context, IrsState state, IrsNotifier notifier, WidgetRef ref) {
    return Column(
      children: [
        // 課程選擇（下拉選單）
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).irsSelectCourse,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: state.selectedCourseId?.isNotEmpty == true ? state.selectedCourseId : null,
                isExpanded: true,
                items: state.studentClasses.map((course) {
                  return DropdownMenuItem<String>(
                    value: course.id,
                    child: Text(
                      formatDisplayCourseName(
                        course.localizedName(Localizations.localeOf(context)),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (courseId) {
                  if (courseId != null) {
                    notifier.setSelectedCourseId(courseId);
                    _loadRecords(context, notifier, courseId);
                  }
                },
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).irsSelectCourse,
                  prefixIcon: const Icon(Icons.school_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              // Tab
              _RecordTabs(
                state: state,
                notifier: notifier,
              ),
            ],
          ),
        ),
        // 記錄列表
        Expanded(
          child: state.isLoadingHistory
              ? const Center(child: CircularProgressIndicator())
              : state.historyError != null
                  ? Center(child: Text(state.historyError!))
                  : (state.historyTab == 0
                          ? state.answerRecords
                          : state.askRecords)
                      .isEmpty
                      ? _buildNoRecordsState(context, state.historyTab)
                      : _buildRecordsList(context, state, notifier, ref),
        ),
      ],
    );
  }

  void _loadRecords(BuildContext context, IrsNotifier notifier, String courseId) {
    logger.d('[IRS_HISTORY] 選擇課程: $courseId，載入作答/提問記錄');
    notifier.loadAnswerRecords(courseId);
    notifier.loadAskRecords(courseId);
  }

  Widget _buildNoRecordsState(BuildContext context, int historyTab) {
    final isAskTab = historyTab == 1;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isAskTab ? Icons.question_answer_outlined : Icons.assignment_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            isAskTab
                ? AppLocalizations.of(context).irsHistoryNoAsks
                : AppLocalizations.of(context).irsHistoryNoAnswers,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            isAskTab
                ? AppLocalizations.of(context).irsHistoryNoQuestionsYet
                : AppLocalizations.of(context).irsHistorySelectCourseHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsList(BuildContext context, IrsState state, IrsNotifier notifier, WidgetRef ref) {
    final records = state.historyTab == 0 ? state.answerRecords : state.askRecords;
    final selectedCourseId = state.selectedCourseId;

    return RefreshIndicator(
      onRefresh: () {
        if (selectedCourseId != null && selectedCourseId.isNotEmpty) {
          if (state.historyTab == 0) {
            return notifier.loadAnswerRecords(selectedCourseId);
          } else {
            return notifier.loadAskRecords(selectedCourseId);
          }
        }
        return Future.value();
      },
      child: Column(
        children: [
          Expanded(
            child: context.isWideAspect
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 120,
                    ),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return _RecordCard(
                        record: record,
                        onTap: () async {
                          try {
                            await notifier.loadExamDetail(record);
                            if (context.mounted) {
                              final latestState = ref.read(irsProvider);
                              _showExamDetailDialog(context, latestState, record);
                            }
                          } catch (e) {
                            logger.w('[IRS_HISTORY] 載入詳情失敗', error: e);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(AppLocalizations.of(context).l10nUi_f4035317(e))),
                              );
                            }
                          }
                        },
                      );
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return _RecordCard(
                        record: record,
                        onTap: () async {
                          try {
                            await notifier.loadExamDetail(record);
                            if (context.mounted) {
                              // 重新讀取最新 state，確保 examDetail 已更新
                              final latestState = ref.read(irsProvider);
                              _showExamDetailDialog(context, latestState, record);
                            }
                          } catch (e) {
                            logger.w('[IRS_HISTORY] 載入詳情失敗', error: e);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(AppLocalizations.of(context).l10nUi_f4035317(e))),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              records.isEmpty
                  ? (state.historyTab == 0
                      ? AppLocalizations.of(context).irsHistoryNoAnswers
                      : AppLocalizations.of(context).irsHistoryNoAsks)
                  : AppLocalizations.of(context).irsHistoryCount(records.length),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 記錄分頁標籤 (Material 3 SegmentedButton)
class _RecordTabs extends ConsumerWidget {
  const _RecordTabs({
    required this.state,
    required this.notifier,
  });

  final IrsState state;
  final IrsNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return M3ConnectedButtonGroup<int>(
      items: [
        M3ConnectedButtonItem<int>(
          value: 0,
          label: l10n.irsHistoryAnswerTab,
          icon: Icons.assignment_turned_in_outlined,
        ),
        M3ConnectedButtonItem<int>(
          value: 1,
          label: l10n.irsHistoryAskTab,
          icon: Icons.question_answer_outlined,
        ),
      ],
      selectedValue: state.historyTab,
      onSelected: notifier.setHistoryTab,
    );
  }
}

/// 記錄卡片
class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onTap,
  });

  final IrsAnswerRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPassed = record.myScore >= (record.totalScore / 2);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      (record.title?.isNotEmpty == true)
                          ? record.title!
                          : (record.courseName?.isNotEmpty == true
                              ? formatDisplayCourseName(record.courseName!)
                              : AppLocalizations.of(context).irsHistoryRecordTitle),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: record.totalScore == 0
                          ? theme.colorScheme.surfaceContainerHighest
                          : (isPassed
                              ? theme.colorScheme.tertiaryContainer
                              : theme.colorScheme.secondaryContainer),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      record.totalScore == 0
                          ? AppLocalizations.of(context).irsUnscored
                          : AppLocalizations.of(context).l10nUi_f05525bf(record.myScore, record.totalScore),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: record.totalScore == 0
                            ? theme.colorScheme.onSurfaceVariant
                            : (isPassed
                                ? theme.colorScheme.onTertiaryContainer
                                : theme.colorScheme.onSecondaryContainer),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.access_time,
                    label: record.answerTime ?? record.askTime ?? '',
                    color: theme.colorScheme.secondary,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 資訊晶片
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// 歷史記錄詳情對話框 (M3 風格，對應原版 show99View / IRSRecordActivity.GetExamData)
/// - questionType == "99" (試卷): 顯示 examDetail.subQuestions (subquList)
/// - 單題 ("1"/"2"/"3"/"4"): 顯示該筆記錄的選項與分數
void _showExamDetailDialog(BuildContext context, IrsState state, IrsAnswerRecord record) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final examDetail = state.examDetail;
  final isExamPaper = record.isExamPaper;

  // M3: 決定狀態 Chip
  final bool hasScore = record.totalScore > 0;
  final bool isCorrect = record.correct == true;
  final bool isWrong = record.correct == false;
  Widget statusChip;
  if (!hasScore) {
    statusChip = Chip(
      label: Text(AppLocalizations.of(context).irsUnscored, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
      backgroundColor: colorScheme.surfaceContainerHighest,
      side: BorderSide(color: colorScheme.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  } else if (isCorrect) {
    statusChip = Chip(
      label: Text(AppLocalizations.of(context).irsCorrect, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onTertiaryContainer)),
      backgroundColor: colorScheme.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  } else if (isWrong) {
    statusChip = Chip(
      label: Text(AppLocalizations.of(context).irsWrong, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onErrorContainer)),
      backgroundColor: colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  } else {
    statusChip = Chip(
      label: Text(AppLocalizations.of(context).l10nUi_f05525bf(record.myScore, record.totalScore), style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
      backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
      side: BorderSide(color: colorScheme.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  }

  showDialog(
    context: context,
    useRootNavigator: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.92,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // M3 Header: 標題 + 狀態 Chip + 關閉按鈕
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.courseName?.isNotEmpty == true
                                ? formatDisplayCourseName(record.courseName!)
                                : (record.courseId?.isNotEmpty == true
                                    ? record.courseId!
                                    : AppLocalizations.of(context).irsHistoryRecordTitle),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            record.answerTime ?? record.askTime ?? '',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    statusChip,
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close),
                      iconSize: 20,
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // 內容區
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 得分 (M3: 移到 Header 狀態 Chip，這裡保留作為詳細顯示)
                      if (hasScore) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppLocalizations.of(context).irsScoreLabel(record.myScore, record.totalScore),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 題目
                      Text(
                        AppLocalizations.of(context).l10nUi_4ed5f9a4,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // M3 題目卡片: surfaceContainerLowest + 16dp 圓角 + outlineVariant 邊框
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          record.title ?? record.description ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                          softWrap: true,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 我的答案 / 正確性（試卷題不顯示頂層「未作答/答錯」，改於各子題內顯示）
                      if (!isExamPaper) ...[
                        Builder(
                          builder: (context) {
                            final isHidden = record.hideAns == true;
                            final myAnsText = (record.myAnswer == null ||
                                    record.myAnswer!.isEmpty)
                                ? AppLocalizations.of(context).irsNotAnswered
                                : record.myAnswer!;
                            final Color statusColor;
                            IconData? statusIcon;
                            String statusLabel = '';

                            if (isHidden) {
                              statusColor = colorScheme.onSurfaceVariant;
                              statusIcon = Icons.help_outline_rounded;
                              statusLabel = AppLocalizations.of(context).irsAnswerNotReleased;
                            } else if (record.correct == true) {
                              statusColor = colorScheme.tertiary;
                              statusIcon = Icons.check_circle_rounded;
                              statusLabel = AppLocalizations.of(context).irsCorrect;
                            } else if (record.correct == false) {
                              statusColor = colorScheme.error;
                              statusIcon = Icons.cancel_rounded;
                              statusLabel = AppLocalizations.of(context).irsWrong;
                            } else {
                              statusColor = colorScheme.onSurfaceVariant;
                            }

                            return Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 16,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context).irsMyAnswerPrefix(myAnsText),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    softWrap: true,
                                  ),
                                ),
                                if (statusIcon != null) ...[
                                  const SizedBox(width: 8),
                                  Icon(statusIcon, size: 16, color: statusColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    statusLabel,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 試卷子題列表 (questionType == 99)
                      if (isExamPaper && examDetail != null && examDetail.subQuestions.isNotEmpty) ...[
                        Text(
                          AppLocalizations.of(context).irsExamDetailTitle(examDetail.subQuestions.length),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...examDetail.subQuestions.asMap().entries.map((entry) {
                          final index = entry.key;
                          final sub = entry.value;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            color: colorScheme.surfaceContainerLowest,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: colorScheme.outlineVariant),
                            ),
                            elevation: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${index + 1}. ${sub.description}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (sub.imgPath != null && sub.imgPath!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    OutlinedButton.icon(
                                      onPressed: () => _showHistoryImageDialog(
                                        context,
                                        sub.imgPath!,
                                      ),
                                      icon: const Icon(Icons.image_outlined, size: 18),
                                      label: Text(AppLocalizations.of(context).l10nUi_d5ff8264),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  _buildSubQuestionDetail(context, theme, sub),
                                ],
                              ),
                            ),
                          );
                        }),
                      ] else if (!isExamPaper && record.options != null && record.options!.isNotEmpty) ...[
                        // 單題：M3 風格選項卡片
                        Builder(
                          builder: (context) {
                            final isAnswerHidden = record.hideAns == true;
                            final stdTokens = _splitAnswerTokens(record.stdAnswer);
                            final myTokens = _splitAnswerTokens(record.myAnswer);
                            final hasAnyOptCorrect = record.options!.any(
                              (o) => o['correct'] == true,
                            );
                            final hasPublishedAnswer = !isAnswerHidden &&
                                (hasAnyOptCorrect || stdTokens.isNotEmpty);

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).l10nUi_308e00f0,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    if (isAnswerHidden) ...[
                                      const SizedBox(width: 8),
                                      Chip(
                                        label: Text(
                                          AppLocalizations.of(context).irsStdAnswerNotReleased,
                                          style: theme.textTheme.labelSmall?.copyWith(
                                            color: colorScheme.onSecondaryContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        backgroundColor: colorScheme.secondaryContainer,
                                        side: BorderSide.none,
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...record.options!.map((opt) {
                                  final optKey = opt['optKey']?.toString().trim() ?? '';
                                  final optVal = opt['optVal']?.toString() ?? '';
                                  final isSelected = myTokens.contains(optKey) ||
                                      record.myAnswer?.trim() == optKey;
                                  final rawOptCorrect = opt['correct'] == true ||
                                      stdTokens.contains(optKey);

                                  // 判定選項視覺狀態：
                                  // 1. 若尚未公佈正確答案 (hideAns=true)：僅標示「我的答案」(藍色中性)，絕不誤標「答錯」
                                  // 2. 若後端未在 optionList/stdAnswer 標記正確選項，但 record.correct == true：選中項顯示「答對」
                                  // 3. 若已公佈正確答案：依正確與否標示「答對 / 正確答案 / 答錯」
                                  final bool showAsCorrect;
                                  final bool showAsWrong;
                                  final bool showAsNeutralSelected;

                                  if (isAnswerHidden) {
                                    showAsCorrect = false;
                                    showAsWrong = false;
                                    showAsNeutralSelected = isSelected;
                                  } else if (hasPublishedAnswer) {
                                    showAsCorrect = rawOptCorrect ||
                                        (isSelected && record.correct == true);
                                    showAsWrong = isSelected && !showAsCorrect;
                                    showAsNeutralSelected = false;
                                  } else {
                                    // 後端未附標準答案選項標記，改依 record.correct 判定
                                    showAsCorrect = isSelected && record.correct == true;
                                    showAsWrong = isSelected && record.correct == false;
                                    showAsNeutralSelected =
                                        isSelected && record.correct == null;
                                  }

                                  Color bgColor;
                                  Color borderColor;
                                  IconData? circleIcon;
                                  Color? circleIconColor;
                                  Widget? statusChip;

                                  if (showAsCorrect) {
                                    bgColor = colorScheme.tertiaryContainer;
                                    borderColor = colorScheme.tertiary;
                                    circleIcon = Icons.check_rounded;
                                    circleIconColor = colorScheme.onTertiary;
                                    statusChip = Chip(
                                      label: Text(
                                        isSelected ? AppLocalizations.of(context).irsCorrect : AppLocalizations.of(context).irsCorrectAnswer,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onTertiaryContainer,
                                        ),
                                      ),
                                      backgroundColor: colorScheme.tertiaryContainer,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 0,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    );
                                  } else if (showAsWrong) {
                                    bgColor = colorScheme.errorContainer;
                                    borderColor = colorScheme.error;
                                    circleIcon = Icons.close_rounded;
                                    circleIconColor = colorScheme.onError;
                                    statusChip = Chip(
                                      label: Text(
                                        AppLocalizations.of(context).irsWrong,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onErrorContainer,
                                        ),
                                      ),
                                      backgroundColor: colorScheme.errorContainer,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 0,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    );
                                  } else if (showAsNeutralSelected) {
                                    bgColor = colorScheme.primaryContainer;
                                    borderColor = colorScheme.primary;
                                    circleIcon = Icons.check_rounded;
                                    circleIconColor = colorScheme.onPrimary;
                                    statusChip = Chip(
                                      label: Text(
                                        AppLocalizations.of(context).irsMyAnswer,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                      backgroundColor: colorScheme.primaryContainer,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 0,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    );
                                  } else {
                                    bgColor = colorScheme.surfaceContainerLowest;
                                    borderColor = colorScheme.outlineVariant;
                                    circleIcon = null;
                                    circleIconColor = null;
                                    statusChip = null;
                                  }

                                  final isHighlighted =
                                      showAsCorrect || showAsWrong || showAsNeutralSelected;

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    color: bgColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(color: borderColor, width: 1.5),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: isHighlighted
                                                  ? borderColor
                                                  : Colors.transparent,
                                              border: Border.all(
                                                color: borderColor,
                                                width: 2,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: circleIcon != null
                                                ? Icon(
                                                    circleIcon,
                                                    size: 14,
                                                    color: circleIconColor,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              RegExp(r'^\s*\(?\d+[\)\.、]')
                                                      .hasMatch(optVal)
                                                  ? optVal
                                                  : '$optKey. $optVal',
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                color: colorScheme.onSurface,
                                              ),
                                              softWrap: true,
                                            ),
                                          ),
                                          if (statusChip != null) statusChip,
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ],

                      const SizedBox(height: 16),

                      // 標準答案（未隱藏時才顯示）
                      if (record.hideAns != true &&
                          record.stdAnswer?.isNotEmpty == true) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(context).irsStdAnswerPrefix(record.stdAnswer ?? ''),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 分數說明
                      if (record.scoreDesc?.isNotEmpty == true) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                record.scoreDesc!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 圖片
                      if (record.imgPath?.isNotEmpty == true) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(context).irsContainsImage(record.imgPath ?? ''),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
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

Set<String> _splitAnswerTokens(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const <String>{};
  return raw
      .split(RegExp(r'[_,，、\s]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet();
}

Widget _buildSubQuestionDetail(BuildContext context, ThemeData theme, IrsSubQuestion sub) {
  final colorScheme = theme.colorScheme;
  final isHidden = sub.hideAns;
  final myTokens = _splitAnswerTokens(sub.myAnswer);
  final stdTokens = _splitAnswerTokens(sub.stdAnswer);
  final hasAnyOptCorrect = sub.optionList?.any((o) => o.correct) ?? false;
  final hasPublishedAnswer =
      !isHidden && (hasAnyOptCorrect || stdTokens.isNotEmpty);

  switch (sub.questionType) {
    case 2: // 單選
    case 3: // 多選
      if (sub.optionList != null && sub.optionList!.isNotEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isHidden)
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Text(
                  AppLocalizations.of(context).irsStdAnswerNotReleased,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ...sub.optionList!.map<Widget>((opt) {
              final key = opt.optKey.trim();
              final isSelected =
                  myTokens.contains(key) || sub.myAnswer?.trim() == key;
              final rawCorrect = opt.correct || stdTokens.contains(key);

              final bool showCorrect;
              final bool showWrong;
              final bool showNeutralSelected;
              if (isHidden) {
                showCorrect = false;
                showWrong = false;
                showNeutralSelected = isSelected;
              } else if (hasPublishedAnswer) {
                showCorrect = rawCorrect || (isSelected && sub.correct);
                showWrong = isSelected && !showCorrect;
                showNeutralSelected = false;
              } else {
                showCorrect = isSelected && sub.correct;
                showWrong = false;
                showNeutralSelected = isSelected && !sub.correct;
              }

              final Color circleColor;
              IconData? icon;
              if (showCorrect) {
                circleColor = colorScheme.tertiary;
                icon = Icons.check_rounded;
              } else if (showWrong) {
                circleColor = colorScheme.error;
                icon = Icons.close_rounded;
              } else if (showNeutralSelected) {
                circleColor = colorScheme.primary;
                icon = Icons.check_rounded;
              } else {
                circleColor = Colors.transparent;
                icon = null;
              }

              return Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: circleColor,
                        border: Border.all(
                          color: icon != null
                              ? circleColor
                              : colorScheme.outlineVariant,
                        ),
                        shape: sub.questionType == 3
                            ? BoxShape.rectangle
                            : BoxShape.circle,
                        borderRadius: sub.questionType == 3
                            ? BorderRadius.circular(4)
                            : null,
                      ),
                      child: icon != null
                          ? Icon(icon, size: 12, color: colorScheme.onPrimary)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${opt.optKey}. ${opt.optVal}',
                        style: theme.textTheme.bodySmall,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      }
      return const SizedBox.shrink();
    case 4: // 填空
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // M3: 填空題卡片化
          Card(
            color: theme.colorScheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.edit_note,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context).irsFillInBlank,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      sub.myAnswer?.isEmpty == true ? AppLocalizations.of(context).irsNotAnswered : sub.myAnswer!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  if (sub.stdAnswer?.isNotEmpty == true) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.verified,
                          size: 16,
                          color: theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).irsStdAnswerPrefix(sub.stdAnswer ?? ''),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.tertiary,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    default:
      return const SizedBox.shrink();
  }
}

/// 顯示 IRS 歷史記錄題目／子題圖片預覽對話框
Future<void> _showHistoryImageDialog(
  BuildContext context,
  String imagePath,
) async {
  const irsImageBaseUrl = 'https://mbms.kmu.edu.tw:443/KmuIrs/file.serv?fileID=';
  final imageUrl =
      imagePath.startsWith('http') ? imagePath : '$irsImageBaseUrl$imagePath';

  showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (ctx) => Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).irsImagePreview,
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<Response<List<int>>>(
              future: Dio().get<List<int>>(
                imageUrl,
                options: Options(responseType: ResponseType.bytes),
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final bytes = snapshot.data?.data;
                if (snapshot.hasError || bytes == null || bytes.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      AppLocalizations.of(context).irsImageLoadFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: InteractiveViewer(
                    maxScale: 3.5,
                    child: Image.memory(Uint8List.fromList(bytes)),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).commonClose),
            ),
          ],
        ),
      ),
    ),
  );
}
