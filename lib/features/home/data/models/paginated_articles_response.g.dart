// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_articles_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaginatedArticlesResponse _$PaginatedArticlesResponseFromJson(
  Map<String, dynamic> json,
) => _PaginatedArticlesResponse(
  results:
      (_readResults(json, 'results') as List<dynamic>?)
          ?.map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  page: (_readPage(json, 'page') as num?)?.toInt() ?? 1,
  pageSize: (_readPageSize(json, 'pageSize') as num?)?.toInt() ?? 20,
  total: (_readTotal(json, 'total') as num?)?.toInt(),
);

Map<String, dynamic> _$PaginatedArticlesResponseToJson(
  _PaginatedArticlesResponse instance,
) => <String, dynamic>{
  'results': instance.results,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'total': instance.total,
};
