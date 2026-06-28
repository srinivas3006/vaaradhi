// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ArticleDetailModel _$ArticleDetailModelFromJson(Map<String, dynamic> json) =>
    _ArticleDetailModel(
      id: json['id'] as String,
      slug: _readSlug(json, 'slug') as String,
      title: json['title'] as String,
      summary: _readExcerpt(json, 'summary') as String?,
      content: _readContent(json, 'content') as String?,
      thumbnailUrl: _readImageUrl(json, 'thumbnailUrl') as String?,
      authorName: _readAuthor(json, 'authorName') as String?,
      sourceName: json['source_name'] as String?,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      readTimeMinutes: (_readReadTime(json, 'readTimeMinutes') as num?)
          ?.toInt(),
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
      tags:
          (_readTags(json, 'tags') as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      categorySlug: _readCategorySlug(json, 'categorySlug') as String?,
    );

Map<String, dynamic> _$ArticleDetailModelToJson(_ArticleDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'summary': instance.summary,
      'content': instance.content,
      'thumbnailUrl': instance.thumbnailUrl,
      'authorName': instance.authorName,
      'source_name': instance.sourceName,
      'published_at': instance.publishedAt?.toIso8601String(),
      'readTimeMinutes': instance.readTimeMinutes,
      'is_bookmarked': instance.isBookmarked,
      'tags': instance.tags,
      'categorySlug': instance.categorySlug,
    };
