// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'mail_providers.dart';

/// 校園信箱郵件操作（已讀、星號、刪除、移動、寄信、草稿、搜尋與示範模式）
extension MailNotifierOperations on MailNotifier {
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
      _syncDemoFolders();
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
      logger.w('[MailNotifier] 更新已讀狀態失敗', error: e);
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
      _syncDemoFolders();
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
      logger.w('[MailNotifier] 更新星號失敗', error: e);
    }
  }

  /// 刪除郵件
  Future<void> deleteMessages(List<int> uids) async {
    if (uids.isEmpty) return;
    final uidSet = uids.toSet();
    final mailboxPath = _mailboxPathForUids(uids);

    final previous = state.messages;
    final removed = previous.where((m) => uidSet.contains(m.uid)).toList();
    final removedCount = removed.length;
    final removedUnread = removed.where((m) => !m.isRead).length;
    final remaining = previous.where((m) => !uidSet.contains(m.uid)).toList();
    state = state.copyWith(
      messages: remaining,
      totalCount: (state.totalCount - removedCount).clamp(0, 999999),
      selectedUids: const <int>{},
    );
    _adjustFolderCounts(
      sourcePath: mailboxPath,
      targetPath: state.isInTrash ? null : state.trashMailboxPath,
      count: removedCount,
      unreadCount: removedUnread,
      currentMessages: remaining,
    );

    if (state.isDemoMode) {
      _demoStore = _demoStore
          .map((m) {
            if (!uidSet.contains(m.uid)) return m;
            if (m.mailboxPath == 'Trash') return null;
            return m.copyWith(mailboxPath: 'Trash');
          })
          .whereType<MailMessage>()
          .toList();
      _syncDemoFolders();
      return;
    }

    final config = state.config;
    if (config == null) return;
    try {
      await _service.deleteMessages(
        config: config,
        mailboxPath: mailboxPath,
        uids: uids,
        trashMailboxPath: state.trashMailboxPath,
      );
    } catch (e) {
      logger.w('[MailNotifier] 刪除郵件失敗', error: e);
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
    final removed = previous.where((m) => uidSet.contains(m.uid)).toList();
    final removedCount = removed.length;
    final removedUnread = removed.where((m) => !m.isRead).length;
    final remaining = previous.where((m) => !uidSet.contains(m.uid)).toList();
    state = state.copyWith(
      messages: remaining,
      totalCount: (state.totalCount - removedCount).clamp(0, 999999),
      selectedUids: const <int>{},
    );
    _adjustFolderCounts(
      sourcePath: sourcePath,
      targetPath: targetMailboxPath,
      count: removedCount,
      unreadCount: removedUnread,
      currentMessages: remaining,
    );

    if (state.isDemoMode) {
      _demoStore = _demoStore.map((m) {
        if (!uidSet.contains(m.uid)) return m;
        return m.copyWith(mailboxPath: targetMailboxPath);
      }).toList();
      _syncDemoFolders();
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
      logger.w('[MailNotifier] 移動郵件失敗', error: e);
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
      final maxUid = _demoStore.fold<int>(
        1000,
        (acc, m) => m.uid > acc ? m.uid : acc,
      );
      final newUid = maxUid + 1;
      _demoStore.insert(
        0,
        MailMessage(
          uid: newUid,
          sequenceId: newUid,
          mailboxPath: 'Sent',
          subject: subject,
          fromName: state.config?.displayName ?? MailDemoData.demoDisplayName,
          fromAddress: state.config?.email ?? MailDemoData.demoEmail,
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
      } else {
        _syncDemoFolders();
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
      final maxUid = _demoStore.fold<int>(
        2000,
        (acc, m) => m.uid > acc ? m.uid : acc,
      );
      final newUid = maxUid + 1;
      _demoStore.insert(
        0,
        MailMessage(
          uid: newUid,
          sequenceId: newUid,
          mailboxPath: 'Drafts',
          subject: subject.isEmpty ? '(無主旨)' : subject,
          fromName: state.config?.displayName ?? MailDemoData.demoDisplayName,
          fromAddress: state.config?.email ?? MailDemoData.demoEmail,
          toAddresses: to,
          ccAddresses: cc,
          date: DateTime.now(),
          snippet: body.replaceAll('\n', ' '),
          textBody: body,
          isRead: true,
          isBodyLoaded: true,
        ),
      );
      if (state.currentFolder.type == MailFolderType.drafts) {
        _applyDemoFolder(state.currentFolder);
      } else {
        _syncDemoFolders();
      }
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

  // ── 搜尋、篩選、多選 ──────────────────────────────────────────

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(MailFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void selectAll(List<int> uids) {
    state = state.copyWith(selectedUids: uids.toSet());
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
}
