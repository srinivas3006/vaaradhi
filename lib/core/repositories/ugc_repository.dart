import 'package:dio/dio.dart';
import '../network/api_client.dart';

class UgcRepository {
  final ApiClient apiClient;

  UgcRepository({required this.apiClient});

  Future<void> sendOtp({required String phone}) async {
    await apiClient.post('/ugc/send-otp/', data: {'mobile': phone});
  }

  Future<void> verifyOtp({required String phone, required String otp}) async {
    await apiClient.post('/ugc/verify-otp/', data: {'mobile': phone, 'otp': otp});
  }

  // Submit news
  Future<void> submitNews({
    required String mobile,
    required String title,
    required String description,
    required String category,
    required String contentType, // TEXT, IMAGE, VIDEO
    required double locationLat,
    required double locationLon,
    String mediaUrl = '',
    String district = '',
    String state = '',
  }) async {
    await apiClient.post('/ugc/submit/', data: {
      "mobile": mobile,
      "title": title,
      "description": description,
      "category": category,
      "content_type": contentType,
      "media_url": mediaUrl,
      "district": district,
      "state": state,
      "location_lat": locationLat,
      "location_lon": locationLon,
    });
  }

  // Upload Media (Multipart form data)
  Future<String> uploadMedia(String filePath, String mediaType, String mobile) async {
    final formData = FormData.fromMap({
      'mobile': mobile,
      'media_type': mediaType,
      'file': await MultipartFile.fromFile(filePath),
    });

    final response = await apiClient.post('/ugc/upload-media/', data: formData);
    return response.data['data']['media_url'] ?? '';
  }

  Future<dynamic> getDashboard() async {
    final response = await apiClient.get('/ugc/reporter/dashboard/');
    return response.data;
  }

  Future<dynamic> getSubmissions() async {
    final response = await apiClient.get('/ugc/reporter/submissions/');
    return response.data;
  }
}
