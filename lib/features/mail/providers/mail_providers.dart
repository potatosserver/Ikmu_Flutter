// 高醫校內信箱 Riverpod 狀態管理
// 依職責拆分：
// - mail_state.dart：狀態模型、滑動動作列舉與訊息篩選
// - mail_cache_store.dart：本機收件匣快取、自訂帳號憑證與滑動偏好存取
// - mail_notifier_ops_part.dart：已讀、星號、刪除、移動、寄信、草稿與多選操作

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/auth/review_demo_account.dart';
import '../../../core/providers.dart';
import '../../../core/utils/logger.dart';
import '../models/mail_models.dart';
import '../services/kmu_mail_service.dart';
import 'mail_cache_store.dart';
import 'mail_demo_data.dart';
import 'mail_state.dart';

export 'mail_state.dart';

part 'mail_notifier_ops_part.dart';

final kmuMailServiceProvider = Provider<KmuMailService>((ref) {
  final service = KmuMailService();
  ref.onDispose(() {
    service.disconnect();
  });
  return service;
});

final mailProvider = StateNotifierProvider<MailNotifier, MailState>((ref) {
  return MailNotifier(
    ref,
    cacheStore: MailCacheStore(storage: ref.read(secureStorageProvider)),
  );
});

class MailNotifier extends StateNotifier<MailState> {
  MailNotifier(
    this._ref, {
    MailCacheStore cacheStore = const MailCacheStore(),
  })  : _cacheStore = cacheStore,
        super(const MailState()) {
    Future.microtask(prefetchUnreadCount);
    _ref.listen(authControllerProvider, (prev, next) {
      final prevId = prev?.userId ?? '';
      final nextId = next.userId ?? '';
      if (prev?.isLoggedIn == true && !next.isLoggedIn && nextId.isEmpty) {
        _hasSyncedFoldersOnce = false;
        _hasLoadedInboxMessages = false;
        _demoStore = <MailMessage>[];
        state = const MailState();
        return;
      }
      if (nextId.isNotEmpty && nextId != prevId) {
        _hasSyncedFoldersOnce = false;
        _hasLoadedInboxMessages = false;
        Future.microtask(() => prefetchUnreadCount(force: true));
      }
    });
  }

  final Ref _ref;
  final MailCacheStore _cacheStore;
  bool _isPrefetching = false;
  bool _hasSyncedFoldersOnce = false;
  bool _hasLoadedInboxMessages = false;

  // 示範帳號用的本機信件庫
  List<MailMessage> _demoStore = <MailMessage>[];

  KmuMailService get _service => _ref.read(kmuMailServiceProvider);

