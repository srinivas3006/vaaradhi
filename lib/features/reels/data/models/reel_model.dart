import 'package:freezed_annotation/freezed_annotation.dart';

part 'reel_model.freezed.dart';
part 'reel_model.g.dart';

Object? _readVideoUrl(Map map, String key) => map['video_url'] ?? map['url'] ?? map['media_url'];
Object? _readThumbnailUrl(Map map, String key) => map['thumbnail_url'] ?? map['thumbnail'] ?? map['cover_image'];
Object? _readSlug(Map map, String key) => map['slug'] ?? map['id']?.toString();

@freezed
abstract class ReelModel with _$ReelModel {
  const factory ReelModel({
    required String id,
    @JsonKey(readValue: _readSlug) required String slug,
    required String title,
    String? description,
    @JsonKey(readValue: _readVideoUrl) required String videoUrl,
    @JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,
    @JsonKey(name: 'views_count') int? viewsCount,
    @JsonKey(name: 'likes_count') int? likesCount,
  }) = _ReelModel;

  factory ReelModel.fromJson(Map<String, dynamic> json) => _$ReelModelFromJson(json);
}
