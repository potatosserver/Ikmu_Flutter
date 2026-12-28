import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/html_sanitizer.dart';
import '../../../shared/pages/in_app_webview_page.dart';
import '../models/mail_models.dart';

/// 單一捲動軸整合式 Gmail 風格 HTML 郵件視圖：
/// 將主旨、寄件者標頭、HTML 內文與附件卡片整合於單一全高度 WebView 中，
/// 徹底消除雙重滾動軸與圖片載入時外層跳動問題。
class MailUnifiedWebView extends StatefulWidget {
  const MailUnifiedWebView({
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
  State<MailUnifiedWebView> createState() => _MailUnifiedWebViewState();
}

class _MailUnifiedWebViewState extends State<MailUnifiedWebView> {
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
        if (!_isReady) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
