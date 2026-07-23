import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class ProfileRemoteDataSource {
  final ApiClient apiClient;
  ProfileRemoteDataSource({required this.apiClient});

  Future<Response> fetchProfile() async => apiClient.dio.get('auth/me/');

  Future<Response> updateProfile(dynamic data) async => apiClient.dio.patch('auth/me/', data: data);

  Future<Response> updateLocation(Map<String, dynamic> body) async => apiClient.dio.post('user/location/', data: body);

  Future<Response> updatePreferences(List<String> categorySlugs) async {
    final Map<String, double> weights = {};
    for (final raw in categorySlugs) {
      final slug = raw.trim().toLowerCase().replaceAll(' ', '-');
      // Filter out non-category location keys like Telangana, AP, etc.
      if (slug == 'telangana' || slug == 'andhra-pradesh' || slug == 'ap' || slug == 'ts' || slug.isEmpty) {
        continue;
      }
      weights[slug] = 1.0;
    }
    if (weights.isEmpty) {
      weights['general'] = 1.0;
    }
    return apiClient.dio.patch('users/me/preferences/', data: {'category_weights': weights});
  }
}
