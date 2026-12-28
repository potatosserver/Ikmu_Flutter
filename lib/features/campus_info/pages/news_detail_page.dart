// 最新消息詳情頁面（支援 HTML 內文渲染、收藏、外部開啟原文連結與附件點擊）

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/utils/html_sanitizer.dart';

import '../../../core/api/models/campus_info_models.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../providers/news_providers.dart';

class NewsDetailPage extends ConsumerStatefulWidget {
  const NewsDetailPage({
    super.key,
    required this.newsId,
    this.initialItem,
  });

  final String newsId;
  final NewsItem? initialItem;

  @override
  ConsumerState<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends ConsumerState<NewsDetailPage> {
  NewsItem? _item;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    final fetched = await ref
        .read(newsProvider.notifier)
        .fetchDetail(widget.newsId, fallback: widget.initialItem);
    if (!mounted) return;
    setState(() {
      _item = fetched ?? _item;
      _isLoading = false;
    });
  }

  Future<void> _openUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final item = _item;
    final isBookmarked =
        item != null && ref.watch(newsProvider).isBookmarked(item.id);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: const AppBackButton(),
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(AppLocalizations.of(context).l10nAuto_45c28f60),
        actions: [
          if (item != null)
            IconButton(
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? cs.primary : null,
              ),
              tooltip: AppLocalizations.of(context).l10nAuto_5a19c5d7,
              onPressed: () =>
                  ref.read(newsProvider.notifier).toggleBookmark(item),
            ),
          if (item?.linkUrl?.isNotEmpty == true)
            IconButton(
              icon: const Icon(Icons.open_in_new_rounded),
              tooltip: AppLocalizations.of(context).l10nAuto_7ae6e65b,
              onPressed: () => _openUrl(item!.linkUrl!),
            ),
        ],
      ),
      body: item == null && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : item == null
              ? Center(
                  child: Text(AppLocalizations.of(context).l10nAuto_b295a9dd),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (item.categoryName?.isNotEmpty == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.categoryName!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (item.publishDate.isNotEmpty)
                          Text(
                            item.publishDate,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        if (item.author?.isNotEmpty == true)
                          Text(
                            '· ${item.author!}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    const Divider(height: 28),
                    if (_isLoading && (item.content == null || item.content!.isEmpty))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (item.content != null && item.content!.trim().isNotEmpty)
                      if (kIsWeb)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SelectableText(
                            _htmlToReadableText(item.content!),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.7,
                              color: cs.onSurface,
                            ),
                          ),
                        )
                      else
                        _NewsHtmlBody(
                          html: item.content!,
                          textColor: cs.onSurface,
                          linkColor: cs.primary,
                          backgroundColor: cs.surfaceContainerLow,
                          onTapUrl: _openUrl,
                        )
                    else if (item.summary != null && item.summary!.isNotEmpty)
                      SelectableText(
                        item.summary!,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
                      )
                    else
                      Text(
                        AppLocalizations.of(context).l10nAuto_03d06583,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    if (item.linkUrl?.isNotEmpty == true) ...[
                      const SizedBox(height: 24),
                      FilledButton.tonalIcon(
                        onPressed: () => _openUrl(item.linkUrl!),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(AppLocalizations.of(context).l10nAuto_1c0f8442),
                      ),
                    ],
                    if (item.attachments.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        AppLocalizations.of(context).l10nAuto_1ee83c2c,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...item.attachments.map(
                        (att) => Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          color: cs.surfaceContainerLow,
                          child: ListTile(
                            leading: const Icon(Icons.attach_file_rounded),
                            title: Text(att.name),
                            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                            onTap: () => _openUrl(att.url),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
  String _htmlToReadableText(String rawHtml) {
    final sanitized = HtmlSanitizer.sanitize(rawHtml);
    final withBreaks = sanitized
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'</li\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return withBreaks
        .split('\n')
        .map((line) => line.trimRight())
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}

class _NewsHtmlBody extends StatefulWidget {
  const _NewsHtmlBody({
    required this.html,
    required this.textColor,
    required this.linkColor,
    required this.backgroundColor,
    required this.onTapUrl,
  });

  final String html;
  final Color textColor;
  final Color linkColor;
  final Color backgroundColor;
  final Future<void> Function(String url) onTapUrl;

  @override
  State<_NewsHtmlBody> createState() => _NewsHtmlBodyState();
}

class _NewsHtmlBodyState extends State<_NewsHtmlBody> {
  late final WebViewController _controller;
  double _height = 180;

  static String _toCssHex(Color c) {
    final argb = c.toARGB32();
    return '#${(argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0')}';
  }

  @override
  void initState() {
    super.initState();
    final bgHex = _toCssHex(widget.backgroundColor);
    final textHex = _toCssHex(widget.textColor);
    final linkHex = _toCssHex(widget.linkColor);

    final sanitizedHtml = HtmlSanitizer.sanitize(widget.html);

    final wrapped = '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src https: http: data:; style-src 'unsafe-inline';">
<style>
  html, body {
    margin: 0;
    padding: 0;
    background: $bgHex;
    color: $textHex;
    font-family: -apple-system, Roboto, "Noto Sans TC", sans-serif;
    font-size: 15.5px;
    line-height: 1.65;
    word-break: break-word;
    overflow-x: hidden;
  }
  a { color: $linkHex; text-decoration: underline; }
  img { max-width: 100% !important; height: auto !important; border-radius: 10px; }
  table { max-width: 100% !important; border-collapse: collapse; }
</style>
</head>
<body>$sanitizedHtml</body>
</html>
''';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(widget.backgroundColor)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (req) {
            final uri = Uri.tryParse(req.url);
            if (uri != null &&
                (uri.scheme == 'http' || uri.scheme == 'https')) {
              widget.onTapUrl(req.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (_) => _measureHeight(),
        ),
      )
      ..loadHtmlString(wrapped, baseUrl: 'https://www.kmu.edu.tw/');
  }

  Future<void> _measureHeight() async {
    try {
      final raw = await _controller.runJavaScriptReturningResult(
        'Math.max(document.body.scrollHeight, document.documentElement.scrollHeight)',
      );
      final parsed = double.tryParse(raw.toString());
      if (parsed != null && parsed > 40 && mounted) {
        setState(() => _height = parsed.clamp(80, 3200));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: WebViewWidget(controller: _controller),
    );
  }
}
