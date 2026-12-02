// 高醫校內信箱主頁面（Gmail / Material 3 完整介面）
// 功能：
// - 膠囊搜尋列 + 左側資料夾抽屜（收件匣/星號/寄件備份/草稿/垃圾郵件/垃圾桶/自訂）
// - 快速篩選標籤（全部/未讀/已加星號/有附件）
// - 長按或點擊頭像進入多選批次模式（批次標記已讀/未讀、加星號、刪除）
// - 左右滑動快捷操作（右滑切換已讀、左滑刪除）
// - 下拉重新整理 + 捲動到底自動載入更多舊信
// - 右下角懸浮「撰寫」按鈕 + 信箱伺服器設定表單

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import '../widgets/mail_settings_sheet.dart';
import 'mail_compose_page.dart';
import 'mail_detail_page.dart';

class MailInboxPage extends ConsumerStatefulWidget {
  const MailInboxPage({super.key});

  @override
  ConsumerState<MailInboxPage> createState() => _MailInboxPageState();
}

class _MailInboxPageState extends ConsumerState<MailInboxPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mailProvider.notifier).initialize();
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      ref.read(mailProvider.notifier).loadMore();
    }
  }

  String _localizedFolderName(MailFolder folder, AppLocalizations l10n) {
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

  IconData _folderIcon(MailFolderType type) {
    switch (type) {
      case MailFolderType.inbox:
        return Icons.inbox_outlined;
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

  String _formatRelativeDate(DateTime dt, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(dt.year, dt.month, dt.day);
    final diffDays = today.difference(dateOnly).inDays;
    if (diffDays == 0) {
      return DateFormat('HH:mm').format(dt);
    }
    if (diffDays == 1) {
      return l10n.mailYesterday;
    }
    if (dt.year == now.year) {
      return DateFormat('MM/dd').format(dt);
    }
    return DateFormat('yy/MM/dd').format(dt);
  }

  Color _avatarColor(String seed, ColorScheme cs) {
    final palette = <Color>[
      cs.primary,
      const Color(0xFF0F766E),
      const Color(0xFF4338CA),
      const Color(0xFFB45309),
      const Color(0xFFBE185D),
      const Color(0xFF0369A1),
    ];
    return palette[seed.hashCode.abs() % palette.length];
  }

  Future<void> _openCompose([MailMessage? draft]) async {
    await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MailComposePage(
          mode: draft != null
              ? MailComposeMode.editDraft
              : MailComposeMode.newMail,
          originalMessage: draft,
        ),
      ),
    );
  }

  Future<void> _openDetail(MailMessage message) async {
    if (ref.read(mailProvider).currentFolder.type == MailFolderType.drafts) {
      await _openCompose(message);
      return;
    }
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MailDetailPage(initialMessage: message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = ref.watch(mailProvider);
    final notifier = ref.read(mailProvider.notifier);
    final messages = state.filteredMessages;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: cs.surfaceContainerLow,
      drawer: _buildDrawer(context, state, notifier, l10n),
      appBar: state.isSelectionMode
          ? _buildSelectionAppBar(context, state, notifier, l10n)
          : null,
      body: SafeArea(
        child: Column(
          children: [
            // 非多選模式下顯示 Gmail 風格頂部搜尋列（左側選單鈕 + 中央無框膠囊搜尋 + 右側設定鈕）
            if (!state.isSelectionMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      tooltip: l10n.mailFoldersTooltip,
                      onPressed: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                    ),
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: cs.outlineVariant.withValues(alpha: 0.45),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: notifier.setSearchQuery,
                                textAlignVertical: TextAlignVertical.center,
                                style: theme.textTheme.bodyMedium,
                                decoration: InputDecoration(
                                  hintText: l10n.mailSearchHint(
                                    _localizedFolderName(
                                      state.currentFolder,
                                      l10n,
                                    ),
                                  ),
                                  hintStyle:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            if (state.searchQuery.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchCtrl.clear();
                                  notifier.setSearchQuery('');
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune_rounded),
                      tooltip: l10n.mailSettingsTitle,
                      onPressed: () => MailSettingsSheet.show(context),
                    ),
                  ],
                ),
              ),

            // 目前資料夾標題與快速篩選 Chips
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Row(
                children: [
                  Text(
                    _localizedFolderName(state.currentFolder, l10n),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  if (state.totalCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '(${state.totalCount})',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (state.isDemoMode)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.tertiaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Demo',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: <Widget>[
                  _buildFilterChip(
                    label: l10n.mailFilterAll,
                    selected: state.filter == MailFilter.all,
                    onTap: () => notifier.setFilter(MailFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: l10n.mailFilterUnread,
                    selected: state.filter == MailFilter.unread,
                    onTap: () => notifier.setFilter(MailFilter.unread),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: l10n.mailFilterStarred,
                    selected: state.filter == MailFilter.starred,
                    onTap: () => notifier.setFilter(MailFilter.starred),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: l10n.mailFilterAttachments,
                    selected: state.filter == MailFilter.hasAttachment,
                    onTap: () => notifier.setFilter(MailFilter.hasAttachment),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // 主清單區域
            Expanded(
              child: RefreshIndicator(
                onRefresh: notifier.refresh,
                child: _buildBodyContent(
                  context,
                  state,
                  messages,
                  notifier,
                  l10n,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: state.isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () => _openCompose(),
              tooltip: l10n.mailComposeAction,
              child: const Icon(Icons.edit_outlined),
            ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
      showCheckmark: false,
    );
  }

  PreferredSizeWidget _buildSelectionAppBar(
    BuildContext context,
    MailState state,
    MailNotifier notifier,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    final selectedList = state.selectedUids.toList();
    final anyUnread = state.messages
        .where((m) => state.selectedUids.contains(m.uid))
        .any((m) => !m.isRead);

    return AppBar(
      backgroundColor: cs.surfaceContainerHigh,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: notifier.clearSelection,
      ),
      title: Text('${selectedList.length}'),
      actions: [
        IconButton(
          icon: Icon(
            anyUnread
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
          ),
          tooltip: anyUnread ? l10n.mailMarkRead : l10n.mailMarkUnread,
          onPressed: () async {
            await notifier.setReadStatus(selectedList, isRead: anyUnread);
            notifier.clearSelection();
          },
        ),
        IconButton(
          icon: const Icon(Icons.star_outline_rounded),
          tooltip: l10n.mailFolderStarred,
          onPressed: () async {
            await notifier.setStarredStatus(selectedList, isStarred: true);
            notifier.clearSelection();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          tooltip: l10n.mailDeleteAction,
          onPressed: () async {
            await notifier.deleteMessages(selectedList);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.mailDeleted)),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBodyContent(
    BuildContext context,
    MailState state,
    List<MailMessage> messages,
    MailNotifier notifier,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (state.isLoading && state.messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.messages.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 48),
          Icon(
            Icons.mark_email_unread_outlined,
            size: 56,
            color: cs.error.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.mailConnectFailedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.error!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => MailSettingsSheet.show(context),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(l10n.mailSettingsTitle),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () => notifier.initialize(forceReload: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.commonRetry),
              ),
            ],
          ),
        ],
      );
    }

    if (messages.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 72),
          Icon(
            Icons.inbox_outlined,
            size: 60,
            color: cs.onSurfaceVariant.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.mailEmptyFolder,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: messages.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= messages.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: state.isLoadingMore
                  ? const CircularProgressIndicator(strokeWidth: 2.5)
                  : TextButton(
                      onPressed: notifier.loadMore,
                      child: Text(l10n.mailLoadMore),
                    ),
            ),
          );
        }

        final msg = messages[index];
        final isSelected = state.selectedUids.contains(msg.uid);
        return _buildMailTile(context, msg, isSelected, state, notifier, l10n);
      },
    );
  }

  Widget _buildMailTile(
    BuildContext context,
    MailMessage msg,
    bool isSelected,
    MailState state,
    MailNotifier notifier,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Dismissible(
      key: ValueKey<String>('${msg.mailboxPath}_${msg.uid}'),
      background: Container(
        color: cs.primary,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Icon(
          msg.isRead
              ? Icons.mark_email_unread_outlined
              : Icons.mark_email_read_outlined,
          color: cs.onPrimary,
        ),
      ),
      secondaryBackground: Container(
        color: cs.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Icon(Icons.delete_outline_rounded, color: cs.onError),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await notifier.setReadStatus(<int>[msg.uid], isRead: !msg.isRead);
          return false;
        }
        return true;
      },
      onDismissed: (_) async {
        await notifier.deleteMessages(<int>[msg.uid]);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.mailDeleted)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Material(
          color: isSelected
              ? cs.primaryContainer.withValues(alpha: 0.55)
              : cs.surface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (state.isSelectionMode) {
                notifier.toggleSelection(msg.uid);
              } else {
                _openDetail(msg);
              }
            },
            onLongPress: () => notifier.toggleSelection(msg.uid),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 頭像（點擊切換多選）
                  GestureDetector(
                    onTap: () => notifier.toggleSelection(msg.uid),
                    child: CircleAvatar(
                      radius: 21,
                      backgroundColor: isSelected
                          ? cs.primary
                          : _avatarColor(msg.fromAddress, cs),
                      child: isSelected
                          ? Icon(Icons.check_rounded, color: cs.onPrimary)
                          : Text(
                              msg.senderInitial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // 寄件者、主旨、內文摘要
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                msg.senderDisplay,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: msg.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatRelativeDate(msg.date, l10n),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: msg.isRead
                                    ? cs.onSurfaceVariant
                                    : cs.primary,
                                fontWeight: msg.isRead
                                    ? FontWeight.w400
                                    : FontWeight.w700,
                              ),
                            ),
                            if (!msg.isRead)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(left: 6),
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          msg.subject.isEmpty
                              ? l10n.mailNoSubject
                              : msg.subject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                msg.isRead ? FontWeight.w400 : FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                msg.snippet,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (msg.hasAttachments) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                                color: cs.onSurfaceVariant,
                              ),
                            ],
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => notifier.setStarredStatus(
                                <int>[msg.uid],
                                isStarred: !msg.isStarred,
                              ),
                              child: Icon(
                                msg.isStarred
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 20,
                                color: msg.isStarred
                                    ? const Color(0xFFF59E0B)
                                    : cs.onSurfaceVariant
                                        .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildDrawer(
    BuildContext context,
    MailState state,
    MailNotifier notifier,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final selectedIdx = state.folders
        .indexWhere((f) => f.path == state.currentFolder.path);

    return NavigationDrawer(
      selectedIndex: selectedIdx >= 0 ? selectedIdx : 0,
      onDestinationSelected: (idx) {
        Navigator.pop(context);
        if (idx >= 0 && idx < state.folders.length) {
          notifier.selectFolder(state.folders[idx]);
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
        ...state.folders.map(
          (f) => NavigationDrawerDestination(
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
                  if (f.unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${f.unreadCount}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const Divider(indent: 16, endIndent: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
}