  Future<void> _loadSwipePreferences() async {
    final prefs = await _cacheStore.loadSwipePreferences();
    if (prefs == null) return;
    state = state.copyWith(
      swipeRightAction: prefs.right,
      swipeLeftAction: prefs.left,
    );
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
    await _cacheStore.saveSwipePreferences(right: nextRight, left: nextLeft);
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
      logger.w('[MailNotifier] 背景預載未讀數失敗', error: e);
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
      logger.w('[MailNotifier] 初始化失敗', error: e);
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
      logger.w('[MailNotifier] 載入更多失敗', error: e);
      state = state.copyWith(isLoadingMore: false);
    }
  }

  /// 儲存自訂信箱設定並重新連線
  Future<void> saveCustomConfig(MailAccountConfig config) async {
    if (state.isDemoMode ||
        ReviewDemoAccount.isDemoUser(_ref.read(authControllerProvider).userId)) {
      state = state.copyWith(config: config.copyWith(isCustom: true));
      return;
    }
    await _cacheStore.saveCustomConfig(config);
    await _service.disconnect();
    state = state.copyWith(config: config.copyWith(isCustom: true));
    await initialize(forceReload: true);
  }

  /// 還原為預設高醫登入帳密
  Future<void> resetConfigToDefault() async {
    if (state.isDemoMode ||
        ReviewDemoAccount.isDemoUser(_ref.read(authControllerProvider).userId)) {
      _initDemoData();
      return;
    }
    await clearSavedConfig();
    await _service.disconnect();
    await initialize(forceReload: true);
  }

  /// 清除已儲存的信箱設定（供登出與重設 App 使用）
  Future<void> clearSavedConfig() async {
    await _cacheStore.clearAll(_ref.read(cacheServiceProvider));
    await _service.disconnect();
    state = const MailState();
  }

  // ── 快取與帳號輔助 ────────────────────────────────────────────

  Future<void> _hydrateInboxCache(String email) async {
    final snapshot = await _cacheStore.loadInboxCache(
      _ref.read(cacheServiceProvider),
      email,
    );
    if (snapshot == null) return;
    if (state.folders.isEmpty && snapshot.folders.isNotEmpty) {
      state = state.copyWith(folders: snapshot.folders);
    }
    if (state.messages.isEmpty && snapshot.messages.isNotEmpty) {
      state = state.copyWith(
        messages: snapshot.messages,
        totalCount: snapshot.messages.length,
      );
    }
  }

  Future<void> _saveInboxCache(
    String email,
    List<MailMessage> messages, {
    List<MailFolder>? folders,
  }) {
    return _cacheStore.saveInboxCache(
      _ref.read(cacheServiceProvider),
      email: email,
      messages: messages,
      folders: folders ?? state.folders,
    );
  }

  Future<MailAccountConfig> _loadAccountConfig() {
    final auth = _ref.read(authControllerProvider);
    return _cacheStore.loadAccountConfig(
      userId: auth.userId ?? '',
      password: auth.password ?? '',
      displayName: auth.userProfile?.userName ?? '',
    );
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

  void _adjustFolderCounts({
    required String sourcePath,
    String? targetPath,
    required int count,
    required int unreadCount,
    required List<MailMessage> currentMessages,
  }) {
    if (count == 0 && unreadCount == 0) return;

    final updatedFolders = state.folders.map((f) {
      if (f.path == sourcePath) {
        return f.copyWith(
          totalCount: (f.totalCount - count).clamp(0, 999999),
          unreadCount: (f.unreadCount - unreadCount).clamp(0, 999999),
        );
      }
      if (targetPath != null &&
          targetPath != sourcePath &&
          f.path == targetPath) {
        return f.copyWith(
          totalCount: f.totalCount + count,
          unreadCount: f.unreadCount + unreadCount,
        );
      }
      return f;
    }).toList();

    final updatedCurrent = updatedFolders.firstWhere(
      (f) => f.path == state.currentFolder.path,
      orElse: () => state.currentFolder,
    );

    state = state.copyWith(
      folders: updatedFolders,
      currentFolder: updatedCurrent,
    );

    final email = state.config?.email;
    if (!state.isDemoMode && email != null && email.isNotEmpty) {
      if (state.currentFolder.type == MailFolderType.inbox) {
        unawaited(_saveInboxCache(email, currentMessages, folders: updatedFolders));
      } else {
        unawaited(
          _cacheStore.updateCachedFolders(
            _ref.read(cacheServiceProvider),
            email: email,
            folders: updatedFolders,
          ),
        );
      }
    }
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
    if (_demoStore.isEmpty) {
      _demoStore = MailDemoData.initialMessages(DateTime.now());
    }
    final folders = MailDemoData.buildFoldersFromMessages(_demoStore);
    final currentPath = state.isDemoMode ? state.currentFolder.path : 'INBOX';
    final activeFolder = folders.firstWhere(
      (f) => f.path == currentPath,
      orElse: () => folders.first,
    );
    final visible = activeFolder.type == MailFolderType.starred
        ? _demoStore.where((m) => m.isStarred).toList()
        : _demoStore.where((m) => m.mailboxPath == activeFolder.path).toList();
    _hasSyncedFoldersOnce = true;
    _hasLoadedInboxMessages = true;
    state = state.copyWith(
      config: MailAccountConfig(
        email: MailDemoData.demoEmail,
        password: 'demo',
        displayName: MailDemoData.demoDisplayName,
      ),
      folders: folders,
      currentFolder: activeFolder,
      messages: visible,
      totalCount: visible.length,
      hasMore: false,
      isLoading: false,
      error: null,
      isDemoMode: true,
    );
  }

  void _syncDemoFolders() {
    if (!state.isDemoMode) return;
    final folders = MailDemoData.buildFoldersFromMessages(_demoStore);
    final activeFolder = folders.firstWhere(
      (f) => f.path == state.currentFolder.path,
      orElse: () => folders.first,
    );
    state = state.copyWith(
      folders: folders,
      currentFolder: activeFolder,
    );
  }

  void _applyDemoFolder(MailFolder folder) {
    final folders = MailDemoData.buildFoldersFromMessages(_demoStore);
    final activeFolder = folders.firstWhere(
      (f) => f.path == folder.path,
      orElse: () => folder,
    );
    final filtered = activeFolder.type == MailFolderType.starred
        ? _demoStore.where((m) => m.isStarred).toList()
        : _demoStore.where((m) => m.mailboxPath == activeFolder.path).toList();
    state = state.copyWith(
      folders: folders,
      currentFolder: activeFolder,
      messages: filtered,
      totalCount: filtered.length,
      hasMore: false,
      isLoading: false,
      selectedUids: const <int>{},
    );
  }
}
