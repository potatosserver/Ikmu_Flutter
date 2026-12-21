// 高醫校內信箱 Riverpod 狀態管理
// 支援自動帶入高醫登入帳密（u學號@kmu.edu.tw）、手動覆寫設定、分頁載入、多選批次操作與審查示範模式

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/review_demo_account.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/providers.dart';
import '../models/mail_models.dart';
import '../services/kmu_mail_service.dart';

final kmuMailServiceProvider = Provider<KmuMailService>((ref) {
  final service = KmuMailService();
  ref.onDispose(() {
    service.disconnect();
  });
  return service;
});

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

  List<MailMessage> get filteredMessages {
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

final mailProvider = StateNotifierProvider<MailNotifier, MailState>((ref) {
  return MailNotifier(ref);
});

class MailNotifier extends StateNotifier<MailState> {
  MailNotifier(this._ref) : super(const MailState()) {
    Future.microtask(prefetchUnreadCount);
    _ref.listen(authControllerProvider, (prev, next) {
      final prevId = prev?.userId ?? '';
      final nextId = next.userId ?? '';
      if (nextId.isNotEmpty && nextId != prevId) {
        _hasSyncedFoldersOnce = false;
        _hasLoadedInboxMessages = false;
        Future.microtask(() => prefetchUnreadCount(force: true));
      }
    });
  }

  final Ref _ref;
  bool _isPrefetching = false;
  bool _hasSyncedFoldersOnce = false;
  bool _hasLoadedInboxMessages = false;
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  static const String _keyEmail = 'kmu_mail_custom_email';
  static const String _keyPassword = 'kmu_mail_custom_password';
  static const String _keyImapHost = 'kmu_mail_imap_host';
  static const String _keyImapPort = 'kmu_mail_imap_port';
  static const String _keySmtpHost = 'kmu_mail_smtp_host';
  static const String _keySmtpPort = 'kmu_mail_smtp_port';
  static const String _inboxCacheKey = 'kmu_mail_inbox_cache_v1';
  static const String _prefSwipeRight = 'kmu_mail_swipe_right_v1';
  static const String _prefSwipeLeft = 'kmu_mail_swipe_left_v1';

  // 示範帳號用的本機信件庫
  List<MailMessage> _demoStore = <MailMessage>[];

  KmuMailService get _service => _ref.read(kmuMailServiceProvider);

  Future<void> _loadSwipePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final right = MailSwipeAction.fromKey(
        prefs.getString(_prefSwipeRight),
        MailSwipeAction.toggleRead,
      );
      final left = MailSwipeAction.fromKey(
        prefs.getString(_prefSwipeLeft),
        MailSwipeAction.delete,
      );
      state = state.copyWith(
        swipeRightAction: right,
        swipeLeftAction: left,
      );
    } catch (_) {}
  }

  Future<void> setSwipeActions({
    MailSwipeAction? rightAction,
    MailSwipeAction? leftAction,
  }) async {
    final nextRight = rightAction ?? state.swipeRightAction;
    final nextLeft = leftAction ?? state.swipeLeftAction;
    state = state.copyWith(
      swipeRightAction: nextRight,
      swipeLeftAction: nextLeft,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSwipeRight, nextRight.name);
      await prefs.setString(_prefSwipeLeft, nextLeft.name);
    } catch (_) {}
  }

  void selectAll(List<int> uids) {
    state = state.copyWith(selectedUids: uids.toSet());
  }

  /// 背景預載收件匣快取與資料夾未讀數量（供首頁徽章即時顯示與同步）
  Future<void> prefetchUnreadCount({bool force = false}) async {
    if (_isPrefetching) return;
    _isPrefetching = true;
    try {
      final auth = _ref.read(authControllerProvider);
      final userId = auth.userId ?? '';
      if (userId.isEmpty) return;

      if (ReviewDemoAccount.isDemoUser(userId)) {
        if (state.folders.isEmpty) {
          _initDemoData();
        }
        return;
      }

      final config = state.config ?? await _loadAccountConfig();
      if (!config.isValid) return;

      if (state.folders.isEmpty || state.messages.isEmpty) {
        await _hydrateInboxCache(config.email);
      }

      if (!force && state.folders.isNotEmpty && _hasSyncedFoldersOnce) {
        return;
      }

      final folders = await _service.listFolders(config);
      _hasSyncedFoldersOnce = true;
      state = state.copyWith(
        config: config,
        folders: folders,
      );
      await _saveInboxCache(
        config.email,
        state.messages,
        folders: folders,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 背景預載未讀數失敗: $e');
    } finally {
      _isPrefetching = false;
    }
  }

  /// 初始化信箱（自動帶入高醫帳密或讀取自訂設定，並載入資料夾與收件匣）
  Future<void> initialize({bool forceReload = false}) async {
    await _loadSwipePreferences();
    if (!forceReload &&
        _hasLoadedInboxMessages &&
        state.folders.isNotEmpty &&
        state.error == null) {
      return;
    }

    final auth = _ref.read(authControllerProvider);
    final userId = auth.userId ?? '';
    final isDemo = ReviewDemoAccount.isDemoUser(userId);

    if (isDemo) {
      _initDemoData();
      return;
    }

    final config = await _loadAccountConfig();
    state = state.copyWith(
      config: config,
      isLoading: true,
      error: null,
      isDemoMode: false,
      selectedUids: const <int>{},
    );

    if (!config.isValid) {
      state = state.copyWith(
        isLoading: false,
        error: '尚未設定信箱帳號或密碼，請點擊右上角齒輪設定您的高醫信箱。',
      );
      return;
    }

    // 先讀取本機收件匣快取秒開畫面，再於背景同步最新郵件
    if (state.messages.isEmpty) {
      await _hydrateInboxCache(config.email);
    }

    try {
      final folders = await _service.listFolders(config);
      final inbox = folders.firstWhere(
        (f) => f.type == MailFolderType.inbox,
        orElse: () => folders.first,
      );
      final page = await _service.fetchMessages(
        config: config,
        folder: inbox,
      );
      state = state.copyWith(
        folders: folders,
        currentFolder: inbox,
        messages: page.messages,
        totalCount: page.totalCount,
        hasMore: page.hasMore,
        isLoading: false,
        error: null,
      );
      _hasSyncedFoldersOnce = true;
      _hasLoadedInboxMessages = true;
      await _saveInboxCache(config.email, page.messages, folders: folders);
    } catch (e) {
      debugPrint('[MailNotifier] 初始化失敗: $e');
      state = state.copyWith(
        isLoading: false,
        error: _friendlyError(e),
      );
    }
  }

  /// 重新整理目前資料夾
  Future<void> refresh() async {
    if (state.isDemoMode) {
      _applyDemoFolder(state.currentFolder);
      return;
    }

    final config = state.config ?? await _loadAccountConfig();
    if (!config.isValid) {
      await initialize(forceReload: true);
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      selectedUids: const <int>{},
    );

    try {
      final folders = await _service.listFolders(config);
      final active = folders.firstWhere(
        (f) => f.path == state.currentFolder.path,
        orElse: () => folders.first,
      );
      final page = await _service.fetchMessages(
        config: config,
        folder: active,
      );
      state = state.copyWith(
        folders: folders,
        currentFolder: active,
        messages: page.messages,
        totalCount: page.totalCount,
        hasMore: page.hasMore,
        isLoading: false,
        error: null,
      );
      _hasSyncedFoldersOnce = true;
      _hasLoadedInboxMessages = true;
      if (active.type == MailFolderType.inbox) {
        await _saveInboxCache(config.email, page.messages, folders: folders);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _friendlyError(e),
      );
    }
  }

  /// 切換資料夾
  Future<void> selectFolder(MailFolder folder) async {
    if (state.isDemoMode) {
      _applyDemoFolder(folder);
      return;
    }

    final config = state.config;
    if (config == null || !config.isValid) return;

    state = state.copyWith(
      currentFolder: folder,
      messages: const <MailMessage>[],
      isLoading: true,
      error: null,
      selectedUids: const <int>{},
      filter: MailFilter.all,
    );

    try {
      final page = await _service.fetchMessages(
        config: config,
        folder: folder,
      );
      state = state.copyWith(
        messages: page.messages,
        totalCount: page.totalCount,
        hasMore: page.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _friendlyError(e),
      );
    }
  }

  /// 分頁載入更多舊信
  Future<void> loadMore() async {
    if (state.isDemoMode || state.isLoadingMore || !state.hasMore) return;
    final config = state.config;
    if (config == null || !config.isValid) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await _service.fetchMessages(
        config: config,
        folder: state.currentFolder,
        offset: state.messages.length,
      );
      final existingUids = state.messages.map((m) => m.uid).toSet();
      final merged = <MailMessage>[
        ...state.messages,
        ...page.messages.where((m) => !existingUids.contains(m.uid)),
      ];
      state = state.copyWith(
        messages: merged,
        totalCount: page.totalCount,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 載入更多失敗: $e');
      state = state.copyWith(isLoadingMore: false);
    }
  }

  /// 開啟郵件詳情（自動下載完整內文與附件，並標記為已讀）
  Future<MailMessage> loadMessageDetail(MailMessage summary) async {
    if (!summary.isRead) {
      await setReadStatus(<int>[summary.uid], isRead: true);
    }

    if (state.isDemoMode || summary.isBodyLoaded) {
      return summary.copyWith(isRead: true);
    }

    final config = state.config;
    if (config == null || !config.isValid) {
      return summary;
    }

    final detailed = await _service.fetchMessageDetail(
      config: config,
      summary: summary.copyWith(isRead: true),
    );
    _replaceMessage(detailed);
    return detailed;
  }

  /// 標記已讀／未讀
  Future<void> setReadStatus(List<int> uids, {required bool isRead}) async {
    if (uids.isEmpty) return;
    final uidSet = uids.toSet();

    // 樂觀更新 UI
    final previous = state.messages;
    final updated = previous
        .map((m) => uidSet.contains(m.uid) ? m.copyWith(isRead: isRead) : m)
        .toList();
    state = state.copyWith(messages: updated);
    _recomputeInboxUnread(previous, updated);

    if (state.isDemoMode) {
      _demoStore = _demoStore
          .map((m) => uidSet.contains(m.uid) ? m.copyWith(isRead: isRead) : m)
          .toList();
      return;
    }

    final config = state.config;
    if (config == null) return;
    final mailboxPath = _mailboxPathForUids(uids);
    try {
      await _service.setReadStatus(
        config: config,
        mailboxPath: mailboxPath,
        uids: uids,
        isRead: isRead,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 更新已讀狀態失敗: $e');
    }
  }

  /// 切換星號
  Future<void> setStarredStatus(
    List<int> uids, {
    required bool isStarred,
  }) async {
    if (uids.isEmpty) return;
    final uidSet = uids.toSet();

    var updated = state.messages
        .map((m) => uidSet.contains(m.uid) ? m.copyWith(isStarred: isStarred) : m)
        .toList();
    if (state.currentFolder.type == MailFolderType.starred && !isStarred) {
      updated = updated.where((m) => !uidSet.contains(m.uid)).toList();
    }
    state = state.copyWith(messages: updated);

    if (state.isDemoMode) {
      _demoStore = _demoStore
          .map(
            (m) => uidSet.contains(m.uid) ? m.copyWith(isStarred: isStarred) : m,
          )
          .toList();
      return;
    }

    final config = state.config;
    if (config == null) return;
    final mailboxPath = _mailboxPathForUids(uids);
    try {
      await _service.setStarredStatus(
        config: config,
        mailboxPath: mailboxPath,
        uids: uids,
        isStarred: isStarred,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 更新星號失敗: $e');
    }
  }

  /// 刪除郵件
  Future<void> deleteMessages(List<int> uids) async {
    if (uids.isEmpty) return;
    final uidSet = uids.toSet();

    final previous = state.messages;
    final remaining =
        previous.where((m) => !uidSet.contains(m.uid)).toList();
    state = state.copyWith(
      messages: remaining,
      selectedUids: const <int>{},
    );
    _recomputeInboxUnread(previous, remaining);

    if (state.isDemoMode) {
      _demoStore = _demoStore.map((m) {
        if (!uidSet.contains(m.uid)) return m;
        if (m.mailboxPath == 'Trash') return null;
        return m.copyWith(mailboxPath: 'Trash');
      }).whereType<MailMessage>().toList();
      return;
    }

    final config = state.config;
    if (config == null) return;
    final mailboxPath = _mailboxPathForUids(uids);
    try {
      await _service.deleteMessages(
        config: config,
        mailboxPath: mailboxPath,
        uids: uids,
        trashMailboxPath: state.trashMailboxPath,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 刪除郵件失敗: $e');
      await refresh();
    }
  }

  /// 將郵件移動至指定資料夾（例如從垃圾桶還原回 INBOX）
  Future<void> moveMessages(List<int> uids, String targetMailboxPath) async {
    if (uids.isEmpty || targetMailboxPath.isEmpty) return;
    final uidSet = uids.toSet();
    final sourcePath = _mailboxPathForUids(uids);
    if (sourcePath == targetMailboxPath) {
      state = state.copyWith(selectedUids: const <int>{});
      return;
    }

    final previous = state.messages;
    final remaining =
        previous.where((m) => !uidSet.contains(m.uid)).toList();
    state = state.copyWith(
      messages: remaining,
      selectedUids: const <int>{},
    );
    _recomputeInboxUnread(previous, remaining);

    if (state.isDemoMode) {
      _demoStore = _demoStore.map((m) {
        if (!uidSet.contains(m.uid)) return m;
        return m.copyWith(mailboxPath: targetMailboxPath);
      }).toList();
      return;
    }

    final config = state.config;
    if (config == null) return;
    try {
      await _service.moveMessages(
        config: config,
        sourceMailboxPath: sourcePath,
        uids: uids,
        targetMailboxPath: targetMailboxPath,
      );
    } catch (e) {
      debugPrint('[MailNotifier] 移動郵件失敗: $e');
      await refresh();
    }
  }

  /// 從垃圾桶還原信件至收件匣
  Future<void> restoreFromTrash(List<int> uids) =>
      moveMessages(uids, state.inboxMailboxPath);

  /// 立即清空目前垃圾桶內所有顯示中的信件
  Future<void> emptyTrash() async {
    if (!state.isInTrash || state.messages.isEmpty) return;
    final allUids = state.messages.map((m) => m.uid).toList();
    await deleteMessages(allUids);
  }

  /// 寄出郵件
  Future<void> sendEmail({
    required List<String> to,
    List<String> cc = const <String>[],
    List<String> bcc = const <String>[],
    required String subject,
    required String body,
    List<OutgoingAttachment> attachments = const <OutgoingAttachment>[],
    String? inReplyToMessageId,
  }) async {
    if (state.isDemoMode) {
      final newUid = (_demoStore.isEmpty ? 100 : _demoStore.first.uid) + 1;
      _demoStore.insert(
        0,
        MailMessage(
          uid: newUid,
          sequenceId: newUid,
          mailboxPath: 'Sent',
          subject: subject,
          fromName: state.config?.displayName ?? 'Demo Student',
          fromAddress: state.config?.email ?? 'u112000000@kmu.edu.tw',
          toAddresses: to,
          ccAddresses: cc,
          date: DateTime.now(),
          snippet: body.replaceAll('\n', ' '),
          textBody: body,
          isRead: true,
          hasAttachments: attachments.isNotEmpty,
          attachments: attachments
              .map(
                (a) => MailAttachment(
                  fileName: a.fileName,
                  mimeType: a.mimeType,
                  sizeBytes: a.bytes.length,
                  bytes: a.bytes,
                ),
              )
              .toList(),
          isBodyLoaded: true,
        ),
      );
      if (state.currentFolder.type == MailFolderType.sent) {
        _applyDemoFolder(state.currentFolder);
      }
      return;
    }

    final config = state.config ?? await _loadAccountConfig();
    if (!config.isValid) {
      throw Exception('尚未設定信箱帳號或密碼');
    }

    await _service.sendEmail(
      config: config,
      to: to,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      attachments: attachments,
      inReplyToMessageId: inReplyToMessageId,
      sentMailboxPath: state.sentMailboxPath,
    );
  }

  /// 儲存草稿
  Future<void> saveDraft({
    required List<String> to,
    List<String> cc = const <String>[],
    required String subject,
    required String body,
  }) async {
    if (state.isDemoMode) {
      final newUid = (_demoStore.isEmpty ? 200 : _demoStore.first.uid) + 1;
      _demoStore.insert(
        0,
        MailMessage(
          uid: newUid,
          sequenceId: newUid,
          mailboxPath: 'Drafts',
          subject: subject.isEmpty ? '(無主旨)' : subject,
          fromName: state.config?.displayName ?? 'Demo Student',
          fromAddress: state.config?.email ?? 'u112000000@kmu.edu.tw',
          toAddresses: to,
          ccAddresses: cc,
          date: DateTime.now(),
          snippet: body.replaceAll('\n', ' '),
          textBody: body,
          isRead: true,
          isBodyLoaded: true,
        ),
      );
      return;
    }

    final config = state.config;
    final draftsPath = state.draftsMailboxPath;
    if (config == null || !config.isValid || draftsPath == null) return;

    await _service.saveDraft(
      config: config,
      to: to,
      cc: cc,
      subject: subject,
      body: body,
      draftsMailboxPath: draftsPath,
    );
  }

  /// 儲存自訂信箱設定並重新連線
  Future<void> saveCustomConfig(MailAccountConfig config) async {
    try {
      await _storage.write(key: _keyEmail, value: config.email.trim());
      await _storage.write(key: _keyPassword, value: config.password);
      await _storage.write(key: _keyImapHost, value: config.imapHost.trim());
      await _storage.write(
        key: _keyImapPort,
        value: config.imapPort.toString(),
      );
      await _storage.write(key: _keySmtpHost, value: config.smtpHost.trim());
      await _storage.write(
        key: _keySmtpPort,
        value: config.smtpPort.toString(),
      );
    } catch (e) {
      debugPrint('[MailNotifier] 儲存信箱設定失敗: $e');
    }
    await _service.disconnect();
    state = state.copyWith(config: config.copyWith(isCustom: true));
    await initialize(forceReload: true);
  }

  /// 還原為預設高醫登入帳密
  Future<void> resetConfigToDefault() async {
    await clearSavedConfig();
    await _service.disconnect();
    await initialize(forceReload: true);
  }

  /// 清除已儲存的信箱設定（供登出與重設 App 使用）
  Future<void> clearSavedConfig() async {
    for (final k in const <String>[
      _keyEmail,
      _keyPassword,
      _keyImapHost,
      _keyImapPort,
      _keySmtpHost,
      _keySmtpPort,
    ]) {
      try {
        await _storage.delete(key: k);
      } catch (_) {}
    }
    try {
      await _ref
          .read(cacheServiceProvider)
          .delete(CacheBoxes.generic, _inboxCacheKey);
    } catch (_) {}
    await _service.disconnect();
    state = const MailState();
  }

  Future<void> _hydrateInboxCache(String email) async {
    try {
      final cached = await _ref
          .read(cacheServiceProvider)
          .getAsync<Map<String, dynamic>>(
            CacheBoxes.generic,
            _inboxCacheKey,
            fromJson: (v) => v is Map
                ? Map<String, dynamic>.from(v)
                : <String, dynamic>{},
          );
      if (cached == null || cached['email'] != email) return;
      final rawFolders = cached['folders'];
      if (state.folders.isEmpty && rawFolders is List && rawFolders.isNotEmpty) {
        final restoredFolders = rawFolders.whereType<Map>().map((f) {
          final typeName = f['type']?.toString() ?? 'custom';
          final type = MailFolderType.values.firstWhere(
            (e) => e.name == typeName,
            orElse: () => MailFolderType.custom,
          );
          return MailFolder(
            path: f['path']?.toString() ?? '',
            name: f['name']?.toString() ?? '',
            type: type,
            unreadCount: (f['unreadCount'] as num?)?.toInt() ?? 0,
            totalCount: (f['totalCount'] as num?)?.toInt() ?? 0,
          );
        }).where((f) => f.path.isNotEmpty).toList();
        if (restoredFolders.isNotEmpty) {
          state = state.copyWith(folders: restoredFolders);
        }
      }
      final rawList = cached['messages'];
      if (rawList is! List || rawList.isEmpty) return;
      final list = rawList.whereType<Map>().map((m) {
        return MailMessage(
          uid: (m['uid'] as num?)?.toInt() ?? 0,
          sequenceId: (m['sequenceId'] as num?)?.toInt() ?? 0,
          mailboxPath: m['mailboxPath']?.toString() ?? 'INBOX',
          subject: m['subject']?.toString() ?? '',
          fromName: m['fromName']?.toString() ?? '',
          fromAddress: m['fromAddress']?.toString() ?? '',
          toAddresses: (m['toAddresses'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const <String>[],
          date: DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now(),
          snippet: m['snippet']?.toString() ?? '',
          isRead: m['isRead'] == true,
          isStarred: m['isStarred'] == true,
          hasAttachments: m['hasAttachments'] == true,
        );
      }).toList();
      if (state.messages.isEmpty && list.isNotEmpty) {
        state = state.copyWith(messages: list, totalCount: list.length);
      }
    } catch (_) {}
  }

  Future<void> _saveInboxCache(
    String email,
    List<MailMessage> messages, {
    List<MailFolder>? folders,
  }) async {
    try {
      final slice = messages.take(30).map((m) {
        return <String, dynamic>{
          'uid': m.uid,
          'sequenceId': m.sequenceId,
          'mailboxPath': m.mailboxPath,
          'subject': m.subject,
          'fromName': m.fromName,
          'fromAddress': m.fromAddress,
          'toAddresses': m.toAddresses,
          'date': m.date.toIso8601String(),
          'snippet': m.snippet,
          'isRead': m.isRead,
          'isStarred': m.isStarred,
          'hasAttachments': m.hasAttachments,
        };
      }).toList();
      final folderList = (folders ?? state.folders).map((f) {
        return <String, dynamic>{
          'path': f.path,
          'name': f.name,
          'type': f.type.name,
          'unreadCount': f.unreadCount,
          'totalCount': f.totalCount,
        };
      }).toList();
      await _ref.read(cacheServiceProvider).set<Map<String, dynamic>>(
            CacheBoxes.generic,
            _inboxCacheKey,
            <String, dynamic>{
              'email': email,
              'messages': slice,
              'folders': folderList,
            },
            fromJson: (v) => v is Map
                ? Map<String, dynamic>.from(v)
                : <String, dynamic>{},
            ttl: CacheTTL.generic,
          );
    } catch (_) {}
  }

  // ── 搜尋、篩選、多選 ──────────────────────────────────────────

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(MailFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void toggleSelection(int uid) {
    final next = Set<int>.from(state.selectedUids);
    if (next.contains(uid)) {
      next.remove(uid);
    } else {
      next.add(uid);
    }
    state = state.copyWith(selectedUids: next);
  }

  void clearSelection() {
    if (state.selectedUids.isEmpty) return;
    state = state.copyWith(selectedUids: const <int>{});
  }

  // ── 私有輔助方法 ────────────────────────────────────────────

  Future<MailAccountConfig> _loadAccountConfig() async {
    final auth = _ref.read(authControllerProvider);
    final defaultEmail = MailAccountConfig.deriveKmuEmail(auth.userId ?? '');
    final defaultPassword = auth.password ?? '';
    final displayName = auth.userProfile?.userName ?? '';

    try {
      final customEmail = await _storage.read(key: _keyEmail);
      final customPassword = await _storage.read(key: _keyPassword);
      final customImapHost = await _storage.read(key: _keyImapHost);
      final customImapPort = int.tryParse(
        await _storage.read(key: _keyImapPort) ?? '',
      );
      final customSmtpHost = await _storage.read(key: _keySmtpHost);
      final customSmtpPort = int.tryParse(
        await _storage.read(key: _keySmtpPort) ?? '',
      );

      final hasCustom = customEmail != null && customEmail.isNotEmpty;
      return MailAccountConfig(
        email: hasCustom ? customEmail : defaultEmail,
        password: (customPassword != null && customPassword.isNotEmpty)
            ? customPassword
            : defaultPassword,
        displayName: displayName,
        imapHost: (customImapHost != null && customImapHost.isNotEmpty)
            ? customImapHost
            : MailAccountConfig.defaultImapHost,
        imapPort: customImapPort ?? MailAccountConfig.defaultImapPort,
        smtpHost: (customSmtpHost != null && customSmtpHost.isNotEmpty)
            ? customSmtpHost
            : MailAccountConfig.defaultSmtpHost,
        smtpPort: customSmtpPort ?? MailAccountConfig.defaultSmtpPort,
        isCustom: hasCustom,
      );
    } catch (_) {
      return MailAccountConfig(
        email: defaultEmail,
        password: defaultPassword,
        displayName: displayName,
      );
    }
  }

  String _mailboxPathForUids(List<int> uids) {
    if (state.currentFolder.type != MailFolderType.starred) {
      return state.currentFolder.path;
    }
    final first = state.messages.where((m) => uids.contains(m.uid));
    return first.isNotEmpty ? first.first.mailboxPath : 'INBOX';
  }

  void _replaceMessage(MailMessage msg) {
    final next = state.messages
        .map((m) => m.uid == msg.uid ? msg : m)
        .toList();
    state = state.copyWith(messages: next);
  }

  void _recomputeInboxUnread(
    List<MailMessage> previousMessages,
    List<MailMessage> currentMessages,
  ) {
    if (state.currentFolder.type != MailFolderType.inbox) return;
    final oldUnread = previousMessages.where((m) => !m.isRead).length;
    final newUnread = currentMessages.where((m) => !m.isRead).length;
    final delta = newUnread - oldUnread;
    if (delta == 0) return;

    final updatedFolders = state.folders.map((f) {
      if (f.type == MailFolderType.inbox) {
        return f.copyWith(
          unreadCount: (f.unreadCount + delta).clamp(0, 999999),
        );
      }
      return f;
    }).toList();
    state = state.copyWith(folders: updatedFolders);

    final email = state.config?.email;
    if (!state.isDemoMode && email != null && email.isNotEmpty) {
      _saveInboxCache(email, currentMessages, folders: updatedFolders);
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('AUTHENTICATIONFAILED') ||
        msg.toLowerCase().contains('login failed') ||
        msg.toLowerCase().contains('invalid credentials')) {
      return '信箱帳號或密碼驗證失敗，請確認信箱位址（例如 u學號@kmu.edu.tw）與密碼是否正確。';
    }
    if (msg.contains('SocketException') || msg.contains('TimeoutException')) {
      return '無法連線至高醫郵件伺服器（imap.kmu.edu.tw），請檢查網路連線後重試。';
    }
    return msg.replaceFirst('Exception: ', '');
  }

  // ── 商店審查示範資料 ──────────────────────────────────────────

  void _initDemoData() {
    final now = DateTime.now();
    if (_demoStore.isEmpty) {
      _demoStore = <MailMessage>[
        MailMessage(
          uid: 1005,
          sequenceId: 5,
          mailboxPath: 'INBOX',
          subject: '【教務處通知】114 學年度第二學期期中考週時程公告',
          fromName: '高雄醫學大學教務處',
          fromAddress: 'academic@kmu.edu.tw',
          toAddresses: const <String>['u112000000@kmu.edu.tw'],
          date: now.subtract(const Duration(minutes: 28)),
          snippet: '各位同學好：本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表...',
          textBody:
              '各位同學好：\n\n本學期期中考試訂於第 9 週舉行，請同學提前確認各科考場與座位表，並攜帶學生證應試。\n\n祝 學業順利\n高雄醫學大學教務處',
          htmlBody: '''
<p>各位同學好：</p>
<p>本學期期中考試訂於 <b>第 9 週</b> 舉行，請同學提前確認各科考場與座位表，並攜帶學生證應試。</p>
<ul>
  <li>考試期間請遵守考場規則並關閉行動裝置電源。</li>
  <li>若因公假或病假無法應試，請於考前至教務系統申請補考。</li>
</ul>
<p>祝 學業順利<br/><b>高雄醫學大學教務處</b></p>
''',
          isRead: false,
          isStarred: true,
          hasAttachments: true,
          attachments: <MailAttachment>[
            MailAttachment(
              fileName: '114-2_Midterm_Schedule.txt',
              mimeType: 'text/plain',
              sizeBytes: 186,
              bytes: Uint8List.fromList(
                utf8.encode(
                  'KMU 114-2 Midterm Exam Schedule\nWeek 9 (Mon - Fri)\nPlease bring your student ID card.',
                ),
              ),
            ),
          ],
          isBodyLoaded: true,
        ),
        MailMessage(
          uid: 1004,
          sequenceId: 4,
          mailboxPath: 'INBOX',
          subject: 'Python 程式設計(II) 本週實作作業提醒',
          fromName: '授課教師',
          fromAddress: 'instructor@kmu.edu.tw',
          toAddresses: const <String>['u112000000@kmu.edu.tw'],
          date: now.subtract(const Duration(hours: 4)),
          snippet: '提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告...',
          textBody:
              '各位同學：\n\n提醒大家本週五晚上 23:59 前需繳交 Lab 06 程式碼與實驗報告，有任何問題歡迎回信或於課堂上提出。',
          isRead: false,
          isStarred: false,
          isBodyLoaded: true,
        ),
        MailMessage(
          uid: 1003,
          sequenceId: 3,
          mailboxPath: 'INBOX',
          subject: '圖書資訊處：校內電子資源與圖書館延長開館通知',
          fromName: 'KMU Library',
          fromAddress: 'library@kmu.edu.tw',
          toAddresses: const <String>['u112000000@kmu.edu.tw'],
          date: now.subtract(const Duration(days: 1, hours: 2)),
          snippet: '因應期中考週，本館自習區將於下週起延長開放至晚間 23:00...',
          textBody:
              '親愛的讀者您好：\n\n因應期中考週，本館自習區將於下週起延長開放至晚間 23:00，歡迎多加利用。',
          isRead: true,
          isStarred: false,
          isBodyLoaded: true,
        ),
        MailMessage(
          uid: 1002,
          sequenceId: 2,
          mailboxPath: 'Sent',
          subject: 'Re: 分組專題討論時間確認',
          fromName: 'Demo Student',
          fromAddress: 'u112000000@kmu.edu.tw',
          toAddresses: const <String>['teammate@kmu.edu.tw'],
          date: now.subtract(const Duration(days: 2)),
          snippet: '週三下午第三節下課後在圖書館討論室見！',
          textBody: '沒問題，週三下午第三節下課後在圖書館討論室見！',
          isRead: true,
          isStarred: false,
          isBodyLoaded: true,
        ),
      ];
    }

    const demoFolders = <MailFolder>[
      MailFolder(
        path: 'INBOX',
        name: 'INBOX',
        type: MailFolderType.inbox,
        unreadCount: 2,
        totalCount: 3,
      ),
      MailFolder(
        path: '__STARRED__',
        name: 'Starred',
        type: MailFolderType.starred,
      ),
      MailFolder(
        path: 'Sent',
        name: 'Sent',
        type: MailFolderType.sent,
      ),
      MailFolder(
        path: 'Drafts',
        name: 'Drafts',
        type: MailFolderType.drafts,
        totalCount: 1,
      ),
      MailFolder(
        path: 'Trash',
        name: 'Trash',
        type: MailFolderType.trash,
      ),
    ];

    state = MailState(
      config: const MailAccountConfig(
        email: 'u112000000@kmu.edu.tw',
        password: 'demo',
        displayName: 'Demo Student',
      ),
      folders: demoFolders,
      currentFolder: demoFolders.first,
      messages: _demoStore.where((m) => m.mailboxPath == 'INBOX').toList(),
      totalCount: 3,
      hasMore: false,
      isLoading: false,
      isDemoMode: true,
    );
  }

  void _applyDemoFolder(MailFolder folder) {
    final filtered = folder.type == MailFolderType.starred
        ? _demoStore.where((m) => m.isStarred).toList()
        : _demoStore.where((m) => m.mailboxPath == folder.path).toList();
    state = state.copyWith(
      currentFolder: folder,
      messages: filtered,
      totalCount: filtered.length,
      hasMore: false,
      isLoading: false,
      selectedUids: const <int>{},
    );
  }
}
