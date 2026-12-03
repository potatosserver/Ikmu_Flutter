// 高醫校內信箱 IMAP / SMTP 核心連線與郵件收發服務
// 預設伺服器：
// - IMAP：imap.kmu.edu.tw:993 (SSL/TLS)
// - SMTP：smtp.kmu.edu.tw:465 (SSL/TLS)

import 'dart:async';
import 'dart:typed_data';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../models/mail_models.dart';

class MailFetchPageResult {
  const MailFetchPageResult({
    required this.messages,
    required this.totalCount,
    required this.hasMore,
  });

  final List<MailMessage> messages;
  final int totalCount;
  final bool hasMore;
}

class KmuMailService {
  ImapClient? _imapClient;
  MailAccountConfig? _connectedConfig;
  Mailbox? _selectedMailbox;
  Future<void> _opQueue = Future<void>.value();

  /// 將 IMAP 連線操作序列化，避免併發存取同一條 TCP Socket
  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _opQueue = _opQueue.then((_) async {
      try {
        final result = await action();
        completer.complete(result);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<ImapClient> _ensureImapConnected(MailAccountConfig config) async {
    final existing = _imapClient;
    if (existing != null &&
        existing.isLoggedIn &&
        _connectedConfig?.email == config.email &&
        _connectedConfig?.password == config.password &&
        _connectedConfig?.imapHost == config.imapHost &&
        _connectedConfig?.imapPort == config.imapPort) {
      return existing;
    }

    await _disconnectImapInternal();

    final client = ImapClient(isLogEnabled: false);
    final useImplicitTls = config.imapPort == 993;
    await client.connectToServer(
      config.imapHost,
      config.imapPort,
      isSecure: useImplicitTls,
    );
    if (!useImplicitTls) {
      await client.startTls();
    }
    await client.login(config.email, config.password);
    _imapClient = client;
    _connectedConfig = config;
    _selectedMailbox = null;
    return client;
  }

  Future<void> _disconnectImapInternal() async {
    final existing = _imapClient;
    _imapClient = null;
    _connectedConfig = null;
    _selectedMailbox = null;
    if (existing != null) {
      try {
        if (existing.isLoggedIn) {
          await existing.logout();
        }
      } catch (_) {}
      try {
        await existing.disconnect();
      } catch (_) {}
    }
  }

  Future<void> disconnect() => _serialized(_disconnectImapInternal);

  /// 測試 IMAP 與 SMTP 連線是否皆可用
  Future<void> testConnection(MailAccountConfig config) async {
    await _serialized(() async {
      final imap = ImapClient(isLogEnabled: false);
      try {
        final useImplicitImapTls = config.imapPort == 993;
        await imap.connectToServer(
          config.imapHost,
          config.imapPort,
          isSecure: useImplicitImapTls,
        );
        if (!useImplicitImapTls) {
          await imap.startTls();
        }
        await imap.login(config.email, config.password);
        await imap.logout();
      } finally {
        try {
          await imap.disconnect();
        } catch (_) {}
      }

      final smtp = SmtpClient('kmu.edu.tw', isLogEnabled: false);
      try {
        final useImplicitSmtpTls = config.smtpPort == 465;
        await smtp.connectToServer(
          config.smtpHost,
          config.smtpPort,
          isSecure: useImplicitSmtpTls,
        );
        await smtp.ehlo();
        if (!useImplicitSmtpTls) {
          if (!smtp.serverInfo.supportsStartTls) {
            throw Exception('SMTP 伺服器不支援 STARTTLS 加密，已中止連線以保護帳號密碼');
          }
          await smtp.startTls();
        }
        await smtp.authenticate(
          config.email,
          config.password,
          AuthMechanism.plain,
        );
        await smtp.quit();
      } finally {
        try {
          await smtp.disconnect();
        } catch (_) {}
      }
    });
  }

  /// 取得所有郵件資料夾（並自動補上「已加星號」虛擬資料夾）
  Future<List<MailFolder>> listFolders(MailAccountConfig config) {
    return _serialized(() async {
      final client = await _ensureImapConnected(config);
      final mailboxes = await client.listMailboxes();

      final folders = <MailFolder>[];
      var inboxUnread = 0;

      for (final mb in mailboxes) {
        if (mb.isNotSelectable) continue;
        final type = _classifyMailbox(mb);
        var unread = 0;
        var total = 0;
        if (type == MailFolderType.inbox) {
          try {
            final status = await client.statusMailbox(
              mb,
              const <StatusFlags>[StatusFlags.unseen, StatusFlags.messages],
            );
            unread = status.messagesUnseen;
            total = status.messagesExists;
            inboxUnread = unread;
          } catch (_) {}
        }
        folders.add(
          MailFolder(
            path: mb.path,
            name: mb.name,
            type: type,
            unreadCount: unread,
            totalCount: total,
          ),
        );
      }

      // 確保收件匣存在
      if (!folders.any((f) => f.type == MailFolderType.inbox)) {
        folders.insert(
          0,
          MailFolder(
            path: 'INBOX',
            name: 'INBOX',
            type: MailFolderType.inbox,
            unreadCount: inboxUnread,
          ),
        );
      }

      // 依常見順序排列，並在收件匣後插入「已加星號」虛擬資料夾
      folders.sort((a, b) => _folderOrder(a.type).compareTo(_folderOrder(b.type)));
      final inboxIdx = folders.indexWhere((f) => f.type == MailFolderType.inbox);
      folders.insert(
        inboxIdx >= 0 ? inboxIdx + 1 : 0,
        const MailFolder(
          path: '__STARRED__',
          name: 'Starred',
          type: MailFolderType.starred,
        ),
      );

      return folders;
    });
  }

  /// 分頁取得指定資料夾郵件清單（最新優先）
  Future<MailFetchPageResult> fetchMessages({
    required MailAccountConfig config,
    required MailFolder folder,
    int pageSize = 25,
    int offset = 0,
  }) {
    return _serialized(() async {
      final client = await _ensureImapConnected(config);

      // 「已加星號」：搜尋收件匣內所有 \Flagged 郵件
      if (folder.type == MailFolderType.starred) {
        await _selectMailboxByPath(client, 'INBOX');
        final searchResult = await client.searchMessages(
          searchCriteria: 'FLAGGED',
        );
        final seq = searchResult.matchingSequence;
        if (seq == null || seq.isEmpty) {
          return const MailFetchPageResult(
            messages: <MailMessage>[],
            totalCount: 0,
            hasMore: false,
          );
        }
        final allIds = seq.toList().reversed.toList();
        final slice = allIds.skip(offset).take(pageSize).toList();
        if (slice.isEmpty) {
          return MailFetchPageResult(
            messages: const <MailMessage>[],
            totalCount: allIds.length,
            hasMore: false,
          );
        }
        final fetchSeq = MessageSequence();
        for (final id in slice) {
          fetchSeq.add(id);
        }
        final fetchResult = await client.fetchMessages(
          fetchSeq,
          '(UID FLAGS ENVELOPE BODYSTRUCTURE BODY.PEEK[TEXT]<0.240>)',
        );
        final parsed = fetchResult.messages
            .map((m) => _mapEnvelopeMessage(m, 'INBOX'))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        return MailFetchPageResult(
          messages: parsed,
          totalCount: allIds.length,
          hasMore: offset + slice.length < allIds.length,
        );
      }

      final mailbox = await _selectMailboxByPath(client, folder.path);
      final total = mailbox.messagesExists;
      if (total <= 0) {
        return const MailFetchPageResult(
          messages: <MailMessage>[],
          totalCount: 0,
          hasMore: false,
        );
      }

      final end = total - offset;
      if (end <= 0) {
        return MailFetchPageResult(
          messages: const <MailMessage>[],
          totalCount: total,
          hasMore: false,
        );
      }
      final start = (end - pageSize + 1).clamp(1, end);
      final seq = MessageSequence.fromRange(start, end);

      final fetchResult = await client.fetchMessages(
        seq,
        '(UID FLAGS ENVELOPE BODYSTRUCTURE BODY.PEEK[TEXT]<0.240>)',
      );
      final parsed = fetchResult.messages
          .map((m) => _mapEnvelopeMessage(m, folder.path))
          .toList()
        ..sort((a, b) => b.sequenceId.compareTo(a.sequenceId));

      return MailFetchPageResult(
        messages: parsed,
        totalCount: total,
        hasMore: start > 1,
      );
    });
  }

  /// 取得單封郵件完整內文與附件清單
  Future<MailMessage> fetchMessageDetail({
    required MailAccountConfig config,
    required MailMessage summary,
  }) {
    return _serialized(() async {
      final client = await _ensureImapConnected(config);
      await _selectMailboxByPath(client, summary.mailboxPath);

      final fetchResult = await client.uidFetchMessage(
        summary.uid,
        'BODY.PEEK[]',
      );
      if (fetchResult.messages.isEmpty) {
        return summary.copyWith(isBodyLoaded: true);
      }
      final mime = fetchResult.messages.first;
      final plainText = mime.decodeTextPlainPart()?.trim() ?? '';
      final htmlText = mime.decodeTextHtmlPart()?.trim();

      final attachments = <MailAttachment>[];
      final contentInfos = mime.findContentInfo(
        disposition: ContentDisposition.attachment,
      );
      for (final info in contentInfos) {
        final part = mime.getPart(info.fetchId);
        Uint8List? partBytes;
        try {
          partBytes = part?.decodeContentBinary();
        } catch (_) {}
        attachments.add(
          MailAttachment(
            fileName: info.fileName ?? 'attachment',
            mimeType: info.mediaType?.text ?? 'application/octet-stream',
            sizeBytes: info.size ?? partBytes?.length ?? 0,
            fetchId: info.fetchId,
            bytes: partBytes,
          ),
        );
      }

      return summary.copyWith(
        textBody: plainText,
        htmlBody: (htmlText != null && htmlText.isNotEmpty) ? htmlText : null,
        snippet: plainText.isNotEmpty
            ? _makeSnippet(plainText)
            : summary.snippet,
        hasAttachments: attachments.isNotEmpty || summary.hasAttachments,
        attachments: attachments,
        isBodyLoaded: true,
        messageId: mime.getHeaderValue('message-id') ?? summary.messageId,
      );
    });
  }

  /// 設定已讀／未讀狀態
  Future<void> setReadStatus({
    required MailAccountConfig config,
    required String mailboxPath,
    required List<int> uids,
    required bool isRead,
  }) {
    return _serialized(() async {
      if (uids.isEmpty) return;
      final client = await _ensureImapConnected(config);
      await _selectMailboxByPath(client, mailboxPath);
      final seq = _uidSequence(uids);
      await client.uidStore(
        seq,
        const <String>[MessageFlags.seen],
        action: isRead ? StoreAction.add : StoreAction.remove,
      );
    });
  }

  /// 設定星號狀態
  Future<void> setStarredStatus({
    required MailAccountConfig config,
    required String mailboxPath,
    required List<int> uids,
    required bool isStarred,
  }) {
    return _serialized(() async {
      if (uids.isEmpty) return;
      final client = await _ensureImapConnected(config);
      await _selectMailboxByPath(client, mailboxPath);
      final seq = _uidSequence(uids);
      await client.uidStore(
        seq,
        const <String>[MessageFlags.flagged],
        action: isStarred ? StoreAction.add : StoreAction.remove,
      );
    });
  }

  /// 刪除郵件（若在非垃圾桶且伺服器有垃圾桶則移至垃圾桶，否則直接標記刪除並清除）
  Future<void> deleteMessages({
    required MailAccountConfig config,
    required String mailboxPath,
    required List<int> uids,
    String? trashMailboxPath,
  }) {
    return _serialized(() async {
      if (uids.isEmpty) return;
      final client = await _ensureImapConnected(config);
      await _selectMailboxByPath(client, mailboxPath);
      final seq = _uidSequence(uids);

      if (trashMailboxPath != null &&
          trashMailboxPath.isNotEmpty &&
          trashMailboxPath != mailboxPath) {
        try {
          await client.uidMove(seq, targetMailboxPath: trashMailboxPath);
          return;
        } catch (e) {
          debugPrint('[Mail] MOVE 失敗，改用 COPY+DELETE: $e');
          try {
            await client.uidCopy(seq, targetMailboxPath: trashMailboxPath);
          } catch (_) {}
        }
      }

      await client.uidStore(
        seq,
        const <String>[MessageFlags.deleted],
        action: StoreAction.add,
      );
      await client.expunge();
    });
  }

  /// 透過 SMTP 寄出郵件（並自動備份至 IMAP 寄件備份資料夾）
  Future<void> sendEmail({
    required MailAccountConfig config,
    required List<String> to,
    List<String> cc = const <String>[],
    List<String> bcc = const <String>[],
    required String subject,
    required String body,
    List<OutgoingAttachment> attachments = const <OutgoingAttachment>[],
    String? inReplyToMessageId,
    String? sentMailboxPath,
  }) async {
    final builder = MessageBuilder.prepareMultipartMixedMessage()
      ..from = <MailAddress>[
        MailAddress(
          config.displayName.isNotEmpty ? config.displayName : null,
          config.email,
        ),
      ]
      ..to = to.map((e) => MailAddress(null, e.trim())).toList()
      ..subject = subject;

    if (cc.isNotEmpty) {
      builder.cc = cc.map((e) => MailAddress(null, e.trim())).toList();
    }
    if (bcc.isNotEmpty) {
      builder.bcc = bcc.map((e) => MailAddress(null, e.trim())).toList();
    }
    if (inReplyToMessageId != null && inReplyToMessageId.isNotEmpty) {
      builder.setHeader('In-Reply-To', inReplyToMessageId);
      builder.setHeader('References', inReplyToMessageId);
    }

    builder.addTextPlain(body);

    for (final att in attachments) {
      builder.addBinary(
        att.bytes,
        MediaType.fromText(att.mimeType),
        filename: att.fileName,
      );
    }

    final mimeMessage = builder.buildMimeMessage();

    final smtp = SmtpClient('kmu.edu.tw', isLogEnabled: false);
    try {
      final useImplicitSmtpTls = config.smtpPort == 465;
      await smtp.connectToServer(
        config.smtpHost,
        config.smtpPort,
        isSecure: useImplicitSmtpTls,
      );
      await smtp.ehlo();
      if (!useImplicitSmtpTls) {
        if (!smtp.serverInfo.supportsStartTls) {
          throw Exception('SMTP 伺服器不支援 STARTTLS 加密，已中止寄信以保護帳號密碼');
        }
        await smtp.startTls();
      }
      await smtp.authenticate(
        config.email,
        config.password,
        AuthMechanism.plain,
      );
      final sendResponse = await smtp.sendMessage(mimeMessage);
      if (!sendResponse.isOkStatus) {
        throw Exception('SMTP 寄信失敗: ${sendResponse.message}');
      }
      await smtp.quit();
    } finally {
      try {
        await smtp.disconnect();
      } catch (_) {}
    }

    // 嘗試備份至 IMAP 寄件備份資料夾
    if (sentMailboxPath != null && sentMailboxPath.isNotEmpty) {
      try {
        await _serialized(() async {
          final client = await _ensureImapConnected(config);
          await client.appendMessage(
            mimeMessage,
            flags: const <String>[MessageFlags.seen],
            targetMailboxPath: sentMailboxPath,
          );
        });
      } catch (e) {
        debugPrint('[Mail] 寫入寄件備份失敗（信件已成功寄出）: $e');
      }
    }
  }

  /// 儲存草稿至 IMAP Drafts 資料夾
  Future<void> saveDraft({
    required MailAccountConfig config,
    required List<String> to,
    List<String> cc = const <String>[],
    required String subject,
    required String body,
    required String draftsMailboxPath,
  }) async {
    final builder = MessageBuilder.prepareMultipartAlternativeMessage()
      ..from = <MailAddress>[
        MailAddress(
          config.displayName.isNotEmpty ? config.displayName : null,
          config.email,
        ),
      ]
      ..subject = subject;
    if (to.isNotEmpty) {
      builder.to = to.map((e) => MailAddress(null, e.trim())).toList();
    }
    if (cc.isNotEmpty) {
      builder.cc = cc.map((e) => MailAddress(null, e.trim())).toList();
    }
    builder.addTextPlain(body);
    final mimeMessage = builder.buildMimeMessage();

    await _serialized(() async {
      final client = await _ensureImapConnected(config);
      await client.appendMessage(
        mimeMessage,
        flags: const <String>[MessageFlags.draft, MessageFlags.seen],
        targetMailboxPath: draftsMailboxPath,
      );
    });
  }

  // ── 私有輔助方法 ────────────────────────────────────────────

  Future<Mailbox> _selectMailboxByPath(ImapClient client, String path) async {
    if (_selectedMailbox != null && _selectedMailbox!.path == path) {
      return _selectedMailbox!;
    }
    final mailbox = await client.selectMailboxByPath(path);
    _selectedMailbox = mailbox;
    return mailbox;
  }

  MessageSequence _uidSequence(List<int> uids) {
    final seq = MessageSequence(isUidSequence: true);
    for (final uid in uids) {
      seq.add(uid);
    }
    return seq;
  }

  MailFolderType _classifyMailbox(Mailbox mb) {
    if (mb.isInbox || mb.path.toUpperCase() == 'INBOX') {
      return MailFolderType.inbox;
    }
    if (mb.isSent ||
        mb.name.toLowerCase().contains('sent') ||
        mb.name.contains('寄件')) {
      return MailFolderType.sent;
    }
    if (mb.isDrafts ||
        mb.name.toLowerCase().contains('draft') ||
        mb.name.contains('草稿')) {
      return MailFolderType.drafts;
    }
    if (mb.isJunk ||
        mb.name.toLowerCase().contains('spam') ||
        mb.name.toLowerCase().contains('junk') ||
        mb.name.contains('垃圾郵件')) {
      return MailFolderType.junk;
    }
    if (mb.isTrash ||
        mb.name.toLowerCase().contains('trash') ||
        mb.name.toLowerCase().contains('deleted') ||
        mb.name.contains('垃圾桶')) {
      return MailFolderType.trash;
    }
    return MailFolderType.custom;
  }

  int _folderOrder(MailFolderType type) {
    switch (type) {
      case MailFolderType.inbox:
        return 0;
      case MailFolderType.starred:
        return 1;
      case MailFolderType.sent:
        return 2;
      case MailFolderType.drafts:
        return 3;
      case MailFolderType.junk:
        return 4;
      case MailFolderType.trash:
        return 5;
      case MailFolderType.custom:
        return 6;
    }
  }

  MailMessage _mapEnvelopeMessage(MimeMessage mime, String mailboxPath) {
    final fromList = mime.from;
    final from = (fromList != null && fromList.isNotEmpty)
        ? fromList.first
        : null;
    final toList = (mime.to ?? const <MailAddress>[])
        .map((a) => a.email)
        .where((e) => e.isNotEmpty)
        .toList();
    final ccList = (mime.cc ?? const <MailAddress>[])
        .map((a) => a.email)
        .where((e) => e.isNotEmpty)
        .toList();

    final rawSnippet = mime.decodeTextPlainPart() ?? '';
    final subject = mime.decodeSubject()?.trim() ?? '';

    return MailMessage(
      uid: mime.uid ?? mime.sequenceId ?? 0,
      sequenceId: mime.sequenceId ?? 0,
      mailboxPath: mailboxPath,
      subject: subject,
      fromName: from?.personalName?.trim() ?? '',
      fromAddress: from?.email ?? '',
      toAddresses: toList,
      ccAddresses: ccList,
      date: mime.decodeDate()?.toLocal() ?? DateTime.now(),
      snippet: _makeSnippet(rawSnippet),
      isRead: mime.isSeen,
      isStarred: mime.isFlagged,
      hasAttachments: mime.hasAttachments(),
      messageId: mime.getHeaderValue('message-id'),
    );
  }

  String _makeSnippet(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= 120) return cleaned;
    return '${cleaned.substring(0, 120)}...';
  }
}
