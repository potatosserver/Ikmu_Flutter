// 校園信箱狀態模型與篩選邏輯（從 mail_providers.dart 拆分）

import '../models/mail_models.dart';

/// 郵件列表左右滑動自訂動作
enum MailSwipeAction {
  toggleRead,
  delete,
  toggleStar,
  moveToInbox,
  none;

  static MailSwipeAction fromKey(String? raw, MailSwipeAction fallback) {
    for (final v in MailSwipeAction.values) {
      if (v.name == raw) return v;
    }
    return fallback;
  }
}

class MailState {
  const MailState({
    this.config,
    this.folders = const <MailFolder>[],
    this.currentFolder = const MailFolder(
      path: 'INBOX',
      name: 'INBOX',
      type: MailFolderType.inbox,
    ),
    this.messages = const <MailMessage>[],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.totalCount = 0,
    this.error,
    this.searchQuery = '',
    this.filter = MailFilter.all,
    this.selectedUids = const <int>{},
    this.isDemoMode = false,
    this.swipeRightAction = MailSwipeAction.toggleRead,
    this.swipeLeftAction = MailSwipeAction.delete,
  });

  final MailAccountConfig? config;
  final List<MailFolder> folders;
  final MailFolder currentFolder;
  final List<MailMessage> messages;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int totalCount;
  final String? error;
  final String searchQuery;
  final MailFilter filter;
  final Set<int> selectedUids;
  final bool isDemoMode;
  final MailSwipeAction swipeRightAction;
  final MailSwipeAction swipeLeftAction;

  bool get isSelectionMode => selectedUids.isNotEmpty;

  bool get isInTrash =>
      currentFolder.type == MailFolderType.trash ||
      (trashMailboxPath != null && currentFolder.path == trashMailboxPath);

  String get inboxMailboxPath {
    final inbox = folders.where((f) => f.type == MailFolderType.inbox);
    return inbox.isNotEmpty ? inbox.first.path : 'INBOX';
  }

  int get inboxUnreadCount {
    final inbox = folders.where((f) => f.type == MailFolderType.inbox);
    if (inbox.isNotEmpty) return inbox.first.unreadCount;
    return messages.where((m) => !m.isRead).length;
  }

  String? get sentMailboxPath {
    final sent = folders.where((f) => f.type == MailFolderType.sent);
    return sent.isNotEmpty ? sent.first.path : null;
  }

  String? get draftsMailboxPath {
    final drafts = folders.where((f) => f.type == MailFolderType.drafts);
    return drafts.isNotEmpty ? drafts.first.path : null;
  }

  String? get trashMailboxPath {
    final trash = folders.where((f) => f.type == MailFolderType.trash);
    return trash.isNotEmpty ? trash.first.path : null;
  }

  List<MailMessage> get filteredMessages => filterMessages(
        messages: messages,
        filter: filter,
        searchQuery: searchQuery,
      );

  static List<MailMessage> filterMessages({
    required List<MailMessage> messages,
    required MailFilter filter,
    required String searchQuery,
  }) {
    final q = searchQuery.trim().toLowerCase();
    return messages.where((m) {
      switch (filter) {
        case MailFilter.all:
          break;
        case MailFilter.unread:
          if (m.isRead) return false;
          break;
        case MailFilter.starred:
          if (!m.isStarred) return false;
          break;
        case MailFilter.hasAttachment:
          if (!m.hasAttachments) return false;
          break;
      }
      if (q.isNotEmpty) {
        final matchSubject = m.subject.toLowerCase().contains(q);
        final matchSender = m.senderDisplay.toLowerCase().contains(q) ||
            m.fromAddress.toLowerCase().contains(q);
        final matchSnippet = m.snippet.toLowerCase().contains(q);
        if (!matchSubject && !matchSender && !matchSnippet) return false;
      }
      return true;
    }).toList();
  }

  static const Object _unset = Object();

  MailState copyWith({
    Object? config = _unset,
    List<MailFolder>? folders,
    MailFolder? currentFolder,
    List<MailMessage>? messages,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? totalCount,
    Object? error = _unset,
    String? searchQuery,
    MailFilter? filter,
    Set<int>? selectedUids,
    bool? isDemoMode,
    MailSwipeAction? swipeRightAction,
    MailSwipeAction? swipeLeftAction,
  }) {
    return MailState(
      config: identical(config, _unset)
          ? this.config
          : config as MailAccountConfig?,
      folders: folders ?? this.folders,
      currentFolder: currentFolder ?? this.currentFolder,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      error: identical(error, _unset) ? this.error : error as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      selectedUids: selectedUids ?? this.selectedUids,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      swipeRightAction: swipeRightAction ?? this.swipeRightAction,
      swipeLeftAction: swipeLeftAction ?? this.swipeLeftAction,
    );
  }
}
