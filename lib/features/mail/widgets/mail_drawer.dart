import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import 'mail_settings_sheet.dart';
import 'mail_swipe_settings_sheet.dart';

/// Gmail 風格郵件資料夾側邊抽屜
class MailDrawer extends StatelessWidget {
  const MailDrawer({
    super.key,
    required this.state,
    required this.notifier,
  });

  final MailState state;
  final MailNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final selectedIdx = state.folders.indexWhere(
      (f) => f.path == state.currentFolder.path,
    );

    return NavigationDrawer(
      selectedIndex: selectedIdx >= 0 ? selectedIdx : 0,
      onDestinationSelected: (index) {
        Navigator.pop(context);
        if (index >= 0 && index < state.folders.length) {
          notifier.selectFolder(state.folders[index]);
        }
      },
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: cs.primaryContainer,
                    child: Icon(
                      Icons.mail_outline_rounded,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.mailTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                state.config?.email ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Divider(indent: 16, endIndent: 16),
        ...state.folders.map((f) {
          final isSelected = f.path == state.currentFolder.path;
          final displayCount = _drawerFolderCount(f);
          return NavigationDrawerDestination(
            icon: Icon(_folderIcon(f.type)),
            label: Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _localizedFolderName(f, l10n),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (displayCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, right: 12),
                      child: Text(
                        displayCount > 999 ? '999+' : '$displayCount',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 13,
                          color: isSelected
                              ? cs.onSecondaryContainer
                              : cs.onSurfaceVariant,
                          fontWeight: (isSelected || f.unreadCount > 0)
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        const Divider(indent: 16, endIndent: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            leading: const Icon(Icons.swipe_rounded),
            title: Text(l10n.mailSwipeSettingsTitle),
            onTap: () {
              Navigator.pop(context);
              MailSwipeSettingsSheet.show(context);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            leading: const Icon(Icons.tune_rounded),
            title: Text(l10n.mailSettingsTitle),
            onTap: () {
              Navigator.pop(context);
              MailSettingsSheet.show(context);
            },
          ),
        ),
      ],
    );
  }

  static int _drawerFolderCount(MailFolder folder) {
    switch (folder.type) {
      case MailFolderType.inbox:
        return folder.unreadCount;
      case MailFolderType.drafts:
        return folder.totalCount;
      case MailFolderType.junk:
        return folder.unreadCount > 0 ? folder.unreadCount : folder.totalCount;
      case MailFolderType.trash:
      case MailFolderType.custom:
        return folder.unreadCount;
      case MailFolderType.sent:
      case MailFolderType.starred:
        return 0;
    }
  }

  static IconData _folderIcon(MailFolderType type) {
    switch (type) {
      case MailFolderType.inbox:
        return Icons.inbox_rounded;
      case MailFolderType.starred:
        return Icons.star_outline_rounded;
      case MailFolderType.sent:
        return Icons.send_outlined;
      case MailFolderType.drafts:
        return Icons.drafts_outlined;
      case MailFolderType.junk:
        return Icons.report_gmailerrorred_outlined;
      case MailFolderType.trash:
        return Icons.delete_outline_rounded;
      case MailFolderType.custom:
        return Icons.folder_outlined;
    }
  }

  static String _localizedFolderName(
    MailFolder folder,
    AppLocalizations l10n,
  ) {
    switch (folder.type) {
      case MailFolderType.inbox:
        return l10n.mailFolderInbox;
      case MailFolderType.starred:
        return l10n.mailFolderStarred;
      case MailFolderType.sent:
        return l10n.mailFolderSent;
      case MailFolderType.drafts:
        return l10n.mailFolderDrafts;
      case MailFolderType.junk:
        return l10n.mailFolderJunk;
      case MailFolderType.trash:
        return l10n.mailFolderTrash;
      case MailFolderType.custom:
        return folder.name;
    }
  }
}
