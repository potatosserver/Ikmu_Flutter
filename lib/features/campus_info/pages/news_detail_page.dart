// 最新消息詳情頁面（支援 HTML 內文渲染、收藏、外部開啟原文連結與附件點擊）

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/models/campus_info_models.dart';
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
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final item = _item;
    final isBookmarked =
        item != null && ref.watch(newsProvider).isBookmarked(item.id);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(isEn ? 'Announcement' : '公告詳情'),
        actions: [
          if (item != null)
            IconButton(
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? cs.primary : null,
              ),
              tooltip: isEn ? 'Save' : '收藏',
              onPressed: () =>
                  ref.read(newsProvider.notifier).toggleBookmark(item),
            ),
          if (item?.linkUrl?.isNotEmpty == true)
            IconButton(
              icon: const Icon(Icons.open_in_new_rounded),
              tooltip: isEn ? 'Open in browser' : '在瀏覽器開啟',
              onPressed: () => _openUrl(item!.linkUrl!),
            ),
        ],
      ),
      body: item == null && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : item == null
              ? Center(
                  child: Text(isEn ? 'Announcement not found' : '找不到此公告'),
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
                      HtmlWidget(
                        item.content!,
                        textStyle: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15.5,
                          height: 1.65,
                          color: cs.onSurface,
                        ),
                        onTapUrl: (url) async {
                          await _openUrl(url);
                          return true;
                        },
                      )
                    else if (item.summary != null && item.summary!.isNotEmpty)
                      SelectableText(
                        item.summary!,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
                      )
                    else
                      Text(
                        isEn
                            ? 'Please open the original link for full details.'
                            : '請點擊下方連結查看完整公告內容。',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    if (item.linkUrl?.isNotEmpty == true) ...[
                      const SizedBox(height: 24),
                      FilledButton.tonalIcon(
                        onPressed: () => _openUrl(item.linkUrl!),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(isEn ? 'View Original Post' : '開啟原始公告網頁'),
                      ),
                    ],
                    if (item.attachments.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        isEn ? 'Attachments' : '相關附件',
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
}
