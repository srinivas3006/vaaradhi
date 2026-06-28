// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reel_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReelModel _$ReelModelFromJson(Map<String, dynamic> json) => _ReelModel(
  id: json['id'] as String,
  slug: _readSlug(json, 'slug') as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  videoUrl: _readVideoUrl(json, 'videoUrl') as String,
  thumbnailUrl: _readThumbnailUrl(json, 'thumbnailUrl') as String?,
  viewsCount: (json['views_count'] as num?)?.toInt(),
  likesCount: (json['likes_count'] as num?)?.toInt(),
);

Map<String, dynamic> _$ReelModelToJson(_ReelModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'description': instance.description,
      'videoUrl': instance.videoUrl,
      'thumbnailUrl': instance.thumbnailUrl,
      'views_count': instance.viewsCount,
      'likes_count': instance.likesCount,
    };
