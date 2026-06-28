// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ArticleModel _$ArticleModelFromJson(Map<String, dynamic> json) =>
    _ArticleModel(
      id: json['id'] as String,
      slug: _readSlug(json, 'slug') as String,
      title: json['title'] as String,
      excerpt: _readExcerpt(json, 'excerpt') as String?,
      imageUrl: _readImageUrl(json, 'imageUrl') as String?,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      categoryId: _readCategoryId(json, 'categoryId') as String?,
      categoryName: _readCategoryName(json, 'categoryName') as String?,
      category: json['category'] == null
          ? null
          : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ArticleModelToJson(_ArticleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'excerpt': instance.excerpt,
      'imageUrl': instance.imageUrl,
      'published_at': instance.publishedAt?.toIso8601String(),
      'categoryId': instance.categoryId,
      'categoryName': instance.categoryName,
      'category': instance.category,
    };
