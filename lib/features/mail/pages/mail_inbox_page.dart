// 高醫校內信箱主頁面（Gmail / Material 3 完整介面）
// 功能：
// - 膠囊搜尋列 + 左側資料夾抽屜（收件匣/星號/寄件備份/草稿/垃圾郵件/垃圾桶/自訂）
// - 快速篩選標籤（全部/未讀/已加星號/有附件）
// - 長按或點擊頭像進入多選批次模式（批次標記已讀/未讀、加星號、刪除）
// - 左右滑動快捷操作（右滑切換已讀、左滑刪除）
// - 下拉重新整理 + 捲動到底自動載入更多舊信
// - 右下角懸浮「撰寫」按鈕 + 信箱伺服器設定表單

import 'package:flutter/material.dart';
import '../../../shared/widgets/m3_expressive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import '../services/mail_shortcut_service.dart';
import '../widgets/mail_drawer.dart';
import '../widgets/mail_settings_sheet.dart';
import '../widgets/mail_swipe_settings_sheet.dart';
import 'mail_compose_page.dart';
import 'mail_detail_page.dart';

void _showMailSnackBarWidget(BuildContext context, SnackBar snackBar) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: snackBar.content,
        action: snackBar.action,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 88, 16),
        duration: const Duration(seconds: 3),
      ),
    );
}

void _showMailSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  _showMailSnackBarWidget(
    context,
    SnackBar(
      content: Text(message),
      action: action,
    ),
  );
}

typedef _MailInboxSlice = ({
  MailFolder currentFolder,
  bool isInTrash,
  List<MailMessage> messages,
  bool showInitialLoading,
  String? visibleError,
  bool isLoadingMore,
  bool hasMore,
  int totalCount,
  String searchQuery,
  MailFilter filter,
  Set<int> selectedUids,
  bool isDemoMode,
  MailSwipeAction swipeRightAction,
  MailSwipeAction swipeLeftAction,
});

class MailInboxPage extends ConsumerStatefulWidget {
  const MailInboxPage({super.key});

  @override
  ConsumerState<MailInboxPage> createState() => _MailInboxPageState();
}

