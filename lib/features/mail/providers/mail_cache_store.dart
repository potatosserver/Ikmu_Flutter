// 校園信箱本機快取、安全憑證與滑動偏好儲存（從 mail_providers.dart 拆分）

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/cache/cache_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/logger.dart';
import '../models/mail_models.dart';
import 'mail_state.dart';

class MailInboxCacheSnapshot {
  const MailInboxCacheSnapshot({
    required this.folders,
    required this.messages,
  });

  final List<MailFolder> folders;
  final List<MailMessage> messages;
}

class MailCacheStore {
  const MailCacheStore({FlutterSecureStorage? storage})
      : _customStorage = storage;

  final FlutterSecureStorage? _customStorage;

  static const FlutterSecureStorage _defaultStorage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  FlutterSecureStorage get _storage => _customStorage ?? _defaultStorage;

  static const String _keyEmail = 'kmu_mail_custom_email';
  static const String _keyPassword = 'kmu_mail_custom_password';
  static const String _keyImapHost = 'kmu_mail_imap_host';
  static const String _keyImapPort = 'kmu_mail_imap_port';
  static const String _keySmtpHost = 'kmu_mail_smtp_host';
  static const String _keySmtpPort = 'kmu_mail_smtp_port';
  static const String _inboxCacheKey = 'kmu_mail_inbox_cache_v1';
  static const String _prefSwipeRight = 'kmu_mail_swipe_right_v1';
  static const String _prefSwipeLeft = 'kmu_mail_swipe_left_v1';

  Future<({MailSwipeAction right, MailSwipeAction left})?>
      loadSwipePreferences() async {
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
      return (right: right, left: left);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSwipePreferences({
    required MailSwipeAction right,
    required MailSwipeAction left,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSwipeRight, right.name);
      await prefs.setString(_prefSwipeLeft, left.name);
    } catch (_) {}
  }

  Future<MailAccountConfig> loadAccountConfig({
    required String userId,
    required String password,
    required String displayName,
  }) async {
    final defaultEmail = MailAccountConfig.deriveKmuEmail(userId);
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
            : password,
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
        password: password,
        displayName: displayName,
      );
    }
  }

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
      logger.w('[MailCacheStore] 儲存信箱設定失敗', error: e);
    }
  }

  Future<void> clearAll(CacheService cacheService) async {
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
      await cacheService.delete(CacheBoxes.generic, _inboxCacheKey);
    } catch (_) {}
  }

  Future<MailInboxCacheSnapshot?> loadInboxCache(
    CacheService cacheService,
    String email,
  ) async {
    try {
      final cached = await cacheService.getAsync<Map<String, dynamic>>(
        CacheBoxes.generic,
        _inboxCacheKey,
        fromJson: (v) =>
            v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
      );
      if (cached == null || cached['email'] != email) return null;

      final restoredFolders = <MailFolder>[];
      final rawFolders = cached['folders'];
      if (rawFolders is List && rawFolders.isNotEmpty) {
        for (final f in rawFolders.whereType<Map>()) {
          final path = f['path']?.toString() ?? '';
          if (path.isEmpty) continue;
          final typeName = f['type']?.toString() ?? 'custom';
          final type = MailFolderType.values.firstWhere(
            (e) => e.name == typeName,
            orElse: () => MailFolderType.custom,
          );
          restoredFolders.add(
            MailFolder(
              path: path,
              name: f['name']?.toString() ?? '',
              type: type,
              unreadCount: (f['unreadCount'] as num?)?.toInt() ?? 0,
              totalCount: (f['totalCount'] as num?)?.toInt() ?? 0,
            ),
          );
        }
      }

      final restoredMessages = <MailMessage>[];
      final rawList = cached['messages'];
      if (rawList is List && rawList.isNotEmpty) {
        for (final m in rawList.whereType<Map>()) {
          restoredMessages.add(
            MailMessage(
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
              date: DateTime.tryParse(m['date']?.toString() ?? '') ??
                  DateTime.now(),
              snippet: m['snippet']?.toString() ?? '',
              isRead: m['isRead'] == true,
              isStarred: m['isStarred'] == true,
              hasAttachments: m['hasAttachments'] == true,
            ),
          );
        }
      }

      return MailInboxCacheSnapshot(
        folders: restoredFolders,
        messages: restoredMessages,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveInboxCache(
    CacheService cacheService, {
    required String email,
    required List<MailMessage> messages,
    required List<MailFolder> folders,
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
      final folderList = folders.map((f) {
        return <String, dynamic>{
          'path': f.path,
          'name': f.name,
          'type': f.type.name,
          'unreadCount': f.unreadCount,
          'totalCount': f.totalCount,
        };
      }).toList();
      await cacheService.set<Map<String, dynamic>>(
        CacheBoxes.generic,
        _inboxCacheKey,
        <String, dynamic>{
          'email': email,
          'messages': slice,
          'folders': folderList,
        },
        fromJson: (v) =>
            v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
        ttl: CacheTTL.generic,
      );
    } catch (_) {}
  }

  /// 僅更新已快取的資料夾計數，保留既有收件匣信件清單不被非 INBOX 操作覆蓋
  Future<void> updateCachedFolders(
    CacheService cacheService, {
    required String email,
    required List<MailFolder> folders,
  }) async {
    try {
      final cached = await cacheService.getAsync<Map<String, dynamic>>(
        CacheBoxes.generic,
        _inboxCacheKey,
        fromJson: (v) =>
            v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
      );
      if (cached == null || cached['email'] != email) return;

      final folderList = folders.map((f) {
        return <String, dynamic>{
          'path': f.path,
          'name': f.name,
          'type': f.type.name,
          'unreadCount': f.unreadCount,
          'totalCount': f.totalCount,
        };
      }).toList();
      await cacheService.set<Map<String, dynamic>>(
        CacheBoxes.generic,
        _inboxCacheKey,
        <String, dynamic>{
          'email': email,
          'messages': cached['messages'] ?? const <Map<String, dynamic>>[],
          'folders': folderList,
        },
        fromJson: (v) =>
            v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
        ttl: CacheTTL.generic,
      );
    } catch (_) {}
  }
}
