import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationState {
  final String? selectedLocation; // city name for display
  final String? city;
  final String? stateName; // 'state' is a reserved word in Cubit
  final String? district;
  final String? country;

  const LocationState({
    this.selectedLocation,
    this.city,
    this.stateName,
    this.district,
    this.country,
  });
}

class LocationCubit extends Cubit<LocationState> {
  static const String _locationKey = 'selected_location';
  static const String _cityKey = 'location_city';
  static const String _stateKey = 'location_state';
  static const String _districtKey = 'location_district';
  static const String _countryKey = 'location_country';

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
    emit(LocationState(
      selectedLocation: location,
      city: city ?? location,
      stateName: stateName,
      district: district,
      country: country,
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
    ));
  }

  /// Set full location data from GPS reverse geocoding
  Future<void> setFullLocation({
    required String city,
    String? stateName,
    String? district,
    String? country,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, city);
    await prefs.setString(_cityKey, city);
    if (stateName != null) await prefs.setString(_stateKey, stateName);
    if (district != null) await prefs.setString(_districtKey, district);
    if (country != null) await prefs.setString(_countryKey, country);
    emit(LocationState(
      selectedLocation: city,
      city: city,
      stateName: stateName,
      district: district,
      country: country,
    ));
  }

  Future<void> clearLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_locationKey);
    await prefs.remove(_cityKey);
    await prefs.remove(_stateKey);
    await prefs.remove(_districtKey);
    await prefs.remove(_countryKey);
    emit(const LocationState(selectedLocation: null));
  }
}
