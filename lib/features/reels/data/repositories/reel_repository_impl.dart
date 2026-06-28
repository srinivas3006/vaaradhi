import 'package:dio/dio.dart';
import '../models/reel_model.dart';

abstract class ReelRepository {
  Future<List<ReelModel>> getReels({int page = 1});
}

class ReelRepositoryImpl implements ReelRepository {
  final Dio _dio;

  ReelRepositoryImpl(this._dio);

  @override
  Future<List<ReelModel>> getReels({int page = 1}) async {
    try {
      final response = await _dio.get('/articles/shorts-feed/?page=$page');
      
      final List results = response.data['results'] ?? response.data['data'] ?? [];
      return results.map((e) => ReelModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
