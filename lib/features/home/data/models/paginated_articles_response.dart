import 'package:freezed_annotation/freezed_annotation.dart';
import 'article_model.dart';

part 'paginated_articles_response.freezed.dart';
part 'paginated_articles_response.g.dart';

Object? _readResults(Map map, String key) {
  if (map['data'] is List) return map['data'];
  if (map['data'] is Map) {
    return map['data']['results'] ?? map['data']['items'] ?? map['data']['articles'] ?? map['data']['data'] ?? [];
  }
  return map['results'] ?? map['items'] ?? map['articles'] ?? map['data'] ?? [];
}

Object? _readPage(Map map, String key) {
  if (map['data'] is Map) return map['data']['page'] ?? map['data']['current_page'];
  return map['page'] ?? map['current_page'];
}

Object? _readPageSize(Map map, String key) {
  if (map['data'] is Map) return map['data']['page_size'] ?? map['data']['per_page'];
  return map['page_size'] ?? map['per_page'];
}

Object? _readTotal(Map map, String key) {
  if (map['data'] is Map) return map['data']['total'];
  return map['total'];
}

@freezed
abstract class PaginatedArticlesResponse with _$PaginatedArticlesResponse {
  const factory PaginatedArticlesResponse({
    @JsonKey(readValue: _readResults, defaultValue: []) required List<ArticleModel> results,
    @JsonKey(readValue: _readPage, defaultValue: 1) required int page,
    @JsonKey(readValue: _readPageSize, defaultValue: 20) required int pageSize,
    @JsonKey(readValue: _readTotal) int? total,
  }) = _PaginatedArticlesResponse;

  factory PaginatedArticlesResponse.fromJson(Map<String, dynamic> json) => _$PaginatedArticlesResponseFromJson(json);
}
