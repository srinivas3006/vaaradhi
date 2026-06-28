import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/models/auth_response_model.dart';
import '../../data/models/token_request_model.dart';
import '../models/user_model.dart';
import '../models/location_request.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl(this._dio, this._secureStorage);

  @override
  Future<AuthData> login(LoginPayload payload) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: payload.toJson(),
      );
      final authResponse = AuthResponseModel.fromJson(response.data);
      
      if (authResponse.data.access != null && authResponse.data.refresh != null) {
        await _secureStorage.saveTokens(
          accessToken: authResponse.data.access!,
          refreshToken: authResponse.data.refresh!,
          sessionId: authResponse.data.sessionId,
        );
      }
      return authResponse.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AuthData> register(RegisterPayload payload) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: payload.toJson(),
      );
      final authResponse = AuthResponseModel.fromJson(response.data);
      
      if (authResponse.data.access != null && authResponse.data.refresh != null) {
        await _secureStorage.saveTokens(
          accessToken: authResponse.data.access!,
          refreshToken: authResponse.data.refresh!,
          sessionId: authResponse.data.sessionId,
        );
      }
      return authResponse.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout({bool logoutAllDevices = false}) async {
    try {
      final refresh = await _secureStorage.getRefreshToken();
      if (refresh != null) {
        await _dio.post(
          ApiEndpoints.logout,
          data: {
            'refresh': refresh,
            'logout_all_devices': logoutAllDevices,
          },
        );
      }
    } finally {
      await _secureStorage.clearTokens();
    }
  }

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.profile);
      return UserModel.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final hasImageBytes = data.containsKey('profile_image_bytes') && data['profile_image_bytes'] is List<int>;
      final hasImageFile = data.containsKey('profile_image') && data['profile_image'] is String &&
          (data['profile_image'] as String).isNotEmpty && !(data['profile_image'] as String).startsWith('http');

      final dynamic requestData;
      final Options options;

      if (hasImageBytes || hasImageFile) {
        final formData = FormData();
        for (final entry in data.entries) {
          if (entry.value == null) continue;
          
          // Handle image bytes (for web)
          if (entry.key == 'profile_image_bytes' && entry.value is List<int>) {
            formData.files.add(MapEntry(
              'profile_image',
              MultipartFile.fromBytes(
                entry.value as List<int>,
                filename: data['profile_image_name'] as String? ?? 'profile.jpg',
              ),
            ));
            continue;
          }
          
          // Skip the filename helper key
          if (entry.key == 'profile_image_name') continue;
          
          // Handle image file path (for mobile)
          if (entry.key == 'profile_image' && entry.value is String) {
            final filePath = entry.value as String;
            if (filePath.isNotEmpty && !filePath.startsWith('http')) {
              formData.files.add(MapEntry(
                entry.key,
                await MultipartFile.fromFile(filePath),
              ));
              continue;
            } else {
              continue;
            }
          }
          
          formData.fields.add(MapEntry(entry.key, entry.value.toString()));
        }
        requestData = formData;
        options = Options(contentType: 'multipart/form-data');
      } else {
        requestData = data;
        options = Options(contentType: 'application/json');
      }

      final response = await _dio.patch(
        ApiEndpoints.profile,
        data: requestData,
        options: options,
      );
      return UserModel.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateLocation(LocationRequest request) async {
    try {
      await _dio.post(
        ApiEndpoints.userLocation,
        data: request.toJson(),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword, String newPasswordConfirm) async {
    try {
      await _dio.post(
        ApiEndpoints.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirm': newPasswordConfirm,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPasswordRequest(String email) async {
    try {
      await _dio.post(
        ApiEndpoints.passwordResetRequest,
        data: {'email': email},
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPasswordVerify(String email, String token) async {
    try {
      await _dio.post(
        ApiEndpoints.passwordResetVerify,
        data: {'email': email, 'token': token},
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPasswordConfirm(String email, String token, String newPassword, String newPasswordConfirm) async {
    try {
      await _dio.post(
        ApiEndpoints.passwordResetConfirm,
        data: {
          'email': email,
          'token': token,
          'new_password': newPassword,
          'new_password_confirm': newPasswordConfirm,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<dynamic>> getSessions() async {
    try {
      final response = await _dio.get(ApiEndpoints.sessions);
      return response.data['data'] as List<dynamic>? ?? [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    try {
      await _dio.delete('${ApiEndpoints.sessions}$sessionId/');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> hasToken() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
