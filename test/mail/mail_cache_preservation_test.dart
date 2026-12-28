import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core.dart';
import 'package:ikmu_flutter/features/mail/models/mail_models.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_cache_store.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_providers.dart';
import 'package:ikmu_flutter/features/mail/services/kmu_mail_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class _InMemoryCacheService implements CacheService {
  final Map<String, Map<String, Object?>> _boxes =
      <String, Map<String, Object?>>{};

  @override
  Database get db => throw UnimplementedError();

  @override
  SharedPreferences get prefs => throw UnimplementedError();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> set<T>(
    CacheBoxes box,
    String key,
    T data, {
    required T Function(Object?) fromJson,
    CacheTTL ttl = CacheTTL.generic,
  }) async {
    _boxes.putIfAbsent(box.name, () => <String, Object?>{})[key] = data;
  }

  @override
  Future<T?> getAsync<T>(
    CacheBoxes box,
    String key, {
    required T Function(Object?) fromJson,
  }) async {
    final raw = _boxes[box.name]?[key];
    if (raw == null) return null;
    return fromJson(raw);
  }

  @override
  Future<void> setSimple<T>(
    CacheBoxes box,
    String key,
    T data, {
    CacheTTL ttl = CacheTTL.generic,
  }) async {
    _boxes.putIfAbsent(box.name, () => <String, Object?>{})[key] = data;
  }

  @override
  Future<T?> getSimple<T>(CacheBoxes box, String key) async {
    return _boxes[box.name]?[key] as T?;
  }

  @override
  Future<void> delete(CacheBoxes box, String key) async {
    _boxes[box.name]?.remove(key);
  }

  @override
  Future<void> clear(CacheBoxes box) async {
    _boxes.remove(box.name);
  }

  @override
  Future<List<String>> keys(CacheBoxes box) async =>
      _boxes[box.name]?.keys.toList() ?? const <String>[];

  @override
  Future<bool> hasValid(CacheBoxes box, String key) async =>
      _boxes[box.name]?.containsKey(key) ?? false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InMemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> data = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    data.remove(key);
  }
}

class _FakeMailService extends KmuMailService {
  _FakeMailService({
    required this.folders,
    required this.byPath,
  });

  final List<MailFolder> folders;
  final Map<String, List<MailMessage>> byPath;

  @override
  Future<List<MailFolder>> listFolders(MailAccountConfig config) async =>
      folders;

  @override
  Future<MailFetchPageResult> fetchMessages({
    required MailAccountConfig config,
    required MailFolder folder,
    int offset = 0,
    int pageSize = 25,
  }) async {
    final list = byPath[folder.path] ?? const <MailMessage>[];
    return MailFetchPageResult(
      messages: list,
      totalCount: list.length,
      hasMore: false,
    );
  }

  @override
  Future<void> deleteMessages({
    required MailAccountConfig config,
    required String mailboxPath,
    required List<int> uids,
    String? trashMailboxPath,
  }) async {}

  @override
  Future<void> moveMessages({
    required MailAccountConfig config,
    required String sourceMailboxPath,
    required List<int> uids,
    required String targetMailboxPath,
  }) async {}

  @override
  Future<void> disconnect() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('#6 非 INBOX 資料夾刪信或移信不得將收件匣快取覆寫成空陣列', () async {
    final cache = _InMemoryCacheService();
    final storage = _InMemorySecureStorage();

    const inboxFolder = MailFolder(
      path: 'INBOX',
      name: '收件匣',
      type: MailFolderType.inbox,
      unreadCount: 1,
      totalCount: 2,
    );
    const trashFolder = MailFolder(
      path: 'Trash',
      name: '垃圾桶',
      type: MailFolderType.trash,
      unreadCount: 0,
      totalCount: 1,
    );

    final inboxMessages = <MailMessage>[
      MailMessage(
        uid: 101,
        sequenceId: 1,
        mailboxPath: 'INBOX',
        subject: '重要收件匣通知',
        fromName: '教務處',
        fromAddress: 'aa@kmu.edu.tw',
        date: DateTime(2026, 12, 28, 9, 0),
        snippet: '請準時繳交選課單',
        isRead: false,
      ),
      MailMessage(
        uid: 102,
        sequenceId: 2,
        mailboxPath: 'INBOX',
        subject: '已讀通知',
        fromName: '圖書館',
        fromAddress: 'lib@kmu.edu.tw',
        date: DateTime(2026, 12, 27, 15, 0),
        snippet: '借書到期提醒',
        isRead: true,
      ),
    ];
    final trashMessages = <MailMessage>[
      MailMessage(
        uid: 201,
        sequenceId: 1,
        mailboxPath: 'Trash',
        subject: '垃圾桶內的舊信',
        fromName: '系統通知',
        fromAddress: 'noreply@kmu.edu.tw',
        date: DateTime(2026, 12, 20, 12, 0),
        snippet: '過期公告',
        isRead: true,
      ),
    ];

    final fakeMailService = _FakeMailService(
      folders: <MailFolder>[inboxFolder, trashFolder],
      byPath: <String, List<MailMessage>>{
        'INBOX': inboxMessages,
        'Trash': trashMessages,
      },
    );

    final container = ProviderContainer(
      overrides: [
        cacheServiceProvider.overrideWithValue(cache),
        secureStorageProvider.overrideWithValue(storage),
        kmuMailServiceProvider.overrideWithValue(fakeMailService),
      ],
    );
    addTearDown(container.dispose);

    container.listen<AuthState>(authControllerProvider, (_, __) {});
    container.read(authControllerProvider.notifier).setAuthState(
          isLoggedIn: true,
          token: 'formal_token',
          userId: '112000123',
          password: 'secret',
          userProfile: const UserProfile(
            userId: '112000123',
            userName: '高醫小明',
            userType: '學生',
          ),
        );

    final mailNotifier = container.read(mailProvider.notifier);
    await mailNotifier.initialize(forceReload: true);

    final email = container.read(mailProvider).config!.email;
    final store = MailCacheStore(storage: storage);

    // 初始化後 INBOX 快取應有 2 封信
    final before = await store.loadInboxCache(cache, email);
    expect(before, isNotNull);
    expect(before!.messages.map((m) => m.uid).toList(), <int>[101, 102]);

    // 切換到垃圾桶並刪除信件
    await mailNotifier.selectFolder(trashFolder);
    await mailNotifier.deleteMessages(<int>[201]);
    await Future<void>.delayed(Duration.zero);

    // INBOX 快取內的 2 封信必須完整保留，同時垃圾桶計數已更新為 0
    final afterDelete = await store.loadInboxCache(cache, email);
    expect(afterDelete, isNotNull);
    expect(afterDelete!.messages.map((m) => m.uid).toList(), <int>[101, 102]);
    final cachedTrash =
        afterDelete.folders.firstWhere((f) => f.path == 'Trash');
    expect(cachedTrash.totalCount, 0);

    // 移動垃圾桶信件回 INBOX 也不得清空既有 INBOX 快取
    await mailNotifier.selectFolder(trashFolder);
    await mailNotifier.moveMessages(<int>[201], 'INBOX');
    await Future<void>.delayed(Duration.zero);

    final afterMove = await store.loadInboxCache(cache, email);
    expect(afterMove, isNotNull);
    expect(afterMove!.messages.map((m) => m.uid).toList(), <int>[101, 102]);
  });
}
