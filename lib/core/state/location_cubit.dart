import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationState {
  final String? selectedLocation; // city name for display
  final String? city;
  final String? stateName; // 'state' is a reserved word in Cubit
  final String? district;
  final String? country;
  final String? subdistrict;
  final String? village;

  const LocationState({
    this.selectedLocation,
    this.city,
    this.stateName,
    this.district,
    this.country,
    this.subdistrict,
    this.village,
  });
}

class LocationCubit extends Cubit<LocationState> {
  static const String _locationKey = 'selected_location';
  static const String _cityKey = 'location_city';
  static const String _stateKey = 'location_state';
  static const String _districtKey = 'location_district';
  static const String _countryKey = 'location_country';
  static const String _subdistrictKey = 'location_subdistrict';
  static const String _villageKey = 'location_village';

  // Major Telugu states/districts for the selection list
  static const List<String> availableLocations = [
    'Hyderabad',
    'Vijayawada',
    'Visakhapatnam',
    'Tirupati',
    'Guntur',
    'Warangal',
    'Kurnool',
    'Karimnagar',
    'Nellore',
    'Rajahmundry',
  ];

  LocationCubit() : super(const LocationState()) {
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final location = prefs.getString(_locationKey);
    final city = prefs.getString(_cityKey);
    final stateName = prefs.getString(_stateKey);
    final district = prefs.getString(_districtKey);
    final country = prefs.getString(_countryKey);
    final subdistrict = prefs.getString(_subdistrictKey);
    final village = prefs.getString(_villageKey);
    emit(LocationState(
      selectedLocation: location,
      city: city ?? location,
      stateName: stateName,
      district: district,
      country: country,
      subdistrict: subdistrict,
      village: village,
    ));
  }

  /// Set location from a city name only (manual picker from available list)
  Future<void> setLocation(String location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, location);
    await prefs.setString(_cityKey, location);
    emit(LocationState(
      selectedLocation: location,
      city: location,
      stateName: state.stateName,
      district: state.district,
      country: state.country,
      subdistrict: state.subdistrict,
      village: state.village,
    ));
  }

  /// Set full location data from GPS reverse geocoding
  Future<void> setFullLocation({
    required String city,
    String? stateName,
    String? district,
    String? country,
    String? subdistrict,
    String? village,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, city);
    await prefs.setString(_cityKey, city);
    if (stateName != null) await prefs.setString(_stateKey, stateName);
    if (district != null) await prefs.setString(_districtKey, district);
    if (country != null) await prefs.setString(_countryKey, country);
    if (subdistrict != null) await prefs.setString(_subdistrictKey, subdistrict);
    if (village != null) await prefs.setString(_villageKey, village);
    
    emit(LocationState(
      selectedLocation: city,
      city: city,
      stateName: stateName,
      district: district,
      country: country,
      subdistrict: subdistrict,
      village: village,
    ));
  }

  Future<void> clearLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_locationKey);
    await prefs.remove(_cityKey);
    await prefs.remove(_stateKey);
    await prefs.remove(_districtKey);
    await prefs.remove(_countryKey);
    await prefs.remove(_subdistrictKey);
    await prefs.remove(_villageKey);
    emit(const LocationState(selectedLocation: null));
  }
}
