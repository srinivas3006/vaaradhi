import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../models/user.dart';
import '../models/api_response.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  Future<ApiResponse<User>> login(String email, String password) async {
    final response = await apiClient.post('/auth/login/', data: {
      'email': email,
      'password': password,
      'device_type': 'android', // Or dynamic depending on platform
    });

    final data = response.data['data'];
    if (data != null && data['access'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', data['access']);
      if (data['refresh'] != null) {
        await prefs.setString('refresh_token', data['refresh']);
      }
    }

    return ApiResponse<User>.fromJson(
      response.data,
      (d) => User.fromJson(d['user']),
    );
  }

  Future<ApiResponse<User>> register(String email, String password, String fullName, String phone) async {
    final response = await apiClient.post('/auth/register/', data: {
      'email': email,
      'password': password,
      'password_confirm': password,
      'full_name': fullName,
      'preferred_language': 'te',
      'device_type': 'android',
    });

    final data = response.data['data'];
    if (data != null && data['access'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', data['access']);
      if (data['refresh'] != null) {
        await prefs.setString('refresh_token', data['refresh']);
      }
    }

    return ApiResponse<User>.fromJson(
      response.data,
      (d) => User.fromJson(d['user']),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final refresh = prefs.getString('refresh_token');
    
    if (refresh != null) {
      try {
        await apiClient.post('/auth/logout/', data: {'refresh': refresh});
      } catch (e) {
        // Ignore if network call fails, we still want to clear local tokens
      }
    }

    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  Future<ApiResponse<User>> getMe() async {
    final response = await apiClient.get('/auth/me/');
    return ApiResponse<User>.fromJson(
      response.data,
      (data) => User.fromJson(data),
    );
  }
}
