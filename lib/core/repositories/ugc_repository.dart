import 'package:dio/dio.dart';
import '../network/api_client.dart';

class UgcRepository {
  final ApiClient apiClient;

  UgcRepository({required this.apiClient});

  // Submit news
  Future<void> submitNews({
    required String mobile,
    required String title,
    required String description,
    required String category,
    required String contentType, // TEXT, IMAGE, VIDEO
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
    // Assuming backend returns { "data": { "media_url": "..." } }
    return response.data['data']['media_url'] ?? '';
  }
}
