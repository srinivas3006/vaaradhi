import '../../../../core/network/response_parser.dart';
import '../datasources/ads_remote_datasource.dart';
import '../models/ad_model.dart';

class AdsRepository {
  final AdsRemoteDataSource remote;

  AdsRepository({required this.remote});

  Future<List<AdModel>> getAds({
    String? placementZone,
    String? scope,
    String? areaId,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
  }) async {
    final resp = await remote.fetchAds(
      placementZone: placementZone,
      scope: scope,
      areaId: areaId,
      state: state,
      district: district,
      city: city,
      subdistrict: subdistrict,
      village: village,
    );
    final parsed = ApiResponseParser.extractList(resp);
    return parsed.map((e) => AdModel.fromJson(e)).toList();
  }

  Future<void> trackAdEvent({
    required String adId,
    required String eventType,
  }) async {
    await remote.postAdEvent(adId: adId, eventType: eventType);
  }

  Future<Map<String, dynamic>> submitAdBooking({
    required String advertiserName,
    required String phone,
    required String businessName,
    required String adType,
    String? areaId,
    required int durationDays,
    String? message,
  }) async {
    final resp = await remote.bookAd(
      advertiserName: advertiserName,
      phone: phone,
      businessName: businessName,
      adType: adType,
      areaId: areaId,
      durationDays: durationDays,
      message: message,
    );
    return ApiResponseParser.extractMap(resp);
  }

  Future<List<Map<String, dynamic>>> getAreas() async {
    final resp = await remote.fetchAreas();
    return ApiResponseParser.extractList(resp);
  }

  Future<Map<String, dynamic>> getPricing({
    required String adType,
    String? areaId,
    required int durationDays,
  }) async {
    final resp = await remote.fetchPricing(
      adType: adType,
      areaId: areaId,
      durationDays: durationDays,
    );
    return ApiResponseParser.extractMap(resp);
  }
}
