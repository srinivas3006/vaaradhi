import 'package:flutter/foundation.dart';

class Article {
  final String id;
  final String slug;
  final String title;
  final String? excerpt;
  final String? content;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String? categoryId;
  final String? categoryName;
  final int likesCount;
  final int dislikesCount;
  final int commentsCount;
  final String? userReaction;

  // Expanded fields from backend API (articles.md)
  final bool isFeatured;
  final bool isBreaking;
  final bool isBookmarked;
  final bool isRegional;
  final int readTimeMinutes;
  final int viewCount;
  final List<String> locationTags;
  final String? village;
  final String? subdistrict;
  final String? district;
  final String? city;
  final String? state;
  final String? authorName;
  final String? sourceName;
  final String? sourceUrl;
  final String? sourceLogoUrl;
  final String? ttsUrl;
  final String? seoTitle;
  final String? seoDescription;
  final List<String> seoTags;

  Article({
    required this.id,
    required this.slug,
    required this.title,
    this.excerpt,
    this.content,
    this.imageUrl,
    this.publishedAt,
    this.categoryId,
    this.categoryName,
    this.likesCount = 0,
    this.dislikesCount = 0,
    this.commentsCount = 0,
    this.userReaction,
    this.isFeatured = false,
    this.isBreaking = false,
    this.isBookmarked = false,
    this.isRegional = false,
    this.readTimeMinutes = 1,
    this.viewCount = 0,
    this.locationTags = const [],
    this.village,
    this.subdistrict,
    this.district,
    this.city,
    this.state,
    this.authorName,
    this.sourceName,
    this.sourceUrl,
    this.sourceLogoUrl,
    this.ttsUrl,
    this.seoTitle,
    this.seoDescription,
    this.seoTags = const [],
  });

