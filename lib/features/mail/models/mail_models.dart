// 高醫校內信箱（IMAP / SMTP）資料模型

import 'dart:typed_data';

/// 郵件帳號與伺服器設定
class MailAccountConfig {
  const MailAccountConfig({
    required this.email,
    required this.password,
    this.displayName = '',
    this.imapHost = defaultImapHost,
    this.imapPort = defaultImapPort,
    this.smtpHost = defaultSmtpHost,
    this.smtpPort = defaultSmtpPort,
    this.isCustom = false,
  });

  static const String defaultImapHost = 'imap.kmu.edu.tw';
  static const int defaultImapPort = 993;
  static const String defaultSmtpHost = 'smtp.kmu.edu.tw';
  static const int defaultSmtpPort = 465;

  final String email;
  final String password;
  final String displayName;
  final String imapHost;
  final int imapPort;
  final String smtpHost;
  final int smtpPort;

  /// 是否由使用者手動覆寫過信箱帳號或密碼
  final bool isCustom;

  bool get isValid =>
      email.trim().isNotEmpty &&
      password.isNotEmpty &&
      imapHost.trim().isNotEmpty &&
      smtpHost.trim().isNotEmpty;

  /// 依高醫學號／職號自動推導校內信箱位址（學生為 u學號@kmu.edu.tw）
  static String deriveKmuEmail(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains('@')) return trimmed;
    if (RegExp(r'^[0-9]').hasMatch(trimmed)) {
      return 'u$trimmed@kmu.edu.tw';
    }
    return '$trimmed@kmu.edu.tw';
  }

  MailAccountConfig copyWith({
    String? email,
    String? password,
    String? displayName,
    String? imapHost,
    int? imapPort,
    String? smtpHost,
    int? smtpPort,
    bool? isCustom,
  }) {
    return MailAccountConfig(
      email: email ?? this.email,
      password: password ?? this.password,
      displayName: displayName ?? this.displayName,
      imapHost: imapHost ?? this.imapHost,
      imapPort: imapPort ?? this.imapPort,
      smtpHost: smtpHost ?? this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

/// 標準郵件資料夾類型
enum MailFolderType {
  inbox,
  starred,
  sent,
  drafts,
  junk,
  trash,
  custom,
}

/// 郵件資料夾
class MailFolder {
  const MailFolder({
    required this.path,
    required this.name,
    required this.type,
    this.unreadCount = 0,
    this.totalCount = 0,
  });

  final String path;
  final String name;
  final MailFolderType type;
  final int unreadCount;
  final int totalCount;

  MailFolder copyWith({
    String? path,
    String? name,
    MailFolderType? type,
    int? unreadCount,
    int? totalCount,
  }) {
    return MailFolder(
      path: path ?? this.path,
      name: name ?? this.name,
      type: type ?? this.type,
      unreadCount: unreadCount ?? this.unreadCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

/// 郵件附件資訊
class MailAttachment {
  const MailAttachment({
    required this.fileName,
    required this.mimeType,
    this.sizeBytes = 0,
    this.fetchId,
    this.bytes,
  });

  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String? fetchId;
  final Uint8List? bytes;

  String get formattedSize {
    if (sizeBytes <= 0) return '';
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// 郵件訊息
class MailMessage {
  const MailMessage({
    required this.uid,
    required this.sequenceId,
    required this.mailboxPath,
    required this.subject,
    required this.fromName,
    required this.fromAddress,
    this.toAddresses = const <String>[],
    this.ccAddresses = const <String>[],
    required this.date,
    this.snippet = '',
    this.textBody = '',
    this.htmlBody,
    this.isRead = false,
    this.isStarred = false,
    this.hasAttachments = false,
    this.attachments = const <MailAttachment>[],
    this.isBodyLoaded = false,
    this.messageId,
  });

  final int uid;
  final int sequenceId;
  final String mailboxPath;
  final String subject;
  final String fromName;
  final String fromAddress;
  final List<String> toAddresses;
  final List<String> ccAddresses;
  final DateTime date;
  final String snippet;
  final String textBody;
  final String? htmlBody;
  final bool isRead;
  final bool isStarred;
  final bool hasAttachments;
  final List<MailAttachment> attachments;
  final bool isBodyLoaded;
  final String? messageId;

  String get senderDisplay => fromName.isNotEmpty ? fromName : fromAddress;

  String get senderInitial {
    final text = senderDisplay.trim();
    if (text.isEmpty) return '?';
    return text.substring(0, 1).toUpperCase();
  }

  MailMessage copyWith({
    int? uid,
    int? sequenceId,
    String? mailboxPath,
    String? subject,
    String? fromName,
    String? fromAddress,
    List<String>? toAddresses,
    List<String>? ccAddresses,
    DateTime? date,
    String? snippet,
    String? textBody,
    String? htmlBody,
    bool? isRead,
    bool? isStarred,
    bool? hasAttachments,
    List<MailAttachment>? attachments,
    bool? isBodyLoaded,
    String? messageId,
  }) {
    return MailMessage(
      uid: uid ?? this.uid,
      sequenceId: sequenceId ?? this.sequenceId,
      mailboxPath: mailboxPath ?? this.mailboxPath,
      subject: subject ?? this.subject,
      fromName: fromName ?? this.fromName,
      fromAddress: fromAddress ?? this.fromAddress,
      toAddresses: toAddresses ?? this.toAddresses,
      ccAddresses: ccAddresses ?? this.ccAddresses,
      date: date ?? this.date,
      snippet: snippet ?? this.snippet,
      textBody: textBody ?? this.textBody,
      htmlBody: htmlBody ?? this.htmlBody,
      isRead: isRead ?? this.isRead,
      isStarred: isStarred ?? this.isStarred,
      hasAttachments: hasAttachments ?? this.hasAttachments,
      attachments: attachments ?? this.attachments,
      isBodyLoaded: isBodyLoaded ?? this.isBodyLoaded,
      messageId: messageId ?? this.messageId,
    );
  }
}

/// 撰寫模式
enum MailComposeMode {
  newMail,
  reply,
  replyAll,
  forward,
  editDraft,
}

/// 待寄出附件（本機檔案）
class OutgoingAttachment {
  const OutgoingAttachment({
    required this.fileName,
    required this.bytes,
    this.mimeType = 'application/octet-stream',
  });

  final String fileName;
  final Uint8List bytes;
  final String mimeType;

  String get formattedSize {
    final len = bytes.length;
    if (len < 1024) return '$len B';
    if (len < 1024 * 1024) return '${(len / 1024).toStringAsFixed(1)} KB';
    return '${(len / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// 列表篩選條件
enum MailFilter {
  all,
  unread,
  starred,
  hasAttachment,
}
