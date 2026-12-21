// 最新消息（校園公告 / 學務公告 / 教務公告 / 我的收藏）Riverpod 狀態管理

import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/models/campus_info_models.dart';
import '../../../core/auth/review_demo_account.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/providers.dart';

/// 官方 NewsActivity 分類代碼：1=校園公告, 2=學務公告, 4=教務公告
class NewsCategoryCode {
  static const String campus = '1';
  static const String studentAffairs = '2';
  static const String academicAffairs = '4';

  static const List<String> all = <String>[
    campus,
    studentAffairs,
    academicAffairs,
  ];
}

class NewsCategoryState {
  const NewsCategoryState({
    this.items = const <NewsItem>[],
    this.page = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<NewsItem> items;
  final int page;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;

  NewsCategoryState copyWith({
    List<NewsItem>? items,
    int? page,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    Object? error = _unset,
  }) {
    return NewsCategoryState(
      items: items ?? this.items,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  static const Object _unset = Object();
}

class NewsState {
  const NewsState({
    this.categories = const <String, NewsCategoryState>{},
    this.bookmarks = const <NewsItem>[],
    this.searchQuery = '',
  });

  final Map<String, NewsCategoryState> categories;
  final List<NewsItem> bookmarks;
  final String searchQuery;

  NewsCategoryState categoryState(String code) =>
      categories[code] ?? const NewsCategoryState();

  bool isBookmarked(String id) => bookmarks.any((e) => e.id == id);

  NewsState copyWith({
    Map<String, NewsCategoryState>? categories,
    List<NewsItem>? bookmarks,
    String? searchQuery,
  }) {
    return NewsState(
      categories: categories ?? this.categories,
      bookmarks: bookmarks ?? this.bookmarks,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final newsProvider = StateNotifierProvider<NewsNotifier, NewsState>((ref) {
  return NewsNotifier(ref);
});

class NewsNotifier extends StateNotifier<NewsState> {
  NewsNotifier(this._ref) : super(const NewsState()) {
    _loadBookmarks();
  }

  final Ref _ref;
  static const String _bookmarksPrefKey = 'kmu_news_bookmarks_v1';
  static const int _pageSize = 20;

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> _loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_bookmarksPrefKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .whereType<Map>()
            .map((e) => NewsItem.fromJson(Map<String, dynamic>.from(e)))
            .where((e) => e.id.isNotEmpty)
            .toList();
        state = state.copyWith(bookmarks: list);
      }
    } catch (e) {
      debugPrint('[NewsNotifier] 讀取收藏失敗: $e');
    }
  }

  Future<void> toggleBookmark(NewsItem item) async {
    final current = List<NewsItem>.from(state.bookmarks);
    final idx = current.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      current.removeAt(idx);
    } else {
      current.insert(0, item);
    }
    state = state.copyWith(bookmarks: current);
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        current
            .map(
              (e) => <String, dynamic>{
                'id': e.id,
                'title': e.title,
                'publish_date': e.publishDate,
                'summary': e.summary,
                'content': e.content,
                'category': e.category,
                'category_name': e.categoryName,
                'author': e.author,
                'source': e.source,
                'image_url': e.imageUrl,
                'link_url': e.linkUrl,
                'is_important': e.isImportant,
                'views': e.views,
              },
            )
            .toList(),
      );
      await prefs.setString(_bookmarksPrefKey, encoded);
    } catch (e) {
      debugPrint('[NewsNotifier] 儲存收藏失敗: $e');
    }
  }

  Future<void> loadCategory(
    String categoryCode, {
    bool forceRefresh = false,
  }) async {
    final existing = state.categoryState(categoryCode);
    if (!forceRefresh && existing.items.isNotEmpty && existing.error == null) {
      return;
    }

    final userId = _ref.read(currentUserIdProvider);
    if (ReviewDemoAccount.isDemoUser(userId)) {
      _updateCategory(
        categoryCode,
        NewsCategoryState(
          items: _demoNewsFor(categoryCode),
          page: 1,
          hasMore: false,
          isLoading: false,
        ),
      );
      return;
    }

    // 先讀取快取立即顯示（非強制重新整理時）
    final cacheKey = 'news_cat_$categoryCode';
    if (!forceRefresh && existing.items.isEmpty) {
      try {
        final cached = await _ref
            .read(cacheServiceProvider)
            .getAsync<List<dynamic>>(
              CacheBoxes.campusInfo,
              cacheKey,
              fromJson: (v) => v is List ? List<dynamic>.from(v) : <dynamic>[],
            );
        if (cached != null && cached.isNotEmpty) {
          final parsed = cached
              .whereType<Map>()
              .map((e) => NewsItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          if (parsed.isNotEmpty) {
            _updateCategory(
              categoryCode,
              existing.copyWith(items: parsed, isLoading: true, error: null),
            );
          }
        }
      } catch (_) {}
    }

    _updateCategory(
      categoryCode,
      state.categoryState(categoryCode).copyWith(isLoading: true, error: null),
    );

    try {
      final res = await _ref.read(endpointsProvider).campusInfo.getNewsList(
            category: categoryCode,
            page: 1,
            pageSize: _pageSize,
          );
      if (res != null && res.success && res.data != null) {
        final rawItems = _extractRawList(res.data!);
        final parsed = rawItems
            .map((e) => _parseWithCategoryFallback(e, categoryCode))
            .where((e) => e.title.isNotEmpty)
            .toList();
        _updateCategory(
          categoryCode,
          NewsCategoryState(
            items: parsed,
            page: 1,
            isLoading: false,
            hasMore: parsed.length >= _pageSize,
          ),
        );
        try {
          await _ref.read(cacheServiceProvider).set<List<dynamic>>(
                CacheBoxes.campusInfo,
                cacheKey,
                rawItems,
                fromJson: (v) =>
                    v is List ? List<dynamic>.from(v) : <dynamic>[],
                ttl: CacheTTL.generic,
              );
        } catch (_) {}
      } else {
        _updateCategory(
          categoryCode,
          state.categoryState(categoryCode).copyWith(
                isLoading: false,
                error: res?.message ?? '無法取得最新消息',
              ),
        );
      }
    } catch (e) {
      _updateCategory(
        categoryCode,
        state.categoryState(categoryCode).copyWith(
              isLoading: false,
              error: e.toString().replaceFirst('Exception: ', ''),
            ),
      );
    }
  }

  Future<void> loadMore(String categoryCode) async {
    final current = state.categoryState(categoryCode);
    if (current.isLoading || current.isLoadingMore || !current.hasMore) return;

    final userId = _ref.read(currentUserIdProvider);
    if (ReviewDemoAccount.isDemoUser(userId)) return;

    final nextPage = current.page + 1;
    _updateCategory(categoryCode, current.copyWith(isLoadingMore: true));

    try {
      final res = await _ref.read(endpointsProvider).campusInfo.getNewsList(
            category: categoryCode,
            page: nextPage,
            pageSize: _pageSize,
          );
      if (res != null && res.success && res.data != null) {
        final rawItems = _extractRawList(res.data!);
        final fetched = rawItems
            .map((e) => _parseWithCategoryFallback(e, categoryCode))
            .where((e) => e.title.isNotEmpty)
            .toList();
        final existingIds = current.items.map((e) => e.id).toSet();
        final merged = <NewsItem>[
          ...current.items,
          ...fetched.where((e) => !existingIds.contains(e.id)),
        ];
        _updateCategory(
          categoryCode,
          current.copyWith(
            items: merged,
            page: nextPage,
            isLoadingMore: false,
            hasMore: fetched.length >= _pageSize,
          ),
        );
      } else {
        _updateCategory(
          categoryCode,
          current.copyWith(isLoadingMore: false, hasMore: false),
        );
      }
    } catch (_) {
      _updateCategory(categoryCode, current.copyWith(isLoadingMore: false));
    }
  }

  Future<NewsItem?> fetchDetail(String newsId, {NewsItem? fallback}) async {
    final userId = _ref.read(currentUserIdProvider);
    if (ReviewDemoAccount.isDemoUser(userId)) {
      return fallback ??
          _demoNewsFor(NewsCategoryCode.campus).firstWhere(
            (e) => e.id == newsId,
            orElse: () => _demoNewsFor(NewsCategoryCode.campus).first,
          );
    }
    try {
      final res = await _ref
          .read(endpointsProvider)
          .campusInfo
          .getNewsDetail(newsId: newsId);
      if (res != null && res.success && res.data != null) {
        final parsed = NewsItem.fromJson(res.data!);
        return parsed.copyWith(
          id: parsed.id.isNotEmpty ? parsed.id : newsId,
          title: parsed.title.isNotEmpty
              ? parsed.title
              : (fallback?.title ?? ''),
          publishDate: parsed.publishDate.isNotEmpty
              ? parsed.publishDate
              : (fallback?.publishDate ?? ''),
          categoryName: parsed.categoryName ?? fallback?.categoryName,
          linkUrl: parsed.linkUrl ?? fallback?.linkUrl,
        );
      }
    } catch (e) {
      debugPrint('[NewsNotifier] 取得詳情失敗: $e');
    }
    return fallback;
  }

  void _updateCategory(String code, NewsCategoryState next) {
    final updated = Map<String, NewsCategoryState>.from(state.categories);
    updated[code] = next;
    state = state.copyWith(categories: updated);
  }

  List<Map<String, dynamic>> _extractRawList(Map<String, dynamic> data) {
    final dynamic raw = data['items'] ?? data['list'] ?? data['news'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  NewsItem _parseWithCategoryFallback(
    Map<String, dynamic> json,
    String categoryCode,
  ) {
    final item = NewsItem.fromJson(json);
    if (item.categoryName != null && item.categoryName!.isNotEmpty) {
      return item;
    }
    final fallbackName = switch (categoryCode) {
      NewsCategoryCode.studentAffairs => '學務公告',
      NewsCategoryCode.academicAffairs => '教務公告',
      _ => '校園公告',
    };
    return item.copyWith(category: categoryCode, categoryName: fallbackName);
  }

  List<NewsItem> _demoNewsFor(String code) {
    switch (code) {
      case NewsCategoryCode.studentAffairs:
        return const <NewsItem>[
          NewsItem(
            id: 'demo_sa_1',
            title: '【最新公告】宿舍創新館(B館)公共空間使用規則',
            publishDate: '2026-12-01',
            category: '2',
            categoryName: '學務公告',
            author: '學務處住宿輔導組',
            content:
                '<p>為維護住宿生公共空間使用品質，請同學遵守創新館(B館)自習區與交誼廳開放時間與清潔規範。</p>',
          ),
          NewsItem(
            id: 'demo_sa_2',
            title: '115 學年度獎助學金申請時程公告',
            publishDate: '2026-11-28',
            category: '2',
            categoryName: '學務公告',
            author: '學務處生活輔導組',
            content: '<p>本學期校內外獎助學金已開放線上申請，請於截止日前備齊相關證明文件送交學務處。</p>',
          ),
        ];
      case NewsCategoryCode.academicAffairs:
        return const <NewsItem>[
          NewsItem(
            id: 'demo_aa_1',
            title: '【教務公告】本學期期中考試週與停修申請時程提醒',
            publishDate: '2026-12-02',
            category: '4',
            categoryName: '教務公告',
            author: '教務處課務組',
            content: '<p>提醒各位同學於規定期間內完成期中停修線上申請，逾期恕不受理。</p>',
          ),
        ];
      default:
        return const <NewsItem>[
          NewsItem(
            id: 'demo_c_1',
            title: '【學術講座】美國杜克大學醫學院林慧觀院士蒞校演講',
            publishDate: '2026-12-02',
            category: '1',
            categoryName: '校園公告',
            author: '研究發展處',
            content:
                '<p>誠摯邀請全校師生參加本次學術專題講座，講題涵蓋精準醫學與癌症轉譯研究最新進展。</p>',
            linkUrl: 'https://www.kmu.edu.tw',
          ),
          NewsItem(
            id: 'demo_c_2',
            title: '【最新公告】圖書館期中考週延長開館與席位管控規則說明',
            publishDate: '2026-12-01',
            category: '1',
            categoryName: '校園公告',
            author: '圖書資訊處',
            content: '<p>因應期中考週，本館自習室延長開放至晚間 23:00，請善用線上席位預約系統。</p>',
          ),
        ];
    }
  }
}
