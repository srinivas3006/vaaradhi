import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';

class AdsRemoteDataSource {
  final ApiClient apiClient;

  AdsRemoteDataSource({required this.apiClient});

  Future<Response> fetchAds({
    String? placementZone,
    String? scope,
    String? areaId,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
  }) async {
    final Map<String, dynamic> params = {};
    if (placementZone != null) params['placement_zone'] = placementZone;
    if (scope != null) params['scope'] = scope;
    if (areaId != null) params['area_id'] = areaId;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;

    return apiClient.dio.get('ads/', queryParameters: params);
  }

  Future<Response> postAdEvent({
    required String adId,
    required String eventType,
  }) async {
    return apiClient.dio.post(
      '/ads/event/',
      data: {
        'ad_id': adId,
        'event_type': eventType,
      },
    );
  }

  Future<Response> bookAd({
    required String advertiserName,
    required String phone,
    required String businessName,
    required String adType,
    String? areaId,
    required int durationDays,
    String? message,
  }) async {
    final payload = <String, dynamic>{
      'advertiser_name': advertiserName,
      'phone': phone,
      'business_name': businessName,
      'ad_type': adType,
      'duration_days': durationDays,
    };
    if (adType == 'local' && areaId != null && areaId.isNotEmpty) {
      payload['area_id'] = areaId;
    }
    if (message != null && message.isNotEmpty) {
      payload['message'] = message;
    }

    return apiClient.dio.post(
      'ads/bookings/',
      data: payload,
    );
  }

  Future<Response> fetchAreas() async {
    return apiClient.dio.get('ads/areas/');
  }

  Future<Response> fetchPricing({
    required String adType,
    String? areaId,
    required int durationDays,
  }) async {
    final params = <String, dynamic>{
      'ad_type': adType,
      'duration_days': durationDays,
    };
    if (adType == 'local' && areaId != null && areaId.isNotEmpty) {
      params['area_id'] = areaId;
    }
    
    return apiClient.dio.get(
      'ads/pricing/',
      queryParameters: params,
    );
  }
}
