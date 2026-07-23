import 'package:flutter/foundation.dart';
import '../../reels/models.dart';
import 'video_remote_datasource.dart';
import '../../../core/network/response_parser.dart';

class ReelsFetchResult {
  final List<VideoItem> items;
  final String? nextCursor;
  ReelsFetchResult(this.items, this.nextCursor);
}

class VideoRepository {
  final VideoRemoteDataSource remote;

  VideoRepository({required this.remote});

  Future<List<VideoItem>> fetchVideos({
    int page = 1,
    int pageSize = 20,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    double? lat,
    double? lng,
    String? scope,
  }) async {
    final resp = await remote.fetchVideoFeed(
      page: page,
      pageSize: pageSize,
      state: state,
      district: district,
      city: city,
      subdistrict: subdistrict,
      village: village,
      lang: lang,
      lat: lat,
      lng: lng,
      scope: scope,
    );
    try {
      debugPrint('Video Feed Request: page=$page size=$pageSize state=$state district=$district city=$city scope=$scope');
      debugPrint('Video Feed Response [path=${resp.requestOptions.path}] status=${resp.statusCode} type=${resp.data.runtimeType}');
    } catch (_) {}
    final parsed = ApiResponseParser.extractList(resp);
    return parsed.map((e) => VideoItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ReelsFetchResult> fetchShorts({
    int page = 1,
    int pageSize = 20,
    String? cursor,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    double? lat,
    double? lng,
    String? scope,
  }) async {
    final resp = await remote.fetchShortsFeed(
      page: page,
      pageSize: pageSize,
      cursor: cursor,
      state: state,
      district: district,
      city: city,
      subdistrict: subdistrict,
      village: village,
      lang: lang,
      lat: lat,
      lng: lng,
      scope: scope,
    );
    try {
      debugPrint('Shorts Feed [${resp.requestOptions.path}] status=${resp.statusCode} type=${resp.data.runtimeType}');
    } catch (_) {}
    
    final nextCursor = ApiResponseParser.extractNextCursor(resp);
    final parsed = ApiResponseParser.extractList(resp);
    final items = parsed.map((e) => VideoItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    
    return ReelsFetchResult(items, nextCursor);
  }
}
