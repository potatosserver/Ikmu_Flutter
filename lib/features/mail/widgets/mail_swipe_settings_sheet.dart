import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../providers/mail_providers.dart';

/// 郵件滑動手勢設定底部表單
class MailSwipeSettingsSheet {
  MailSwipeSettingsSheet._();

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final theme = Theme.of(context);
            final cs = theme.colorScheme;
            final l10n = AppLocalizations.of(context);
            final state = ref.watch(mailProvider);
            final notifier = ref.read(mailProvider.notifier);

            Widget buildActionSection({
              required IconData icon,
              required String title,
              required MailSwipeAction selected,
              required ValueChanged<MailSwipeAction> onSelected,
            }) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: cs.primary),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MailSwipeAction.values.map((action) {
                      final isChosen = selected == action;
                      return ChoiceChip(
                        avatar: Icon(
                          _swipeActionIcon(action),
                          size: 18,
                          color: isChosen
                              ? cs.onSecondaryContainer
                              : cs.onSurfaceVariant,
                        ),
                        label: Text(_swipeActionLabel(l10n, action)),
                        selected: isChosen,
                        showCheckmark: false,
                        onSelected: (_) => onSelected(action),
                      );
                    }).toList(),
                  ),
                ],
              );
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mailSwipeCustomizeTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.mailSwipeCustomizeDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    buildActionSection(
                      icon: Icons.swipe_right_rounded,
                      title: l10n.mailSwipeRight,
                      selected: state.swipeRightAction,
                      onSelected: (action) =>
                          notifier.setSwipeActions(rightAction: action),
                    ),
                    const SizedBox(height: 20),
                    buildActionSection(
                      icon: Icons.swipe_left_rounded,
                      title: l10n.mailSwipeLeft,
                      selected: state.swipeLeftAction,
                      onSelected: (action) =>
                          notifier.setSwipeActions(leftAction: action),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static IconData _swipeActionIcon(MailSwipeAction action) {
    switch (action) {
      case MailSwipeAction.toggleRead:
        return Icons.mark_email_unread_outlined;
      case MailSwipeAction.delete:
        return Icons.delete_outline_rounded;
      case MailSwipeAction.toggleStar:
        return Icons.star_outline_rounded;
      case MailSwipeAction.moveToInbox:
        return Icons.move_to_inbox_outlined;
      case MailSwipeAction.none:
        return Icons.block_rounded;
    }
  }

  static String _swipeActionLabel(
    AppLocalizations l10n,
    MailSwipeAction action,
  ) {
    switch (action) {
      case MailSwipeAction.toggleRead:
        return l10n.mailSwipeToggleRead;
      case MailSwipeAction.delete:
        return l10n.l10nUi_363f6fc5;
      case MailSwipeAction.toggleStar:
        return l10n.mailSwipeToggleStar;
      case MailSwipeAction.moveToInbox:
        return l10n.mailSwipeMoveToInbox;
      case MailSwipeAction.none:
        return l10n.mailSwipeNone;
    }
  }
}
