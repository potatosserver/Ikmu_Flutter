// 郵件閱讀詳情頁（支援 HTML 渲染、純文字切換、展開收件詳情、附件下載儲存與回覆／全部回覆／轉寄）

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';
import 'mail_compose_page.dart';

class MailDetailPage extends ConsumerStatefulWidget {
  const MailDetailPage({super.key, required this.initialMessage});

  final MailMessage initialMessage;

  @override
  ConsumerState<MailDetailPage> createState() => _MailDetailPageState();
}

class _MailDetailPageState extends ConsumerState<MailDetailPage> {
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
    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteAndExit() async {
    await ref.read(mailProvider.notifier).deleteMessages(<int>[_message.uid]);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.mailDeleted)),
    );
    Navigator.pop(context);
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
    try {
      Directory dir;
      if (Platform.isAndroid) {
        final ext = await getExternalStorageDirectory();
        dir = ext ?? await getApplicationDocumentsDirectory();
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
      final safeName = attachment.fileName.replaceAll(RegExp(r'[/\\]'), '_');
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
    final lower = attachment.fileName.toLowerCase();
    final isImage = lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif') ||
        attachment.mimeType.startsWith('image/');
    if (isImage) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasHtml = _message.htmlBody != null && _message.htmlBody!.isNotEmpty;
    final dateFull = DateFormat('yyyy/MM/dd HH:mm').format(_message.date);

    return Scaffold(
      backgroundColor: cs.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLow,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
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
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: l10n.mailDeleteAction,
            onPressed: _deleteAndExit,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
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
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor:
                                    _avatarColor(_message.fromAddress, cs),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _message.senderDisplay,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleSmall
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
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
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
                            border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Column(
                            children: [
                              _DetailHeaderRow(
                                label: l10n.mailFromLabel,
                                value:
                                    '${_message.senderDisplay} <${_message.fromAddress}>',
                              ),
                              const SizedBox(height: 6),
                              _DetailHeaderRow(
                                label: l10n.mailToLabel,
                                value: _message.toAddresses.join(', '),
                              ),
                              if (_message.ccAddresses.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _DetailHeaderRow(
                                  label: l10n.mailCcLabel,
                                  value: _message.ccAddresses.join(', '),
                                ),
                              ],
                              const SizedBox(height: 6),
                              _DetailHeaderRow(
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
                          child: Center(child: CircularProgressIndicator()),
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
                                style: theme.textTheme.bodyMedium?.copyWith(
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
                      else if (hasHtml && !_forcePlainText)
                        HtmlWidget(
                          _message.htmlBody!,
                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            height: 1.6,
                            color: cs.onSurface,
                          ),
                          onTapUrl: (url) async {
                            final uri = Uri.tryParse(url);
                            if (uri != null) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                            return true;
                          },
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
                    (att) => Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      color: cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: cs.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.attach_file_rounded,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          att.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: att.formattedSize.isNotEmpty
                            ? Text(att.formattedSize)
                            : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.download_rounded),
                          tooltip: l10n.mailDownloadAttachment,
                          onPressed: () => _saveAttachment(att),
                        ),
                        onTap: () => _previewOrSaveAttachment(att),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Gmail 風格底部動作列：圓形回覆鈕 + 單行膠囊「全部回覆」+ 單行膠囊「轉寄」（等高不換行）
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: FilledButton.tonal(
                      onPressed: () => _openCompose(MailComposeMode.reply),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: Tooltip(
                        message: l10n.mailReplyAction,
                        child: const Icon(Icons.reply_rounded, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _openCompose(MailComposeMode.replyAll),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.reply_all_rounded, size: 18),
                        label: Text(
                          l10n.mailReplyAllAction,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _openCompose(MailComposeMode.forward),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.forward_rounded, size: 18),
                        label: Text(
                          l10n.mailForwardAction,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHeaderRow extends StatelessWidget {
  const _DetailHeaderRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value.isEmpty ? '-' : value,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface),
          ),
        ),
      ],
    );
  }
}
