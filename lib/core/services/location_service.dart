import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  final _secure = const FlutterSecureStorage();
  static const _kSavedLocationKey = 'user_saved_location';

  Future<LocationPermission> checkLocationPermission() async {
    final perm = await Geolocator.checkPermission();
    debugPrint('LocationService.checkLocationPermission -> $perm');
    return perm;
  }

  Future<bool> checkLocationEnabled() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    debugPrint('LocationService.checkLocationEnabled -> $enabled');
    return enabled;
  }

  Future<LocationPermission> requestLocationPermission() async {
    final perm = await Geolocator.requestPermission();
    debugPrint('LocationService.requestLocationPermission -> $perm');
    return perm;
  }

  Future<Position?> getCurrentLocation({Duration timeout = const Duration(seconds: 10)}) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('LocationService.getCurrentLocation: service disabled');
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        debugPrint('LocationService.getCurrentLocation: permission not granted');
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: timeout));
      debugPrint('LocationService.getCurrentLocation -> $pos');
      return pos;
    } catch (e, st) {
      debugPrint('LocationService.getCurrentLocation ERROR: $e\n$st');
      return null;
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
  Future<bool> launchAppSettings() => openAppSettings();

  /// Reverse-geocode coordinates to a locality map (country/state/city/district/subdistrict/village)
  Future<Map<String, String>?> reverseGeocode(Position pos) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return {
          'country': p.country ?? '',
          'state': p.administrativeArea ?? '',
          'city': p.locality ?? '',
          'district': p.subAdministrativeArea ?? p.subLocality ?? '',
          'subdistrict': p.subLocality ?? '',
          'village': p.locality ?? '',
        };
      }
    } catch (e) {
      debugPrint('geocoding plugin failed: $e. Falling back to Nominatim API.');
    }
    
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'json',
          'lat': pos.latitude,
          'lon': pos.longitude,
          'zoom': 18,
          'addressdetails': 1,
        },
        options: Options(headers: {'User-Agent': 'VaradhiApp/1.0'}),
      );
      if (response.statusCode == 200 && response.data != null) {
        final address = response.data['address'];
        if (address != null) {
          return {
            'country': address['country']?.toString() ?? '',
            'state': address['state']?.toString() ?? '',
            'city': (address['city'] ?? address['town'] ?? address['municipality'])?.toString() ?? '',
            'district': (address['state_district'] ?? address['county'])?.toString() ?? '',
            'subdistrict': (address['suburb'] ?? address['neighbourhood'] ?? address['county'])?.toString() ?? '',
            'village': (address['village'] ?? address['hamlet'] ?? address['town'])?.toString() ?? '',
          };
        }
      }
    } catch (e, st) {
      debugPrint('OSM Nominatim fallback ERROR: $e\n$st');
    }
    return null;
  }

  Future<void> saveManualLocation(Map<String, String> location) async {
    await _secure.write(key: _kSavedLocationKey, value: location.entries.map((e) => '${e.key}=${e.value}').join('&'));
  }

  Future<Map<String, String>?> loadSavedLocation() async {
    final raw = await _secure.read(key: _kSavedLocationKey);
    if (raw == null) return null;
    final result = <String, String>{};
    for (final part in raw.split('&')) {
      final idx = part.indexOf('=');
      if (idx <= 0) continue;
      final k = part.substring(0, idx);
      final v = part.substring(idx + 1);
      result[k] = v;
    }
    return result;
  }
}
