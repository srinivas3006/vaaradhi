import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'profile_remote_datasource.dart';
import '../models/profile_model.dart';
import '../../../core/network/response_parser.dart';

class ProfileRepository {
  final ProfileRemoteDataSource remote;
  ProfileRepository({required this.remote});

  Future<ProfileModel> getProfile() async {
    final resp = await remote.fetchProfile();
    try {
      if (kDebugMode) debugPrint('Profile Request: ${resp.requestOptions.method} ${resp.requestOptions.path}');
      if (kDebugMode) debugPrint('Profile Response [status=${resp.statusCode}] type=${resp.data.runtimeType}');
    } catch (_) {}
    if (resp.statusCode == 200) {
      final raw = parseMapResponse(resp);
      final map = raw['data'] is Map ? Map<String, dynamic>.from(raw['data'] as Map) : raw;
      return ProfileModel.fromJson(map);
    }
    throw DioException(requestOptions: resp.requestOptions, response: resp);
  }

  Future<ProfileModel> updateProfile(Map<String, dynamic> body) async {
    dynamic payload = body;
    if (body.containsKey('profile_image') || body.containsKey('profile_image_bytes')) {
      final formDataMap = Map<String, dynamic>.from(body);
      if (body.containsKey('profile_image_bytes')) {
        final bytes = body['profile_image_bytes'] as Uint8List;
        final name = body['profile_image_name'] as String;
        formDataMap['profile_image'] = MultipartFile.fromBytes(bytes, filename: name);
        formDataMap.remove('profile_image_bytes');
        formDataMap.remove('profile_image_name');
      } else if (body.containsKey('profile_image')) {
        final path = body['profile_image'] as String;
        formDataMap['profile_image'] = await MultipartFile.fromFile(path);
      }
      payload = FormData.fromMap(formDataMap);
    }

    final resp = await remote.updateProfile(payload);
    try {
      if (kDebugMode) debugPrint('Profile Update Request: ${resp.requestOptions.method} ${resp.requestOptions.path} bodyPreview=${body.keys.join(',')}');
      if (kDebugMode) debugPrint('Profile Update Response [status=${resp.statusCode}] type=${resp.data.runtimeType}');
    } catch (_) {}
    if (resp.statusCode == 200) {
      final raw = parseMapResponse(resp);
      final map = raw['data'] is Map ? Map<String, dynamic>.from(raw['data'] as Map) : raw;
      return ProfileModel.fromJson(map);
    }
    throw DioException(requestOptions: resp.requestOptions, response: resp);
  }

  Future<void> updateLocation(Map<String, dynamic> body) async {
    final resp = await remote.updateLocation(body);
    if ((resp.statusCode ?? 0) >= 400) {
      throw DioException(requestOptions: resp.requestOptions, response: resp);
    }
  }
}
