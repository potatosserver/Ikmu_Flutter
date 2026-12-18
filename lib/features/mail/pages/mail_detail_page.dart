// 郵件閱讀詳情頁（支援 HTML 渲染、純文字切換、展開收件詳情、附件下載儲存與回覆／全部回覆／轉寄）

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/html_sanitizer.dart';
import '../../../shared/pages/in_app_webview_page.dart';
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

  Future<void> _restoreToInboxAndExit() async {
    await ref.read(mailProvider.notifier).restoreFromTrash(<int>[_message.uid]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).l10nUi_c1e4edea)),
    );
    Navigator.pop(context);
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
              child: Text(AppLocalizations.of(context).l10nUi_625fb26b),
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
      SnackBar(content: Text(isInTrash ? AppLocalizations.of(context).l10nUi_0acb6831 : l10n.mailDeleted)),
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
    final mailState = ref.watch(mailProvider);
    final isInTrash = mailState.isInTrash ||
        (mailState.trashMailboxPath != null &&
            _message.mailboxPath == mailState.trashMailboxPath);
    final hasHtml = _message.htmlBody != null && _message.htmlBody!.isNotEmpty;
    final dateFull = DateFormat('yyyy/MM/dd HH:mm').format(_message.date);

    return Scaffold(
      backgroundColor: cs.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLow,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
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
            tooltip: isInTrash ? AppLocalizations.of(context).l10nUi_25226fcd : l10n.mailDeleteAction,
            onPressed: () => _deleteAndExit(isInTrash: isInTrash),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: (!kIsWeb &&
                    hasHtml &&
                    !_forcePlainText &&
                    !_isLoadingDetail &&
                    _loadError == null)
                ? _MailUnifiedWebView(
                    key: ValueKey<String>(
                      'mail_full_${_message.uid}_${_message.htmlBody!.length}_${_message.attachments.length}',
                    ),
                    message: _message,
                    l10n: l10n,
                    avatarColor: _avatarColor(_message.fromAddress, cs),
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

/// 單一捲動軸整合式 Gmail 風格 HTML 郵件視圖：
/// 將主旨、寄件者標頭、HTML 內文與附件卡片整合於單一全高度 WebView 中，
/// 徹底消除雙重滾動軸與圖片載入時外層跳動問題。
class _MailUnifiedWebView extends StatefulWidget {
  const _MailUnifiedWebView({
    required this.message,
    required this.l10n,
    required this.avatarColor,
    required this.dateShort,
    required this.dateFull,
    required this.onToggleStar,
    required this.onTapAttachment,
    super.key,
  });

  final MailMessage message;
  final AppLocalizations l10n;
  final Color avatarColor;
  final String dateShort;
  final String dateFull;
  final Future<void> Function() onToggleStar;
  final Future<void> Function(MailAttachment attachment) onTapAttachment;

  @override
  State<_MailUnifiedWebView> createState() => _MailUnifiedWebViewState();
}

class _MailUnifiedWebViewState extends State<_MailUnifiedWebView> {
  late final WebViewController _controller;
  bool _isReady = false;
  late bool _isStarred;

  @override
  void initState() {
    super.initState();
    _isStarred = widget.message.isStarred;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF4F6FA))
      ..addJavaScriptChannel(
        'MailBridge',
        onMessageReceived: (JavaScriptMessage msg) async {
          final cmd = msg.message;
          if (cmd == 'star') {
            setState(() => _isStarred = !_isStarred);
            await widget.onToggleStar();
            if (mounted) {
              await _controller.runJavaScript(
                'window.__setStar && window.__setStar(${_isStarred ? 'true' : 'false'});',
              );
            }
          } else if (cmd.startsWith('att:')) {
            final idx = int.tryParse(cmd.substring(4));
            if (idx != null &&
                idx >= 0 &&
                idx < widget.message.attachments.length) {
              await widget.onTapAttachment(widget.message.attachments[idx]);
            }
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) async {
            await _wrapWideTables();
            if (mounted && !_isReady) {
              setState(() => _isReady = true);
            }
          },
          onNavigationRequest: (request) async {
            final url = request.url;
            if (url == 'about:blank' || url.startsWith('data:')) {
              return NavigationDecision.navigate;
            }
            final uri = Uri.tryParse(url);
            if (uri == null) return NavigationDecision.prevent;
            final scheme = uri.scheme.toLowerCase();
            if (scheme == 'http' || scheme == 'https') {
              if (mounted) {
                await InAppWebViewPage.open(
                  context,
                  url: url,
                  title: uri.host,
                );
              }
              return NavigationDecision.prevent;
            }
            if (scheme == 'mailto' || scheme == 'tel' || scheme == 'sms') {
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {}
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadHtmlString(_buildUnifiedDocument());

    // 防呆：即使外部圖片極慢，最多 1.6 秒後也顯示郵件文字內容
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && !_isReady) {
        setState(() => _isReady = true);
      }
    });
  }

  String _esc(String raw) => const HtmlEscape().convert(raw);

  String _colorHex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  String _buildUnifiedDocument() {
    final m = widget.message;
    final l10n = widget.l10n;
    final subject = _esc(m.subject.isEmpty ? l10n.mailNoSubject : m.subject);
    final sender = _esc(m.senderDisplay);
    final senderFull = _esc('${m.senderDisplay} <${m.fromAddress}>');
    final initial = _esc(m.senderInitial);
    final toStr = _esc(m.toAddresses.isEmpty ? '-' : m.toAddresses.join(', '));
    final ccStr = _esc(m.ccAddresses.join(', '));
    final avatarBg = _colorHex(widget.avatarColor);
    final dateShort = _esc(widget.dateShort);
    final dateFull = _esc(widget.dateFull);

    final sanitizedBody = HtmlSanitizer.sanitize(m.htmlBody ?? '');
    final random = Random.secure();
    final cspNonce = base64UrlEncode(
      List<int>.generate(16, (_) => random.nextInt(256)),
    ).replaceAll('=', '');

    final attBuffer = StringBuffer();
    if (m.attachments.isNotEmpty) {
      attBuffer.writeln(
        '<div class="att-section"><div class="att-title">${_esc(l10n.mailAttachmentsLabel)} (${m.attachments.length})</div>',
      );
      for (int i = 0; i < m.attachments.length; i++) {
        final att = m.attachments[i];
        attBuffer.writeln('''
          <button class="att-card" data-att-idx="$i">
            <div class="att-icon">📎</div>
            <div class="att-info">
              <div class="att-name">${_esc(att.fileName)}</div>
              <div class="att-size">${_esc(att.formattedSize)}</div>
            </div>
            <div class="att-dl">⬇</div>
          </button>
        ''');
      }
      attBuffer.writeln('</div>');
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=3.0">
  <meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src https: http: data: cid:; style-src 'unsafe-inline'; script-src 'nonce-$cspNonce';">
  <style>
    * { box-sizing: border-box; }
    html, body {
      margin: 0;
      padding: 0;
      background-color: #F4F6FA;
      color: #1F2937;
      font-family: -apple-system, BlinkMacSystemFont, "Roboto", "Noto Sans TC", sans-serif;
      -webkit-text-size-adjust: 100%;
    }
    .page-wrap {
      padding: 6px 14px 28px 14px;
    }
    .subject-row {
      display: flex;
      align-items: flex-start;
      gap: 8px;
      padding: 0 4px 12px 4px;
    }
    .subject-text {
      flex: 1;
      font-size: 20px;
      font-weight: 700;
      line-height: 1.35;
      color: #111827;
      word-break: break-word;
    }
    .star-btn {
      border: none;
      background: transparent;
      font-size: 24px;
      line-height: 1;
      padding: 4px;
      cursor: pointer;
      color: ${_isStarred ? '#F59E0B' : '#9CA3AF'};
    }
    .mail-card {
      background: #FFFFFF;
      border-radius: 20px;
      padding: 14px 16px 20px 16px;
      box-shadow: 0 1px 2px rgba(15, 23, 42, 0.04);
    }
    .sender-row {
      display: flex;
      align-items: center;
      gap: 12px;
      cursor: pointer;
    }
    .avatar {
      width: 40px;
      height: 40px;
      border-radius: 50%;
      background: $avatarBg;
      color: #FFFFFF;
      font-weight: 700;
      font-size: 16px;
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }
    .sender-meta {
      flex: 1;
      min-width: 0;
    }
    .sender-top {
      display: flex;
      align-items: baseline;
      justify-content: space-between;
      gap: 8px;
    }
    .sender-name {
      font-size: 14.5px;
      font-weight: 700;
      color: #111827;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .sender-date {
      font-size: 12px;
      color: #6B7280;
      flex-shrink: 0;
    }
    .sender-to {
      font-size: 12.5px;
      color: #6B7280;
      margin-top: 2px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .details-box {
      display: none;
      margin-top: 10px;
      padding: 10px 12px;
      background: #F8FAFC;
      border: 1px solid #E2E8F0;
      border-radius: 12px;
      font-size: 12.5px;
      line-height: 1.5;
      color: #374151;
    }
    .details-box.open { display: block; }
    .detail-row { display: flex; gap: 8px; margin-bottom: 4px; }
    .detail-label { color: #6B7280; min-width: 52px; flex-shrink: 0; }
    .detail-val { word-break: break-all; }
    .body-divider {
      height: 1px;
      background: #EEF2F7;
      margin: 14px 0;
    }
    .mail-body {
      font-size: 15px;
      line-height: 1.6;
      color: #1F2937;
      word-wrap: break-word;
      overflow-wrap: break-word;
    }
    .mail-body img {
      max-width: 100% !important;
      height: auto !important;
      display: inline-block;
    }
    .mail-body a {
      color: #1565C0;
      word-break: break-all;
    }
    .mail-body pre, .mail-body code {
      white-space: pre-wrap;
      word-break: break-word;
    }
    .ikmu-table-scroll {
      width: 100%;
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      margin: 8px 0;
    }
    .mail-body table {
      border-collapse: collapse;
      max-width: 100%;
    }
    .mail-body td, .mail-body th {
      word-break: break-word;
    }
    .att-section {
      margin-top: 18px;
      padding: 0 2px;
    }
    .att-title {
      font-size: 13.5px;
      font-weight: 700;
      color: #4B5563;
      margin-bottom: 10px;
    }
    .att-card {
      width: 100%;
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 12px 14px;
      margin-bottom: 8px;
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 14px;
      text-align: left;
      cursor: pointer;
    }
    .att-icon {
      width: 36px;
      height: 36px;
      border-radius: 10px;
      background: #EEF2FF;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 16px;
      flex-shrink: 0;
    }
    .att-info { flex: 1; min-width: 0; }
    .att-name {
      font-size: 13.5px;
      font-weight: 600;
      color: #111827;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .att-size { font-size: 12px; color: #6B7280; margin-top: 2px; }
    .att-dl { font-size: 16px; color: #6B7280; flex-shrink: 0; }
  </style>
</head>
<body>
  <div class="page-wrap">
    <div class="subject-row">
      <div class="subject-text">$subject</div>
      <button id="starBtn" class="star-btn">${_isStarred ? '★' : '☆'}</button>
    </div>
    <div class="mail-card">
      <div id="senderRow" class="sender-row">
        <div class="avatar">$initial</div>
        <div class="sender-meta">
          <div class="sender-top">
            <div class="sender-name">$sender</div>
            <div class="sender-date">$dateShort</div>
          </div>
          <div class="sender-to">${_esc(l10n.mailToLabel)} $toStr ▾</div>
        </div>
      </div>
      <div id="detailsBox" class="details-box">
        <div class="detail-row"><span class="detail-label">${_esc(l10n.mailFromLabel)}</span><span class="detail-val">$senderFull</span></div>
        <div class="detail-row"><span class="detail-label">${_esc(l10n.mailToLabel)}</span><span class="detail-val">$toStr</span></div>
        ${ccStr.isNotEmpty ? '<div class="detail-row"><span class="detail-label">${_esc(l10n.mailCcLabel)}</span><span class="detail-val">$ccStr</span></div>' : ''}
        <div class="detail-row"><span class="detail-label">${_esc(l10n.mailDateLabel)}</span><span class="detail-val">$dateFull</span></div>
      </div>
      <div class="body-divider"></div>
      <div id="ikmu-mail-root" class="mail-body">$sanitizedBody</div>
    </div>
    ${attBuffer.toString()}
  </div>
  <script nonce="$cspNonce">
    window.__setStar = function(starred) {
      var btn = document.getElementById('starBtn');
      if (!btn) return;
      btn.textContent = starred ? '★' : '☆';
      btn.style.color = starred ? '#F59E0B' : '#9CA3AF';
    };
    var starBtn = document.getElementById('starBtn');
    if (starBtn) {
      starBtn.addEventListener('click', function() {
        MailBridge.postMessage('star');
      });
    }
    var senderRow = document.getElementById('senderRow');
    if (senderRow) {
      senderRow.addEventListener('click', function() {
        var box = document.getElementById('detailsBox');
        if (box) box.classList.toggle('open');
      });
    }
    var attCards = document.querySelectorAll('.att-card[data-att-idx]');
    for (var i = 0; i < attCards.length; i++) {
      (function(card) {
        card.addEventListener('click', function() {
          var idx = card.getAttribute('data-att-idx');
          if (idx !== null) MailBridge.postMessage('att:' + idx);
        });
      })(attCards[i]);
    }
  </script>
</body>
</html>
''';
  }

  Future<void> _wrapWideTables() async {
    try {
      await _controller.runJavaScript('''
        (function() {
          var tables = document.querySelectorAll('#ikmu-mail-root table');
          for (var i = 0; i < tables.length; i++) {
            var t = tables[i];
            if (t.parentElement && t.parentElement.closest('table')) continue;
            if (t.parentElement && t.parentElement.classList.contains('ikmu-table-scroll')) continue;
            var wrap = document.createElement('div');
            wrap.className = 'ikmu-table-scroll';
            t.parentNode.insertBefore(wrap, t);
            wrap.appendChild(t);
          }
        })();
      ''');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedOpacity(
          opacity: _isReady ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 180),
          child: WebViewWidget(controller: _controller),
        ),
        if (!_isReady)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
