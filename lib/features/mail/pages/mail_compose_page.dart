// 撰寫／回覆／轉寄郵件頁面（支援多人收件者標籤、Cc/Bcc、附件選擇、草稿儲存與引用原信）

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';

class MailComposePage extends ConsumerStatefulWidget {
  const MailComposePage({
    super.key,
    this.mode = MailComposeMode.newMail,
    this.originalMessage,
  });

  final MailComposeMode mode;
  final MailMessage? originalMessage;

  @override
  ConsumerState<MailComposePage> createState() => _MailComposePageState();
}

class _MailComposePageState extends ConsumerState<MailComposePage> {
  final List<String> _toList = <String>[];
  final List<String> _ccList = <String>[];
  final List<String> _bccList = <String>[];
  final List<OutgoingAttachment> _attachments = <OutgoingAttachment>[];

  final TextEditingController _toInputCtrl = TextEditingController();
  final TextEditingController _ccInputCtrl = TextEditingController();
  final TextEditingController _bccInputCtrl = TextEditingController();
  final TextEditingController _subjectCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();

  bool _showCcBcc = false;
  bool _showQuoted = false;
  bool _isSending = false;
  String _quotedOriginal = '';

  @override
  void initState() {
    super.initState();
    _prefillFromOriginal();
  }

  void _prefillFromOriginal() {
    final orig = widget.originalMessage;
    if (orig == null) return;
    final myEmail = ref.read(mailProvider).config?.email.toLowerCase() ?? '';

    final formattedDate = DateFormat('yyyy/MM/dd HH:mm').format(orig.date);
    final origPlain = orig.textBody.isNotEmpty ? orig.textBody : orig.snippet;

    switch (widget.mode) {
      case MailComposeMode.reply:
        if (orig.fromAddress.isNotEmpty) {
          _toList.add(orig.fromAddress);
        }
        _subjectCtrl.text = orig.subject.toLowerCase().startsWith('re:')
            ? orig.subject
            : 'Re: ${orig.subject}';
        _quotedOriginal =
            '\n\n--- $formattedDate ${orig.senderDisplay} <${orig.fromAddress}> ---\n$origPlain';
        break;
      case MailComposeMode.replyAll:
        if (orig.fromAddress.isNotEmpty) {
          _toList.add(orig.fromAddress);
        }
        for (final addr in <String>[...orig.toAddresses, ...orig.ccAddresses]) {
          final lower = addr.trim().toLowerCase();
          if (lower.isNotEmpty &&
              lower != myEmail &&
              !_toList.any((e) => e.toLowerCase() == lower) &&
              !_ccList.any((e) => e.toLowerCase() == lower)) {
            _ccList.add(addr.trim());
          }
        }
        if (_ccList.isNotEmpty) _showCcBcc = true;
        _subjectCtrl.text = orig.subject.toLowerCase().startsWith('re:')
            ? orig.subject
            : 'Re: ${orig.subject}';
        _quotedOriginal =
            '\n\n--- $formattedDate ${orig.senderDisplay} <${orig.fromAddress}> ---\n$origPlain';
        break;
      case MailComposeMode.forward:
        _subjectCtrl.text = orig.subject.toLowerCase().startsWith('fwd:')
            ? orig.subject
            : 'Fwd: ${orig.subject}';
        _quotedOriginal =
            '\n\n---------- Forwarded message ----------\n'
            'From: ${orig.senderDisplay} <${orig.fromAddress}>\n'
            'Date: $formattedDate\n'
            'Subject: ${orig.subject}\n'
            'To: ${orig.toAddresses.join(', ')}\n\n'
            '$origPlain';
        _showQuoted = true;
        break;
      case MailComposeMode.editDraft:
        _toList.addAll(orig.toAddresses);
        _ccList.addAll(orig.ccAddresses);
        if (_ccList.isNotEmpty) _showCcBcc = true;
        _subjectCtrl.text = orig.subject;
        _bodyCtrl.text = origPlain;
        break;
      case MailComposeMode.newMail:
        break;
    }
  }