  Article copyWith({
    String? id,
    String? slug,
    String? title,
    String? excerpt,
    String? content,
    String? imageUrl,
    DateTime? publishedAt,
    String? categoryId,
    String? categoryName,
    int? likesCount,
    int? dislikesCount,
    int? commentsCount,
    String? userReaction,
    bool? isFeatured,
    bool? isBreaking,
    bool? isBookmarked,
    bool? isRegional,
    int? readTimeMinutes,
    int? viewCount,
    List<String>? locationTags,
    String? village,
    String? subdistrict,
    String? district,
    String? city,
    String? state,
    String? authorName,
    String? sourceName,
    String? sourceUrl,
    String? sourceLogoUrl,
    String? ttsUrl,
    String? seoTitle,
    String? seoDescription,
    List<String>? seoTags,
  }) {
    return Article(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      likesCount: likesCount ?? this.likesCount,
      dislikesCount: dislikesCount ?? this.dislikesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      userReaction: userReaction != null ? (userReaction.isEmpty ? null : userReaction) : this.userReaction,
      isFeatured: isFeatured ?? this.isFeatured,
      isBreaking: isBreaking ?? this.isBreaking,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isRegional: isRegional ?? this.isRegional,
      readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
      viewCount: viewCount ?? this.viewCount,
      locationTags: locationTags ?? this.locationTags,
      village: village ?? this.village,
      subdistrict: subdistrict ?? this.subdistrict,
      district: district ?? this.district,
      city: city ?? this.city,
      state: state ?? this.state,
      authorName: authorName ?? this.authorName,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceLogoUrl: sourceLogoUrl ?? this.sourceLogoUrl,
      ttsUrl: ttsUrl ?? this.ttsUrl,
      seoTitle: seoTitle ?? this.seoTitle,
      seoDescription: seoDescription ?? this.seoDescription,
      seoTags: seoTags ?? this.seoTags,
    );
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    final map = json;
    final category = map['category'] is Map ? Map<String, dynamic>.from(map['category']) : <String, dynamic>{};

    try {
      final rawImage = map['image_url'] ?? map['thumbnail_url'] ?? map['hero_image'] ?? map['thumbnail'];
      final imageUrl = rawImage is String ? rawImage : (rawImage?.toString());

      List<String> parseStringList(dynamic val) {
        if (val is List) {
          return val.map((e) => e.toString()).toList();
        }
        return const [];
      }

      int parseInt(dynamic v, [int fallback = 0]) {
        if (v == null) return fallback;
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? fallback;
        return fallback;
      }

      bool parseBool(dynamic v, [bool fallback = false]) {
        if (v == null) return fallback;
        if (v is bool) return v;
        if (v is String) return v.toLowerCase() == 'true' || v == '1';
        if (v is int) return v == 1;
        return fallback;
      }

      return Article(
        id: map['id']?.toString() ?? '',
        slug: map['slug']?.toString() ?? map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        excerpt: map['excerpt']?.toString() ?? map['summary']?.toString() ?? map['description']?.toString(),
        content: map['content']?.toString(),
        imageUrl: imageUrl,
        publishedAt: map['published_at'] != null ? DateTime.tryParse(map['published_at'].toString()) : null,
        categoryId: map['category_id'] != null ? map['category_id'].toString() : (category['id']?.toString()),
        categoryName: map['category_name']?.toString() ?? category['display_name']?.toString() ?? category['name']?.toString(),
        likesCount: parseInt(map['likes_count']),
        dislikesCount: parseInt(map['dislikes_count']),
        commentsCount: parseInt(map['comments_count']),
        userReaction: map['user_reaction']?.toString(),
        isFeatured: parseBool(map['is_featured']),
        isBreaking: parseBool(map['is_breaking']),
        isBookmarked: parseBool(map['is_bookmarked']),
        isRegional: parseBool(map['is_regional']),
        readTimeMinutes: parseInt(map['read_time_minutes'], 1),
        viewCount: parseInt(map['view_count']),
        locationTags: parseStringList(map['location_tags']),
        village: map['village']?.toString(),
        subdistrict: map['subdistrict']?.toString(),
        district: map['district']?.toString(),
        city: map['city']?.toString(),
        state: map['state']?.toString(),
        authorName: map['author_name']?.toString(),
        sourceName: map['source_name']?.toString(),
        sourceUrl: map['source_url']?.toString(),
        sourceLogoUrl: map['source_logo_url']?.toString(),
        ttsUrl: map['tts_url']?.toString(),
        seoTitle: map['seo_title']?.toString(),
        seoDescription: map['seo_description']?.toString(),
        seoTags: parseStringList(map['seo_tags']),
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[Article.fromJson] parse error: $e');
        debugPrint(st.toString());
        debugPrint('payload: ${json.toString()}');
      }
      return Article(id: '', slug: '', title: '');
    }
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String? slug;
  final String? iconUrl;
  final String? colorHex;
  final int sortOrder;

  CategoryModel({
    required this.id, 
    required this.name, 
    this.slug,
    this.iconUrl,
    this.colorHex,
    this.sortOrder = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final map = json;
    try {
      return CategoryModel(
        id: map['id']?.toString() ?? '',
        name: map['display_name']?.toString() ?? map['name']?.toString() ?? map['title']?.toString() ?? '',
        slug: map['slug']?.toString(),
        iconUrl: map['icon_url']?.toString(),
        colorHex: map['color_hex']?.toString(),
        sortOrder: map['sort_order'] is int ? map['sort_order'] as int : int.tryParse(map['sort_order']?.toString() ?? '0') ?? 0,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[CategoryModel.fromJson] parse error: $e');
        debugPrint(st.toString());
        debugPrint('payload: ${map.toString()}');
      }
      return CategoryModel(id: '', name: '');
    }
  }
}

class PaginatedArticles {
  final List<Article> results;
  final int page;
  final int pageSize;
  final int? total;
  final String? nextCursor;
  final String? previousCursor;

  PaginatedArticles({
    required this.results,
    required this.page,
    required this.pageSize,
    this.total,
    this.nextCursor,
    this.previousCursor,
  });

  factory PaginatedArticles.fromJson(Map<String, dynamic> json) {
    final map = json;
    dynamic data = map['data'] ?? map;
    final metaMap = map['meta'] is Map ? Map<String, dynamic>.from(map['meta']) : <String, dynamic>{};

    try {
      // If data is a top-level list
      if (data is List) {
        final List<Article> items = List<dynamic>.from(data).map((e) {
          if (e is Map) return Article.fromJson(Map<String, dynamic>.from(e));
          return Article.fromJson(<String, dynamic>{});
        }).toList();
        return PaginatedArticles(
          results: items,
          page: 1,
          pageSize: items.length,
          total: metaMap['count'] != null ? int.tryParse(metaMap['count'].toString()) : items.length,
          nextCursor: metaMap['next']?.toString(),
          previousCursor: metaMap['previous']?.toString(),
        );
      }

      // data expected to be Map
      final Map<String, dynamic> dataMap = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      final resultsRaw = dataMap['results'] ?? dataMap['items'] ?? dataMap['articles'] ?? dataMap['data'] ?? [];
      final List<Article> items = (resultsRaw is List)
        ? List<dynamic>.from(resultsRaw).map((e) => e is Map ? Article.fromJson(Map<String, dynamic>.from(e)) : Article.fromJson(<String, dynamic>{})).toList()
        : <Article>[];

      int parseInt(dynamic v) {
        if (v == null) return 0;
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 0;
        return 0;
      }

      final page = parseInt(dataMap['page'] ?? dataMap['current_page'] ?? 1);
      final pageSize = parseInt(dataMap['page_size'] ?? dataMap['per_page'] ?? items.length);
      final total = metaMap['count'] != null ? parseInt(metaMap['count']) : (dataMap['total'] != null ? parseInt(dataMap['total']) : null);
      final nextCursor = metaMap['next']?.toString() ?? dataMap['next']?.toString();
      final previousCursor = metaMap['previous']?.toString() ?? dataMap['previous']?.toString();

      return PaginatedArticles(
        results: items,
        page: page,
        pageSize: pageSize,
        total: total,
        nextCursor: nextCursor,
        previousCursor: previousCursor,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[PaginatedArticles.fromJson] parse error: $e');
        debugPrint(st.toString());
        debugPrint('payload: ${json.toString()}');
      }
      return PaginatedArticles(results: [], page: 1, pageSize: 0);
    }
  }
}

