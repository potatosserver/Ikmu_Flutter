import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import '../services/mail_shortcut_service.dart';
import 'mail_settings_sheet.dart';
import 'mail_swipe_settings_sheet.dart';

/// Gmail 風格郵件資料夾側邊抽屜（僅於展開時獨立訂閱資料夾與信箱地址欄位）
class MailDrawer extends ConsumerWidget {
  const MailDrawer({
    super.key,
    this.onPinShortcut,
  });

  final VoidCallback? onPinShortcut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final showPinShortcut = ref.watch(mailShortcutSupportedProvider);
    final (folders, currentFolderPath, accountEmail) = ref.watch(
      mailProvider.select(
        (s) => (s.folders, s.currentFolder.path, s.config?.email ?? ''),
      ),
    );
    final notifier = ref.read(mailProvider.notifier);
    final selectedIdx = folders.indexWhere(
      (f) => f.path == currentFolderPath,
    );

    return NavigationDrawer(
      selectedIndex: selectedIdx >= 0 ? selectedIdx : 0,
      onDestinationSelected: (index) {
        Navigator.pop(context);
        if (index >= 0 && index < folders.length) {
          notifier.selectFolder(folders[index]);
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
                accountEmail,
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
        ...folders.map((f) {
          final isSelected = f.path == currentFolderPath;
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
        if (showPinShortcut)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              leading: const Icon(Icons.add_to_home_screen_rounded),
              title: Text(l10n.mailPinShortcutTitle),
              onTap: () {
                Navigator.pop(context);
                onPinShortcut?.call();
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