  @override
  void dispose() {
    _toInputCtrl.dispose();
    _ccInputCtrl.dispose();
    _bccInputCtrl.dispose();
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  bool get _hasDraftContent =>
      _toList.isNotEmpty ||
      _toInputCtrl.text.trim().isNotEmpty ||
      _subjectCtrl.text.trim().isNotEmpty ||
      _bodyCtrl.text.trim().isNotEmpty ||
      _attachments.isNotEmpty;

  void _commitRecipientInput(TextEditingController ctrl, List<String> target) {
    final raw = ctrl.text.trim();
    if (raw.isEmpty) return;
    final parts = raw.split(RegExp(r'[,;\s]+'));
    var added = false;
    for (final p in parts) {
      final email = p.trim();
      if (email.isNotEmpty &&
          !target.any((e) => e.toLowerCase() == email.toLowerCase())) {
        target.add(email);
        added = true;
      }
    }
    if (added) {
      ctrl.clear();
      setState(() {});
    }
  }

  Future<void> _pickAttachments() async {
    try {
      final files = await openFiles();
      if (files.isEmpty) return;
      for (final file in files) {
        final bytes = await file.readAsBytes();
        if (!mounted) return;
        setState(() {
          _attachments.add(
            OutgoingAttachment(
              fileName: file.name,
              bytes: bytes,
              mimeType: file.mimeType?.isNotEmpty == true
                  ? file.mimeType!
                  : _guessMimeType(file.name),
            ),
          );
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).l10nUi_a1ac2163(e))),
      );
    }
  }

  String _guessMimeType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.txt')) return 'text/plain';
    if (lower.endsWith('.zip')) return 'application/zip';
    if (lower.endsWith('.doc') || lower.endsWith('.docx')) {
      return 'application/msword';
    }
    return 'application/octet-stream';
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    _commitRecipientInput(_toInputCtrl, _toList);
    _commitRecipientInput(_ccInputCtrl, _ccList);
    _commitRecipientInput(_bccInputCtrl, _bccList);

