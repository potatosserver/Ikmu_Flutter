import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/irs_models.dart';

/// 即時題目秒數倒數膠囊（以 ValueListenableBuilder 隔離每秒重繪，不觸發整頁 rebuild）
class IrsQuestionCountdownBadge extends StatelessWidget {
  const IrsQuestionCountdownBadge({
    required this.periodNotifier,
    super.key,
  });

  final ValueListenable<int> periodNotifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: periodNotifier,
      builder: (context, periodCount, _) {
        if (periodCount <= 0) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: periodCount <= 10
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${periodCount}s',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      },
    );
  }
}

/// 即時題目倒數進度條（以 ValueListenableBuilder 隔離每秒重繪，不觸發整頁 rebuild）
class IrsQuestionCountdownBar extends StatelessWidget {
  const IrsQuestionCountdownBar({
    required this.periodNotifier,
    required this.totalPeriod,
    super.key,
  });

  final ValueListenable<int> periodNotifier;
  final int totalPeriod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: periodNotifier,
      builder: (context, periodCount, _) {
        if (periodCount <= 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: LinearProgressIndicator(
            value: totalPeriod > 0
                ? (periodCount / totalPeriod).clamp(0.0, 1.0)
                : 0,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: periodCount <= 10
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}

/// 多題連答倒數計時晶片（以 ValueListenableBuilder 隔離每秒重繪，不觸發整頁 rebuild）
class IrsPaperFillCountdownChip extends StatelessWidget {
  const IrsPaperFillCountdownChip({
    required this.ctPeriodNotifier,
    required this.formatCountdown,
    super.key,
  });

  final ValueListenable<int> ctPeriodNotifier;
  final String Function(int totalSeconds) formatCountdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ValueListenableBuilder<int>(
      valueListenable: ctPeriodNotifier,
      builder: (context, ctPeriodCount, _) {
        if (ctPeriodCount <= 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ctPeriodCount <= 30
                  ? cs.errorContainer
                  : cs.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.timer_outlined,
                  size: 14,
                  color: ctPeriodCount <= 30
                      ? cs.onErrorContainer
                      : cs.onPrimaryContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  formatCountdown(ctPeriodCount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: ctPeriodCount <= 30
                        ? cs.onErrorContainer
                        : cs.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 連線狀態徽章
class IrsConnectionBadge extends StatelessWidget {
  const IrsConnectionBadge({
    super.key,
    required this.isConnected,
    required this.label,
    required this.color,
  });

  final bool isConnected;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected ? Icons.check_circle : Icons.sync,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 問卷卡片
class IrsQuestionnaireCard extends StatelessWidget {
  const IrsQuestionnaireCard({
    super.key,
    required this.questionnaire,
    required this.onTap,
  });

  final IrsQuestionnaire questionnaire;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSubmitted = questionnaire.isSubmitted;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: InkWell(
        onTap: isSubmitted ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      questionnaire.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isSubmitted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '已完成',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                questionnaire.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IrsInfoChip(
                    icon: Icons.help_outline,
                    label: AppLocalizations.of(context).l10nUi_da3fb5bb(questionnaire.questionCount),
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  IrsInfoChip(
                    icon: Icons.access_time,
                    label: _formatTimeRange(questionnaire.startTime, questionnaire.endTime),
                    color: theme.colorScheme.secondary,
                  ),
                  if (questionnaire.category != null) ...[
                    const SizedBox(width: 8),
                    IrsInfoChip(
                      icon: Icons.category_outlined,
                      label: questionnaire.category!,
                      color: theme.colorScheme.tertiary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeRange(String start, String end) {
    try {
      final startDate = DateTime.parse(start);
      final endDate = DateTime.parse(end);
      return '${startDate.month}/${startDate.day} - ${endDate.month}/${endDate.day}';
    } catch (_) {
      return '$start - $end';
    }
  }
}

/// 資訊晶片
class IrsInfoChip extends StatelessWidget {
  const IrsInfoChip({
    super.key,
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
