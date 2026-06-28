import 'package:freezed_annotation/freezed_annotation.dart';

part 'epaper_model.freezed.dart';
part 'epaper_model.g.dart';

Object? _readPdfUrl(Map map, String key) => map['pdf_url'] ?? map['file_url'] ?? map['url'];
Object? _readThumbnailUrl(Map map, String key) => map['thumbnail_url'] ?? map['thumbnail'] ?? map['cover_image'];
Object? _readPages(Map map, String key) {
  if (map['pages'] is List) {
    return (map['pages'] as List).map((e) => e.toString()).toList();
  } else if (map['images'] is List) {
    return (map['images'] as List).map((e) => e.toString()).toList();
  }
  return null;
}
Object? _readSlug(Map map, String key) => map['slug'] ?? map['id']?.toString();

@freezed
abstract class EpaperModel with _$EpaperModel {
  const factory EpaperModel({
    required String id,
    @JsonKey(readValue: _readSlug) required String slug,
    required String title,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
    @JsonKey(readValue: _readPdfUrl) String? pdfUrl,
    @JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,
    @JsonKey(readValue: _readPages) List<String>? pages,
  }) = _EpaperModel;

  factory EpaperModel.fromJson(Map<String, dynamic> json) => _$EpaperModelFromJson(json);
}
