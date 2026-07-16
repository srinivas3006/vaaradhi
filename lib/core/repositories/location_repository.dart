import '../network/api_client.dart';
import '../models/user_location.dart';

class LocationRepository {
  final ApiClient apiClient;

  LocationRepository({required this.apiClient});

  Future<UserLocation> updateLocation(UserLocation location) async {
    final response = await apiClient.post(
      '/user/location/',
      data: location.toJson(),
    );
    
    // API envelope parsing -> { "data": { ... } }
    final data = response.data['data'] as Map<String, dynamic>;
    return UserLocation.fromJson(data);
  }
}
