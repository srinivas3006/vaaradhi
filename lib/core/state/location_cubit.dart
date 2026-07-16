import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_location.dart';
import '../repositories/location_repository.dart';

class LocationState {
  final UserLocation? location;
  final String? selectedLocation; // Backward compatibility

  const LocationState({this.location, this.selectedLocation});
}

class LocationCubit extends Cubit<LocationState> {
  final LocationRepository locationRepository;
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

  LocationCubit({required this.locationRepository}) : super(const LocationState()) {
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    // Backward compatible string load
    final locationName = prefs.getString(_locationKey);
    
    // New detailed load
    final lat = prefs.getDouble('loc_lat');
    final lon = prefs.getDouble('loc_lon');
    final state = prefs.getString('loc_state');
    final district = prefs.getString('loc_district');
    final city = prefs.getString('loc_city');
    final subdistrict = prefs.getString('loc_subdistrict');
    final village = prefs.getString('loc_village');

    UserLocation? userLoc;
    if (state != null || (lat != null && lon != null) || locationName != null) {
      userLoc = UserLocation(
        lat: lat,
        lon: lon,
        state: state,
        district: district,
        city: city ?? locationName,
        subdistrict: subdistrict,
        village: village,
      );
    }

    emit(LocationState(location: userLoc, selectedLocation: locationName));
  }

  // Backward compatible method
  Future<void> setLocation(String location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationKey, location);
    
    // Attempt to update backend if possible
    final userLoc = UserLocation(city: location);
    try {
      await locationRepository.updateLocation(userLoc);
    } catch (_) {}
    
    emit(LocationState(location: userLoc, selectedLocation: location));
  }

  Future<void> updateDetailedLocation(UserLocation newLocation) async {
    try {
      // API Call
      final updatedLocation = await locationRepository.updateLocation(newLocation);
      
      // Cache Locally
      final prefs = await SharedPreferences.getInstance();
      if (updatedLocation.lat != null) await prefs.setDouble('loc_lat', updatedLocation.lat!);
      if (updatedLocation.lon != null) await prefs.setDouble('loc_lon', updatedLocation.lon!);
      if (updatedLocation.state != null) await prefs.setString('loc_state', updatedLocation.state!);
      if (updatedLocation.district != null) await prefs.setString('loc_district', updatedLocation.district!);
      if (updatedLocation.city != null) await prefs.setString('loc_city', updatedLocation.city!);
      if (updatedLocation.subdistrict != null) await prefs.setString('loc_subdistrict', updatedLocation.subdistrict!);
      if (updatedLocation.village != null) await prefs.setString('loc_village', updatedLocation.village!);
      
      emit(LocationState(location: updatedLocation, selectedLocation: updatedLocation.city));
    } catch (e) {
      // Handle error visually if needed
    }
  }

  Future<void> clearLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_locationKey);
    await prefs.remove('loc_lat');
    await prefs.remove('loc_lon');
    await prefs.remove('loc_state');
    await prefs.remove('loc_district');
    await prefs.remove('loc_city');
    await prefs.remove('loc_subdistrict');
    await prefs.remove('loc_village');
    emit(const LocationState(location: null, selectedLocation: null));
  }
}
