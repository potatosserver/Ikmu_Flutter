// 郵件閱讀詳情頁（支援 HTML 渲染、純文字切換、展開收件詳情、附件下載儲存與回覆／全部回覆／轉寄）

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import '../widgets/mail_detail_components.dart';
import '../widgets/mail_unified_web_view.dart';
import '../../../shared/widgets/app_back_button.dart';
import 'mail_compose_page.dart';

class MailDetailPage extends StatelessWidget {
  const MailDetailPage({super.key, required this.initialMessage});

  final MailMessage initialMessage;

  @override
  Widget build(BuildContext context) {
    return MailDetailView(initialMessage: initialMessage);
  }
}

class MailDetailView extends ConsumerStatefulWidget {
  const MailDetailView({
    super.key,
    required this.initialMessage,
    this.embedded = false,
    this.onCloseOrDismissed,
  });

  final MailMessage initialMessage;
  final bool embedded;
  final VoidCallback? onCloseOrDismissed;

  @override
  ConsumerState<MailDetailView> createState() => _MailDetailViewState();
}

class _MailDetailViewState extends ConsumerState<MailDetailView> {
  late MailMessage _message;
  bool _isLoadingDetail = false;
  bool _showDetailsCard = false;
  bool _forcePlainText = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _message = widget.initialMessage;
    _loadFullMessage();
  }

  @override
  void didUpdateWidget(covariant MailDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMessage.uid != widget.initialMessage.uid ||
        oldWidget.initialMessage.mailboxPath !=
            widget.initialMessage.mailboxPath) {
      _message = widget.initialMessage;
      _showDetailsCard = false;
      _forcePlainText = false;
      _loadFullMessage();
    }
  }

  void _finishAfterAction() {
    if (!mounted) return;
    if (widget.embedded) {
      widget.onCloseOrDismissed?.call();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _loadFullMessage() async {
    setState(() {
      _isLoadingDetail = !_message.isBodyLoaded;
      _loadError = null;
    });
    try {
      final detailed =
          await ref.read(mailProvider.notifier).loadMessageDetail(_message);
      if (!mounted) return;
      setState(() {
        _message = detailed;
        _isLoadingDetail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _toggleStar() async {
    final next = !_message.isStarred;
    setState(() => _message = _message.copyWith(isStarred: next));
    await ref
        .read(mailProvider.notifier)
        .setStarredStatus(<int>[_message.uid], isStarred: next);
  }

  Future<void> _markUnreadAndExit() async {
    await ref
        .read(mailProvider.notifier)
        .setReadStatus(<int>[_message.uid], isRead: false);
    _finishAfterAction();
  }

  Future<void> _restoreToInboxAndExit() async {
    await ref.read(mailProvider.notifier).restoreFromTrash(<int>[_message.uid]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).l10nUi_c1e4edea)),
    );
    _finishAfterAction();
  }

  Future<void> _deleteAndExit({required bool isInTrash}) async {
    if (isInTrash) {
      final cs = Theme.of(context).colorScheme;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).l10nUi_73fe0b78),
          content: Text(AppLocalizations.of(context).l10nUi_b3b14a3e),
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
      if (confirmed != true) return;
    }
    await ref.read(mailProvider.notifier).deleteMessages(<int>[_message.uid]);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isInTrash
              ? AppLocalizations.of(context).l10nUi_0acb6831
              : l10n.mailDeleted,
        ),
      ),
    );
    _finishAfterAction();
  }

  Future<void> _openCompose(MailComposeMode mode) async {
    await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MailComposePage(
          mode: mode,
          originalMessage: _message,
        ),
      ),
    );
  }

  Future<void> _saveAttachment(MailAttachment attachment) async {
    final l10n = AppLocalizations.of(context);
    final bytes = attachment.bytes;
    if (bytes == null || bytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mailAttachmentUnavailable)),
      );
      return;
    }
    if (kIsWeb) {
      if (attachment.mimeType.startsWith('text/')) {
        final content = utf8.decode(bytes, allowMalformed: true);
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(attachment.fileName),
            content: SingleChildScrollView(child: SelectableText(content)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.commonClose),
              ),
            ],
          ),
        );
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.mailAttachmentSaved}: ${attachment.fileName}')),
      );
      return;
    }
    try {
      Directory dir;
      if (Platform.isAndroid) {
        final ext = await getExternalStorageDirectory();
        dir = ext ?? await getApplicationDocumentsDirectory();
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
      final safeName = sanitizeAttachmentFileName(attachment.fileName);
      final file = File('${dir.path}/$safeName');
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.mailAttachmentSaved}: $safeName')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _previewOrSaveAttachment(MailAttachment attachment) async {
    final bytes = attachment.bytes;
    if (bytes == null || bytes.isEmpty) {
      await _saveAttachment(attachment);
      return;
    }
    if (isImageMailAttachment(attachment)) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(
                  attachment.fileName,
                  overflow: TextOverflow.ellipsis,
                ),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.download_rounded),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _saveAttachment(attachment);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Flexible(
                child: InteractiveViewer(
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }
    await _saveAttachment(attachment);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final mailboxPath = _message.mailboxPath;
    final isInTrash = ref.watch(
      mailProvider.select(
        (s) =>
            s.isInTrash ||
            (s.trashMailboxPath != null && mailboxPath == s.trashMailboxPath),
      ),
    );
    final hasHtml = _message.htmlBody != null && _message.htmlBody!.isNotEmpty;
    final dateFull = DateFormat('yyyy/MM/dd HH:mm').format(_message.date);

    final actionButtons = <Widget>[
      if (isInTrash)
        IconButton(
          icon: const Icon(Icons.move_to_inbox_outlined),
          tooltip: AppLocalizations.of(context).l10nUi_ca5e8d48,
          onPressed: _restoreToInboxAndExit,
        ),
      if (hasHtml)
        IconButton(
          icon: Icon(
            _forcePlainText
                ? Icons.html_rounded
                : Icons.text_fields_rounded,
          ),
          tooltip: _forcePlainText
              ? l10n.mailViewHtml
              : l10n.mailViewPlainText,
          onPressed: () =>
              setState(() => _forcePlainText = !_forcePlainText),
        ),
      IconButton(
        icon: const Icon(Icons.mark_email_unread_outlined),
        tooltip: l10n.mailMarkUnread,
        onPressed: _markUnreadAndExit,
      ),
      IconButton(
        icon: Icon(
          isInTrash
              ? Icons.delete_forever_outlined
              : Icons.delete_outline_rounded,
        ),
        tooltip: isInTrash
            ? AppLocalizations.of(context).l10nUi_25226fcd
            : l10n.mailDeleteAction,
        onPressed: () => _deleteAndExit(isInTrash: isInTrash),
      ),
    ];

    final contentBody = Column(
      children: [
        if (widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actionButtons,
            ),
          ),
        Expanded(
            child: (!kIsWeb &&
                    hasHtml &&
                    !_forcePlainText &&
                    !_isLoadingDetail &&
                    _loadError == null)
                ? MailUnifiedWebView(
                    key: ValueKey<String>(
                      'mail_full_${_message.uid}_${_message.htmlBody!.length}_${_message.attachments.length}',
                    ),
                    message: _message,
                    l10n: l10n,
                    avatarColor: mailAvatarColor(_message.fromAddress, cs),
                    dateShort: DateFormat('MM/dd HH:mm').format(_message.date),
                    dateFull: dateFull,
                    onToggleStar: _toggleStar,
                    onTapAttachment: _previewOrSaveAttachment,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    children: [
                      // 主旨 + 星號
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                _message.subject.isEmpty
                                    ? l10n.mailNoSubject
                                    : _message.subject,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                _message.isStarred
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: _message.isStarred
                                    ? const Color(0xFFF59E0B)
                                    : cs.onSurfaceVariant,
                              ),
                              onPressed: _toggleStar,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Gmail 風格圓角信件卡片（寄件者資訊 + 內文）
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                        decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 寄件者列
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(
                                () => _showDetailsCard = !_showDetailsCard,
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: mailAvatarColor(
                                        _message.fromAddress,
                                        cs,
                                      ),
                                      child: Text(
                                        _message.senderInitial,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _message.senderDisplay,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                DateFormat('MM/dd HH:mm')
                                                    .format(_message.date),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${l10n.mailToLabel} ${_message.toAddresses.isEmpty ? '-' : _message.toAddresses.join(', ')}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                _showDetailsCard
                                                    ? Icons.expand_less_rounded
                                                    : Icons.expand_more_rounded,
                                                size: 18,
                                                color: cs.onSurfaceVariant,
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

                            // 可展開的詳細標頭資訊卡片
                            if (_showDetailsCard) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    MailDetailHeaderRow(
                                      label: l10n.mailFromLabel,
                                      value:
                                          '${_message.senderDisplay} <${_message.fromAddress}>',
                                    ),
                                    const SizedBox(height: 6),
                                    MailDetailHeaderRow(
                                      label: l10n.mailToLabel,
                                      value: _message.toAddresses.join(', '),
                                    ),
                                    if (_message.ccAddresses.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      MailDetailHeaderRow(
                                        label: l10n.mailCcLabel,
                                        value: _message.ccAddresses.join(', '),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    MailDetailHeaderRow(
                                      label: l10n.mailDateLabel,
                                      value: dateFull,
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 16),

                            // 內文區
                            if (_isLoadingDetail)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child:
                                    Center(child: CircularProgressIndicator()),
                              )
                            else if (_loadError != null)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cs.errorContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _loadError!,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: cs.onErrorContainer,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    FilledButton.tonal(
                                      onPressed: _loadFullMessage,
                                      child: Text(l10n.commonRetry),
                                    ),
                                  ],
                                ),
                              )
                            else
                              SelectableText(
                                _message.textBody.isNotEmpty
                                    ? _message.textBody
                                    : _message.snippet,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 15,
                                  height: 1.65,
                                  color: cs.onSurface,
                                ),
                              ),
                          ],
                        ),
                      ),

                      // 附件區塊
                      if (_message.attachments.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '${l10n.mailAttachmentsLabel} (${_message.attachments.length})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._message.attachments.map(
                          (att) => MailAttachmentCard(
                            attachment: att,
                            downloadTooltip: l10n.mailDownloadAttachment,
                            onTap: () => _previewOrSaveAttachment(att),
                            onDownload: () => _saveAttachment(att),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),

          MailDetailBottomActionBar(
            onReply: () => _openCompose(MailComposeMode.reply),
            onReplyAll: () => _openCompose(MailComposeMode.replyAll),
            onForward: () => _openCompose(MailComposeMode.forward),
          ),
        ],
      );

    if (widget.embedded) {
      return contentBody;
    }

    return Scaffold(
      backgroundColor: cs.surfaceContainerLow,
      appBar: AppBar(
        leading: const AppBackButton(),
        backgroundColor: cs.surfaceContainerLow,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: actionButtons,
      ),
      body: contentBody,
    );
  }
}
