// 最新消息頁面（對齊官方四分頁：校園公告 / 學務公告 / 教務公告 / 我的收藏，採 Material 3 設計）

import 'package:flutter/material.dart';
import '../../../shared/widgets/app_back_button.dart';
import 'news_detail_page.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core.dart';
import '../../../shared/widgets/offline_locked_view.dart';
import '../../../shared/widgets/m3_expressive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../providers/news_providers.dart';

class NewsPage extends ConsumerStatefulWidget {
  const NewsPage({super.key});

  @override
  ConsumerState<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends ConsumerState<NewsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isSearching = false;

  static const List<String?> _tabCategoryCodes = <String?>[
    NewsCategoryCode.campus,
    NewsCategoryCode.studentAffairs,
    NewsCategoryCode.academicAffairs,
    null, // 我的收藏
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(newsProvider.notifier).loadCategory(NewsCategoryCode.campus);
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final code = _tabCategoryCodes[_tabController.index];
    if (code != null) {
      ref.read(newsProvider.notifier).loadCategory(code);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _localizedCategoryLabel(String? raw, bool isEn) {
    if (!isEn) return raw ?? '校園公告';
    if (raw == '學務公告') return 'Student Affairs';
    if (raw == '教務公告') return 'Academic Affairs';
    return 'Campus';
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final newsState = ref.watch(newsProvider);
    final notifier = ref.read(newsProvider.notifier);

    if (ref.watch(isOfflineBypassProvider)) {
      return Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          leading: const AppBackButton(),
          backgroundColor: cs.surface,
          elevation: 0,
          title: Text(AppLocalizations.of(context).homeActionNews),
        ),
        body: OfflineLockedView(
          featureName: AppLocalizations.of(context).homeActionNews,
        ),
      );
    }

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: const AppBackButton(),
        backgroundColor: cs.surface,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: notifier.setSearchQuery,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).l10nAuto_a7d60b55,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              )
            : Text(AppLocalizations.of(context).homeActionNews),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchCtrl.clear();
                  notifier.setSearchQuery('');
                }
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: AnimatedBuilder(
              animation: _tabController.animation ?? _tabController,
              builder: (context, _) {
                final activeIndex =
                    (_tabController.animation?.value ?? _tabController.index.toDouble())
                        .round()
                        .clamp(0, 3);
                return M3ConnectedButtonGroup<int>(
                  items: [
                    M3ConnectedButtonItem<int>(
                      value: 0,
                      label: AppLocalizations.of(context).l10nAuto_7020ab31,
                    ),
                    M3ConnectedButtonItem<int>(
                      value: 1,
                      label: AppLocalizations.of(context).l10nAuto_6fd085dc,
                    ),
                    M3ConnectedButtonItem<int>(
                      value: 2,
                      label: AppLocalizations.of(context).l10nAuto_c1940568,
                    ),
                    M3ConnectedButtonItem<int>(
                      value: 3,
                      label: AppLocalizations.of(context).l10nAuto_34741383,
                    ),
                  ],
                  selectedValue: activeIndex,
                  onSelected: (index) => _tabController.animateTo(index),
                );
              },
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: <Widget>[
          _CategoryNewsList(
            categoryCode: NewsCategoryCode.campus,
            isEn: isEn,
            localizedCategoryLabel: _localizedCategoryLabel,
          ),
          _CategoryNewsList(
            categoryCode: NewsCategoryCode.studentAffairs,
            isEn: isEn,
            localizedCategoryLabel: _localizedCategoryLabel,
          ),
          _CategoryNewsList(
            categoryCode: NewsCategoryCode.academicAffairs,
            isEn: isEn,
            localizedCategoryLabel: _localizedCategoryLabel,
          ),
          _BookmarksList(
            items: newsState.bookmarks,
            query: newsState.searchQuery,
            isEn: isEn,
            localizedCategoryLabel: _localizedCategoryLabel,
          ),
        ],
      ),
    );
  }
}

class _CategoryNewsList extends ConsumerWidget {
  const _CategoryNewsList({
    required this.categoryCode,
    required this.isEn,
    required this.localizedCategoryLabel,
  });

  final String categoryCode;
  final bool isEn;
  final String Function(String? raw, bool isEn) localizedCategoryLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsState = ref.watch(newsProvider);
    final catState = newsState.categoryState(categoryCode);
    final notifier = ref.read(newsProvider.notifier);
    final cs = Theme.of(context).colorScheme;
    final query = newsState.searchQuery.trim().toLowerCase();

    final filtered = query.isEmpty
        ? catState.items
        : catState.items
            .where((e) => e.title.toLowerCase().contains(query))
            .toList();

    if ((catState.isLoading || (catState.page == 0 && catState.error == null)) &&
        catState.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (catState.error != null && catState.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 52, color: cs.error),
              const SizedBox(height: 12),
              Text(
                catState.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    notifier.loadCategory(categoryCode, forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: () =>
            notifier.loadCategory(categoryCode, forceRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            Center(
              child: Text(
                AppLocalizations.of(context).l10nAuto_3d3798de,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => notifier.loadCategory(categoryCode, forceRefresh: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 240) {
            notifier.loadMore(categoryCode);
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: filtered.length + (catState.hasMore && query.isEmpty ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index >= filtered.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: catState.isLoadingMore
                      ? const CircularProgressIndicator(strokeWidth: 2.5)
                      : TextButton(
                          onPressed: () => notifier.loadMore(categoryCode),
                          child: Text(AppLocalizations.of(context).l10nAuto_ee760d5d),
                        ),
                ),
              );
            }
            final item = filtered[index];
            return _NewsCard(
              item: item,
              isBookmarked: newsState.isBookmarked(item.id),
              categoryLabel: localizedCategoryLabel(item.categoryName, isEn),
              onBookmarkTap: () => notifier.toggleBookmark(item),
              onTap: () => Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute<void>(
                  builder: (_) => NewsDetailPage(
                    newsId: item.id,
                    initialItem: item,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BookmarksList extends ConsumerWidget {
  const _BookmarksList({
    required this.items,
    required this.query,
    required this.isEn,
    required this.localizedCategoryLabel,
  });

  final List<NewsItem> items;
  final String query;
  final bool isEn;
  final String Function(String? raw, bool isEn) localizedCategoryLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(newsProvider.notifier);
    final cs = Theme.of(context).colorScheme;
    final q = query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? items
        : items.where((e) => e.title.toLowerCase().contains(q)).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 56,
              color: cs.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).l10nAuto_42514d05,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return _NewsCard(
          item: item,
          isBookmarked: true,
          categoryLabel: localizedCategoryLabel(item.categoryName, isEn),
          onBookmarkTap: () => notifier.toggleBookmark(item),
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => NewsDetailPage(
                newsId: item.id,
                initialItem: item,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({
    required this.item,
    required this.isBookmarked,
    required this.categoryLabel,
    required this.onBookmarkTap,
    required this.onTap,
  });

  final NewsItem item;
  final bool isBookmarked;
  final String categoryLabel;
  final VoidCallback onBookmarkTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            categoryLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.publishDate,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? cs.primary : cs.onSurfaceVariant,
                ),
                onPressed: onBookmarkTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
