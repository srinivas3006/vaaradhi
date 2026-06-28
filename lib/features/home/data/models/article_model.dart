import 'package:freezed_annotation/freezed_annotation.dart';
import 'category_model.dart';

part 'article_model.freezed.dart';
part 'article_model.g.dart';

Object? _readExcerpt(Map map, String key) => map['excerpt'] ?? map['summary'] ?? map['description'];
Object? _readImageUrl(Map map, String key) => map['image_url'] ?? map['thumbnail_url'] ?? map['hero_image'] ?? map['thumbnail'];
Object? _readCategoryId(Map map, String key) => map['category_id']?.toString() ?? (map['category'] is Map ? map['category']['id']?.toString() : null);
Object? _readCategoryName(Map map, String key) => map['category_name'] ?? (map['category'] is Map ? map['category']['name'] : null);
Object? _readSlug(Map map, String key) => map['slug'] ?? map['id']?.toString();

@freezed
abstract class ArticleModel with _$ArticleModel {
  const factory ArticleModel({
    required String id,
    @JsonKey(readValue: _readSlug) required String slug,
    required String title,
    @JsonKey(readValue: _readExcerpt) String? excerpt,
    @JsonKey(readValue: _readImageUrl) String? imageUrl,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
    @JsonKey(readValue: _readCategoryId) String? categoryId,
    @JsonKey(readValue: _readCategoryName) String? categoryName,
    CategoryModel? category,
  }) = _ArticleModel;

  factory ArticleModel.fromJson(Map<String, dynamic> json) => _$ArticleModelFromJson(json);
}
