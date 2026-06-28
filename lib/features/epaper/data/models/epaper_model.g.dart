// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'epaper_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EpaperModel _$EpaperModelFromJson(Map<String, dynamic> json) => _EpaperModel(
  id: json['id'] as String,
  slug: _readSlug(json, 'slug') as String,
  title: json['title'] as String,
  publishedAt: json['published_at'] == null
      ? null
      : DateTime.parse(json['published_at'] as String),
  pdfUrl: _readPdfUrl(json, 'pdfUrl') as String?,
  thumbnailUrl: _readThumbnailUrl(json, 'thumbnailUrl') as String?,
  pages: (_readPages(json, 'pages') as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$EpaperModelToJson(_EpaperModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'published_at': instance.publishedAt?.toIso8601String(),
      'pdfUrl': instance.pdfUrl,
      'thumbnailUrl': instance.thumbnailUrl,
      'pages': instance.pages,
    };
