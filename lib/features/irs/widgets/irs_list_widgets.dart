import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/irs_models.dart';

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