    if (_toList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mailRecipientRequired)),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final fullBody = '${_bodyCtrl.text}$_quotedOriginal';
      await ref.read(mailProvider.notifier).sendEmail(
            to: _toList,
            cc: _ccList,
            bcc: _bccList,
            subject: _subjectCtrl.text.trim(),
            body: fullBody,
            attachments: _attachments,
            inReplyToMessageId: (widget.mode == MailComposeMode.reply ||
                    widget.mode == MailComposeMode.replyAll)
                ? widget.originalMessage?.messageId
                : null,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mailSentSuccess)),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.mailSendFailed}: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<bool> _handleClose() async {
    if (!_hasDraftContent || _isSending) return true;
    final l10n = AppLocalizations.of(context);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mailDiscardDraftTitle),
        content: Text(l10n.mailDiscardDraftBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: Text(
              l10n.mailDiscardAction,
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'save'),
            child: Text(l10n.mailSaveDraftAction),
          ),
        ],
      ),
    );

    if (action == 'discard') return true;
    if (action == 'save') {
      _commitRecipientInput(_toInputCtrl, _toList);
      _commitRecipientInput(_ccInputCtrl, _ccList);
      try {
        await ref.read(mailProvider.notifier).saveDraft(
              to: _toList,
              cc: _ccList,
              subject: _subjectCtrl.text.trim(),
              body: '${_bodyCtrl.text}$_quotedOriginal',
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.mailDraftSaved)),
          );
        }
      } catch (_) {}
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fromEmail = ref.watch(mailProvider).config?.email ?? '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _handleClose();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              final shouldPop = await _handleClose();
              if (shouldPop && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.attach_file_rounded),
              tooltip: l10n.mailAttachFile,
              onPressed: _isSending ? null : _pickAttachments,
            ),
            IconButton(
              tooltip: l10n.mailSendAction,
              onPressed: _isSending ? null : _send,
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.send_outlined, color: cs.primary),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // 寄件者
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      child: Text(
                        l10n.mailFromLabel,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        fromEmail,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: cs.outlineVariant.withValues(alpha: 0.45),
              ),

              // 收件者（含 Cc/Bcc 展開按鈕）
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
                child: _RecipientField(
                  label: l10n.mailToLabel,
                  recipients: _toList,
                  controller: _toInputCtrl,
                  onCommit: () => _commitRecipientInput(_toInputCtrl, _toList),
                  onRemove: (email) => setState(() => _toList.remove(email)),
                  trailing: IconButton(
                    icon: Icon(
                      _showCcBcc
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                    tooltip: 'Cc / Bcc',
                    onPressed: () => setState(() => _showCcBcc = !_showCcBcc),
                  ),
                ),
              ),
              Divider(
                height: 1,
                color: cs.outlineVariant.withValues(alpha: 0.45),
              ),

              if (_showCcBcc) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                  child: _RecipientField(
                    label: l10n.mailCcLabel,
                    recipients: _ccList,
                    controller: _ccInputCtrl,
                    onCommit: () =>
                        _commitRecipientInput(_ccInputCtrl, _ccList),
                    onRemove: (email) => setState(() => _ccList.remove(email)),
                  ),
                ),
                Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                  child: _RecipientField(
                    label: l10n.mailBccLabel,
                    recipients: _bccList,
                    controller: _bccInputCtrl,
                    onCommit: () =>
                        _commitRecipientInput(_bccInputCtrl, _bccList),
                    onRemove: (email) => setState(() => _bccList.remove(email)),
                  ),
                ),
                Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                ),
              ],

              // 主旨（純淨無底色無框線，完全對齊 Gmail 撰寫頁）
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: TextField(
                  controller: _subjectCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: l10n.mailSubjectHint,
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: cs.onSurface,
                  ),
                ),
              ),
              Divider(
                height: 1,
                color: cs.outlineVariant.withValues(alpha: 0.45),
              ),

              // 附件清單
              if (_attachments.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _attachments
                        .map(
                          (att) => InputChip(
                            avatar: Icon(
                              Icons.insert_drive_file_outlined,
                              size: 16,
                              color: cs.primary,
                            ),
                            label: Text(
                              '${att.fileName} (${att.formattedSize})',
                              overflow: TextOverflow.ellipsis,
                            ),
                            onDeleted: () =>
                                setState(() => _attachments.remove(att)),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                ),
              ],

              // 內文編輯區（純淨全寬無框線）
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: TextField(
                  controller: _bodyCtrl,
                  maxLines: null,
                  minLines: 14,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    hintText: l10n.mailBodyHint,
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    color: cs.onSurface,
                  ),
                ),
              ),

              // 引用原信折疊區塊
              if (_quotedOriginal.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ActionChip(
                        avatar: Icon(
                          _showQuoted
                              ? Icons.unfold_less_rounded
                              : Icons.more_horiz_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _showQuoted
                              ? l10n.mailHideQuoted
                              : l10n.mailShowQuoted,
                        ),
                        onPressed: () =>
                            setState(() => _showQuoted = !_showQuoted),
                      ),
                      if (_showQuoted)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border(
                              left: BorderSide(
                                color: cs.outlineVariant,
                                width: 3,
                              ),
                            ),
                          ),
                          child: SelectableText(
                            _quotedOriginal.trim(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipientField extends StatelessWidget {
  const _RecipientField({
    required this.label,
    required this.recipients,
    required this.controller,
    required this.onCommit,
    required this.onRemove,
    this.trailing,
  });

  final String label;
  final List<String> recipients;
  final TextEditingController controller;
  final VoidCallback onCommit;
  final ValueChanged<String> onRemove;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...recipients.map(
                (email) => InputChip(
                  label: Text(email, style: const TextStyle(fontSize: 13)),
                  visualDensity: VisualDensity.compact,
                  onDeleted: () => onRemove(email),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140),
                child: IntrinsicWidth(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: cs.onSurface,
                    ),
                    decoration: const InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                    onSubmitted: (_) => onCommit(),
                    onChanged: (v) {
                      if (v.endsWith(',') ||
                          v.endsWith(' ') ||
                          v.endsWith(';')) {
                        onCommit();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
