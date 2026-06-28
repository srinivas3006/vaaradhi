class LocationRequest {
  final double lat;
  final double lon;
  final String city;
  final String state;
  final String country;
  final String district;

  LocationRequest({
    required this.lat,
    required this.lon,
    required this.city,
    required this.state,
    required this.country,
    this.district = '',
  });

  Map<String, dynamic> toJson() => {
        'latitude': lat,
        'longitude': lon,
        'city': city,
        'state': state,
        'country': country,
        'district': district,
      };
}
