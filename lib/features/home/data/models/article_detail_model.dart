import 'package:freezed_annotation/freezed_annotation.dart';

part 'article_detail_model.freezed.dart';
part 'article_detail_model.g.dart';

Object? _readExcerpt(Map map, String key) => map['summary'] ?? map['excerpt'];
Object? _readContent(Map map, String key) => map['content'] ?? map['body'];
Object? _readImageUrl(Map map, String key) => map['thumbnail_url'] ?? map['thumbnail'] ?? map['image_url'] ?? map['hero_image'];
Object? _readAuthor(Map map, String key) => map['author'] is Map ? (map['author']['full_name'] ?? map['author']['name']) : map['author'];
Object? _readCategorySlug(Map map, String key) => map['category'] is Map ? map['category']['slug'] : map['category_slug'];
Object? _readTags(Map map, String key) {
  final tags = map['seo_tags'] ?? map['tags'];
  if (tags is List) {
    return tags.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
  }
  return [];
}
Object? _readReadTime(Map map, String key) => map['read_time_minutes'] ?? map['read_time'];
Object? _readSlug(Map map, String key) => map['slug'] ?? map['id']?.toString();

@freezed
abstract class ArticleDetailModel with _$ArticleDetailModel {
  const factory ArticleDetailModel({
    required String id,
    @JsonKey(readValue: _readSlug) required String slug,
    required String title,
    @JsonKey(readValue: _readExcerpt) String? summary,
    @JsonKey(readValue: _readContent) String? content,
    @JsonKey(readValue: _readImageUrl) String? thumbnailUrl,
    @JsonKey(readValue: _readAuthor) String? authorName,
    @JsonKey(name: 'source_name') String? sourceName,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
    @JsonKey(readValue: _readReadTime) int? readTimeMinutes,
    @JsonKey(name: 'is_bookmarked', defaultValue: false) required bool isBookmarked,
    @JsonKey(readValue: _readTags, defaultValue: []) required List<String> tags,
    @JsonKey(readValue: _readCategorySlug) String? categorySlug,
  }) = _ArticleDetailModel;

  factory ArticleDetailModel.fromJson(Map<String, dynamic> json) => _$ArticleDetailModelFromJson(json);
}
