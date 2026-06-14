import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationState {
  final String? selectedLocation;

  const LocationState({this.selectedLocation});
}

class LocationCubit extends Cubit<LocationState> {
  static const String _locationKey = 'selected_location';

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
    emit(LocationState(selectedLocation: location));
  }

  Future<void> setLocation(String location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, location);
    emit(LocationState(selectedLocation: location));
  }

  Future<void> clearLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_locationKey);
    emit(const LocationState(selectedLocation: null));
  }
}
