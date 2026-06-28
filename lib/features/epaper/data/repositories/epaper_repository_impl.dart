import 'package:dio/dio.dart';
import '../models/epaper_model.dart';

abstract class EpaperRepository {
  Future<List<EpaperModel>> getEpapers({int page = 1});
}

class EpaperRepositoryImpl implements EpaperRepository {
  final Dio _dio;

  EpaperRepositoryImpl(this._dio);

  @override
  Future<List<EpaperModel>> getEpapers({int page = 1}) async {
    try {
      final response = await _dio.get('/articles/epapers/?page=$page');
      
      final List results = response.data['results'] ?? response.data['data'] ?? [];
      return results.map((e) => EpaperModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