class _MailInboxPageState extends ConsumerState<MailInboxPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  MailMessage? _activeMessage;
  String? _lastFolderPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 220), () {
        if (mounted) {
          ref.read(mailProvider.notifier).initialize();
        }
      });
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

  Future<void> _openDetail(MailMessage message, {required bool isTwoPane}) async {
    if (ref.read(mailProvider).currentFolder.type == MailFolderType.drafts) {
      await _openCompose(message);
      return;
    }
    if (isTwoPane) {
      setState(() => _activeMessage = message);
      return;
    }
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MailDetailPage(initialMessage: message),
      ),
    );
  }

  Future<void> _pinMailShortcut() async {
    final l10n = AppLocalizations.of(context);
    final supported = ref.read(mailShortcutSupportedProvider);
    final requested = await requestPinMailShortcut(
      supportedOverride: supported,
    );
    if (!mounted) return;
    _showMailSnackBar(
      context,
      requested
          ? l10n.mailPinShortcutRequested
          : l10n.mailPinShortcutUnsupported,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = ref.watch(
      mailProvider.select<_MailInboxSlice>(
        (s) => (
          currentFolder: s.currentFolder,
          isInTrash: s.isInTrash,
          messages: s.messages,
          showInitialLoading: s.isLoading && s.messages.isEmpty,
          visibleError: s.messages.isEmpty ? s.error : null,
          isLoadingMore: s.isLoadingMore,
          hasMore: s.hasMore,
          totalCount: s.totalCount,
          searchQuery: s.searchQuery,
          filter: s.filter,
          selectedUids: s.selectedUids,
          isDemoMode: s.isDemoMode,
          swipeRightAction: s.swipeRightAction,
          swipeLeftAction: s.swipeLeftAction,
        ),
      ),
    );
    final isSelectionMode = state.selectedUids.isNotEmpty;
    final notifier = ref.read(mailProvider.notifier);
    final messages = MailState.filterMessages(
      messages: state.messages,
      filter: state.filter,
      searchQuery: state.searchQuery,
    );
    final size = MediaQuery.sizeOf(context);
    final orientation = MediaQuery.orientationOf(context);
    final isTwoPane = size.width >= 600 &&
        (orientation == Orientation.landscape || size.width >= 840);

    // 資料夾切換時清空右欄選取狀態
    if (_lastFolderPath != state.currentFolder.path) {
      _lastFolderPath = state.currentFolder.path;
      _activeMessage = null;
    }

    // 同步目前閱讀中郵件的最新狀態（例如標記星號／已讀）；若已被刪除則清空
    MailMessage? resolvedActive = _activeMessage;
    if (resolvedActive != null && state.messages.isNotEmpty) {
      final match = state.messages.where(
        (m) =>
            m.uid == resolvedActive!.uid &&
            m.mailboxPath == resolvedActive.mailboxPath,
      );
      if (match.isNotEmpty) {
        resolvedActive = match.first;
      } else {
        resolvedActive = null;
        _activeMessage = null;
      }
    }

    final listColumn = Column(
      children: [
            // 非多選模式下顯示 Gmail 風格頂部搜尋列（左側選單鈕 + 中央無框膠囊搜尋 + 右側設定鈕）
            if (!isSelectionMode)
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
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(24),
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

            // 多選模式下顯示 Gmail 風格「☐ 全選」列
            if (isSelectionMode)
              _buildSelectAllBar(context, state, messages, notifier),

            // 目前資料夾標題與快速篩選 Chips（多選模式下收合以維持介面清爽）
            if (!isSelectionMode) ...[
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
              if (state.messages.isNotEmpty ||
                  state.filter != MailFilter.all ||
                  state.searchQuery.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: M3ConnectedButtonGroup<MailFilter>(
                  items: [
                    M3ConnectedButtonItem<MailFilter>(
                      value: MailFilter.all,
                      label: l10n.classroomAll,
                    ),
                    M3ConnectedButtonItem<MailFilter>(
                      value: MailFilter.unread,
                      label: l10n.mailFilterUnread,
                    ),
                    M3ConnectedButtonItem<MailFilter>(
                      value: MailFilter.starred,
                      label: l10n.mailFilterStarred,
                    ),
                    M3ConnectedButtonItem<MailFilter>(
                      value: MailFilter.hasAttachment,
                      label: l10n.mailFilterAttachments,
                    ),
                  ],
                  selectedValue: state.filter,
                  onSelected: notifier.setFilter,
                ),
                ),
                ),
              const SizedBox(height: 4),
            ],

            // 垃圾桶專屬提示橫幅（含「立即清空垃圾桶」按鈕）
            if (state.isInTrash && state.messages.isNotEmpty)
              _buildTrashBanner(context, notifier),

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
                  isTwoPane: isTwoPane,
                  activeMessage: resolvedActive,
                ),
              ),
            ),
          ],
        );

    final composeFab = isSelectionMode
        ? null
        : FloatingActionButton(
            onPressed: () => _openCompose(),
            tooltip: l10n.mailComposeAction,
            child: const Icon(Icons.edit_outlined),
          );

    if (!isTwoPane) {
      return Scaffold(
        key: _scaffoldKey,
        drawer: MailDrawer(onPinShortcut: _pinMailShortcut),
        appBar: isSelectionMode
            ? _buildSelectionAppBar(context, state, notifier, l10n)
            : null,
        body: SafeArea(child: listColumn),
        floatingActionButton: composeFab,
      );
    }

    final leftPaneWidth = (size.width * 0.38).clamp(300.0, 420.0);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: cs.surfaceContainerLow,
      drawer: MailDrawer(onPinShortcut: _pinMailShortcut),
      appBar: isSelectionMode
          ? _buildSelectionAppBar(context, state, notifier, l10n)
          : null,
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: leftPaneWidth,
              child: Stack(
                children: [
                  listColumn,
                  if (composeFab != null)
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: composeFab,
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
                child: Material(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: resolvedActive == null
                      ? _buildEmptyDetailPane(theme, cs, l10n)
                      : MailDetailView(
                          key: ValueKey<String>(
                            '${resolvedActive.mailboxPath}_${resolvedActive.uid}',
                          ),
                          initialMessage: resolvedActive,
                          embedded: true,
                          onCloseOrDismissed: () =>
                              setState(() => _activeMessage = null),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyDetailPane(
    ThemeData theme,
    ColorScheme cs,
    AppLocalizations l10n,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            M3ScallopedAvatar(
              size: 72,
              backgroundColor: cs.secondaryContainer,
              child: Icon(
                Icons.mark_email_read_outlined,
                size: 32,
                color: cs.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.mailSelectConversation,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.mailSelectConversationHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildSelectionAppBar(
    BuildContext context,
    _MailInboxSlice state,
    MailNotifier notifier,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    final selectedList = state.selectedUids.toList();
    final selectedMsgs =
        state.messages.where((m) => state.selectedUids.contains(m.uid));
    final anyUnread = selectedMsgs.any((m) => !m.isRead);
    final anyUnstarred = selectedMsgs.any((m) => !m.isStarred);
    final isInTrash = state.isInTrash;

    return AppBar(
      backgroundColor: cs.surfaceContainerLow,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: notifier.clearSelection,
      ),
      title: Text(
        '${selectedList.length}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      actions: [
        if (isInTrash)
          IconButton(
            icon: const Icon(Icons.move_to_inbox_outlined),
            tooltip: AppLocalizations.of(context).l10nUi_ca5e8d48,
            onPressed: () async {
              await notifier.restoreFromTrash(selectedList);
              if (!context.mounted) return;
              _showMailSnackBarWidget(context, 
                SnackBar(
                  content: Text(AppLocalizations.of(context).l10nUi_2f5dbae7(selectedList.length)),
                ),
              );
            },
          ),
        IconButton(
          icon: Icon(
            isInTrash
                ? Icons.delete_forever_outlined
                : Icons.delete_outline_rounded,
          ),
          tooltip: isInTrash ? AppLocalizations.of(context).l10nUi_25226fcd : l10n.mailDeleteAction,
          onPressed: () async {
            if (isInTrash) {
              final confirmed = await _confirmPermanentDelete(
                context,
                count: selectedList.length,
              );
              if (!confirmed) return;
            }
            await notifier.deleteMessages(selectedList);
            if (!context.mounted) return;
            _showMailSnackBarWidget(context, 
              SnackBar(
                content: Text(isInTrash ? AppLocalizations.of(context).l10nUi_0acb6831 : l10n.mailDeleted),
              ),
            );
          },
        ),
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
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) async {
            if (value == 'star') {
              await notifier.setStarredStatus(
                selectedList,
                isStarred: anyUnstarred,
              );
              notifier.clearSelection();
            } else if (value == 'move_inbox') {
              await notifier.restoreFromTrash(selectedList);
              if (!context.mounted) return;
              _showMailSnackBarWidget(context, 
                SnackBar(
                  content: Text(AppLocalizations.of(context).l10nUi_ebd7834b(selectedList.length)),
                ),
              );
            } else if (value == 'swipe_settings') {
              await MailSwipeSettingsSheet.show(context);
            }
          },
          itemBuilder: (ctx) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'star',
              child: Row(
                children: [
                  Icon(
                    anyUnstarred
                        ? Icons.star_outline_rounded
                        : Icons.star_border_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(anyUnstarred ? AppLocalizations.of(context).l10nUi_fb896629 : AppLocalizations.of(context).l10nUi_df360c78),
                ],
              ),
            ),
            if (!isInTrash && state.currentFolder.type != MailFolderType.inbox)
              PopupMenuItem<String>(
                value: 'move_inbox',
                child: Row(
                  children: [
                    Icon(Icons.move_to_inbox_outlined, size: 20),
                    SizedBox(width: 12),
                    Text(AppLocalizations.of(context).mailSwipeMoveToInbox),
                  ],
                ),
              ),
            PopupMenuItem<String>(
              value: 'swipe_settings',
              child: Row(
                children: [
                  const Icon(Icons.swipe_rounded, size: 20),
                  const SizedBox(width: 12),
                  Text(l10n.mailSwipeSettingsTitle),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectAllBar(
    BuildContext context,
    _MailInboxSlice state,
    List<MailMessage> messages,
    MailNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final visibleUids = messages.map((m) => m.uid).toList();
    final allSelected = visibleUids.isNotEmpty &&
        visibleUids.every((uid) => state.selectedUids.contains(uid));

    return Material(
      color: cs.surfaceContainerHigh.withValues(alpha: 0.45),
      child: InkWell(
        onTap: () {
          if (allSelected) {
            notifier.clearSelection();
          } else {
            notifier.selectAll(visibleUids);
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                allSelected
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 22,
                color: allSelected ? cs.primary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 16),
              Text(
                allSelected ? AppLocalizations.of(context).mailDeselectAll : AppLocalizations.of(context).irsBgSelectAll,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrashBanner(BuildContext context, MailNotifier notifier) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.delete_outline_rounded,
              size: 22,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).mailTrashBannerHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      useRootNavigator: false,
                      builder: (ctx) => AlertDialog(
                        title: Text(AppLocalizations.of(context).mailEmptyTrashNow),
                        content: Text(
                          AppLocalizations.of(context).mailEmptyTrashConfirm,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(AppLocalizations.of(context).commonCancel),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                              foregroundColor: cs.onError,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(AppLocalizations.of(context).l10nUi_363f6fc5),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                    await notifier.emptyTrash();
                    if (!context.mounted) return;
                    _showMailSnackBarWidget(context, 
                      SnackBar(content: Text(AppLocalizations.of(context).l10nUi_4d2d110f)),
                    );
                  },
                  child: Text(
                    AppLocalizations.of(context).mailEmptyTrashNow,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmPermanentDelete(
    BuildContext context, {
    required int count,
  }) async {
    final cs = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).l10nUi_73fe0b78),
        content: Text(AppLocalizations.of(context).l10nUi_81219be8(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).l10nUi_25226fcd),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Widget _buildBodyContent(
    BuildContext context,
    _MailInboxSlice state,
    List<MailMessage> messages,
    MailNotifier notifier,
    AppLocalizations l10n, {
    required bool isTwoPane,
    required MailMessage? activeMessage,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (state.showInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.visibleError != null) {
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
            state.visibleError!,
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
        final isActive = isTwoPane &&
            activeMessage != null &&
            activeMessage.uid == msg.uid &&
            activeMessage.mailboxPath == msg.mailboxPath;
        return _buildMailTile(
          context,
          msg,
          isSelected,
          state,
          notifier,
          l10n,
          isTwoPane: isTwoPane,
          isActive: isActive,
        );
      },
    );
  }


  IconData _swipeActionIcon(
    MailSwipeAction action, {
    MailMessage? msg,
    bool isInTrash = false,
  }) {
    switch (action) {
      case MailSwipeAction.toggleRead:
        if (msg != null && msg.isRead) {
          return Icons.mark_email_unread_outlined;
        }
        return Icons.mark_email_read_outlined;
      case MailSwipeAction.delete:
        return isInTrash
            ? Icons.delete_forever_outlined
            : Icons.delete_outline_rounded;
      case MailSwipeAction.toggleStar:
        if (msg != null && msg.isStarred) {
          return Icons.star_border_rounded;
        }
        return Icons.star_rounded;
      case MailSwipeAction.moveToInbox:
        return Icons.move_to_inbox_outlined;
      case MailSwipeAction.none:
        return Icons.block_rounded;
    }
  }

  Color _swipeActionBgColor(MailSwipeAction action, ColorScheme cs) {
    switch (action) {
      case MailSwipeAction.toggleRead:
        return cs.primary;
      case MailSwipeAction.delete:
        return cs.error;
      case MailSwipeAction.toggleStar:
        return const Color(0xFFD97706);
      case MailSwipeAction.moveToInbox:
        return const Color(0xFF0F766E);
      case MailSwipeAction.none:
        return cs.surfaceContainerHighest;
    }
  }

  Color _swipeActionFgColor(MailSwipeAction action, ColorScheme cs) {
    switch (action) {
      case MailSwipeAction.toggleRead:
        return cs.onPrimary;
      case MailSwipeAction.delete:
        return cs.onError;
      case MailSwipeAction.toggleStar:
      case MailSwipeAction.moveToInbox:
        return Colors.white;
      case MailSwipeAction.none:
        return cs.onSurfaceVariant;
    }
  }

  Widget _buildSwipeBackground({
    required MailSwipeAction action,
    required Alignment alignment,
    required MailMessage msg,
    required bool isInTrash,
    required ColorScheme cs,
  }) {
    final bg = _swipeActionBgColor(action, cs);
    final fg = _swipeActionFgColor(action, cs);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Icon(
        _swipeActionIcon(action, msg: msg, isInTrash: isInTrash),
        color: fg,
      ),
    );
  }

  Widget _buildMailTile(
    BuildContext context,
    MailMessage msg,
    bool isSelected,
    _MailInboxSlice state,
    MailNotifier notifier,
    AppLocalizations l10n, {
    required bool isTwoPane,
    required bool isActive,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rightAction = state.swipeRightAction;
    final leftAction = state.swipeLeftAction;
    final isInTrash = state.isInTrash;
    final isSelectionMode = state.selectedUids.isNotEmpty;

    DismissDirection swipeDirection;
    if (isSelectionMode) {
      swipeDirection = DismissDirection.none;
    } else if (rightAction != MailSwipeAction.none &&
        leftAction != MailSwipeAction.none) {
      swipeDirection = DismissDirection.horizontal;
    } else if (rightAction != MailSwipeAction.none) {
      swipeDirection = DismissDirection.startToEnd;
    } else if (leftAction != MailSwipeAction.none) {
      swipeDirection = DismissDirection.endToStart;
    } else {
      swipeDirection = DismissDirection.none;
    }

    return Dismissible(
      key: ValueKey<String>('${msg.mailboxPath}_${msg.uid}'),
      direction: swipeDirection,
      background: _buildSwipeBackground(
        action: rightAction,
        alignment: Alignment.centerLeft,
        msg: msg,
        isInTrash: isInTrash,
        cs: cs,
      ),
      secondaryBackground: _buildSwipeBackground(
        action: leftAction,
        alignment: Alignment.centerRight,
        msg: msg,
        isInTrash: isInTrash,
        cs: cs,
      ),
      confirmDismiss: (direction) async {
        final action = direction == DismissDirection.startToEnd
            ? rightAction
            : leftAction;
        switch (action) {
          case MailSwipeAction.toggleRead:
            await notifier.setReadStatus(<int>[msg.uid], isRead: !msg.isRead);
            return false;
          case MailSwipeAction.toggleStar:
            await notifier.setStarredStatus(
              <int>[msg.uid],
              isStarred: !msg.isStarred,
            );
            return false;
          case MailSwipeAction.moveToInbox:
            if (state.currentFolder.type == MailFolderType.inbox) {
              if (context.mounted) {
                _showMailSnackBarWidget(context, 
                  SnackBar(content: Text(AppLocalizations.of(context).l10nUi_cb5835aa)),
                );
              }
              return false;
            }
            return true;
          case MailSwipeAction.delete:
            if (isInTrash) {
              return _confirmPermanentDelete(context, count: 1);
            }
            return true;
          case MailSwipeAction.none:
            return false;
        }
      },
      onDismissed: (direction) async {
        final action = direction == DismissDirection.startToEnd
            ? rightAction
            : leftAction;
        if (action == MailSwipeAction.moveToInbox) {
          final sourcePath = state.currentFolder.path;
          await notifier.restoreFromTrash(<int>[msg.uid]);
          if (!context.mounted) return;
          _showMailSnackBar(
            context,
            AppLocalizations.of(context).l10nUi_af0f4fb1,
            action: SnackBarAction(
              label: l10n.mailUndo,
              onPressed: () =>
                  notifier.moveMessages(<int>[msg.uid], sourcePath),
            ),
          );
        } else if (action == MailSwipeAction.delete) {
          await notifier.deleteMessages(<int>[msg.uid]);
          if (!context.mounted) return;
          _showMailSnackBar(
            context,
            isInTrash
                ? AppLocalizations.of(context).l10nUi_0acb6831
                : l10n.mailDeleted,
            action: isInTrash
                ? null
                : SnackBarAction(
                    label: l10n.mailUndo,
                    onPressed: () => notifier.restoreFromTrash(<int>[msg.uid]),
                  ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Material(
          color: isSelected
              ? cs.primaryContainer.withValues(alpha: 0.72)
              : (isActive ? cs.secondaryContainer : cs.surface),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (isSelectionMode) {
                notifier.toggleSelection(msg.uid);
              } else {
                _openDetail(msg, isTwoPane: isTwoPane);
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


}
