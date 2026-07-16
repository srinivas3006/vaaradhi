class UserLocation {
  final double? lat;
  final double? lon;
  final String? village;
  final String? city;
  final String? subdistrict;
  final String? district;
  final String? state;
  final String? country;
  final String? locationSource;
  final String? locationUpdatedAt;

  UserLocation({
    this.lat,
    this.lon,
    this.village,
    this.city,
    this.subdistrict,
    this.district,
    this.state,
    this.country,
    this.locationSource,
    this.locationUpdatedAt,
  });

  factory UserLocation.fromJson(Map<String, dynamic> json) {
    return UserLocation(
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
      village: json['village'] as String?,
      city: json['city'] as String?,
      subdistrict: json['subdistrict'] as String?,
      district: json['district'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      locationSource: json['location_source'] as String?,
      locationUpdatedAt: json['location_updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (village != null) 'village': village,
      if (city != null) 'city': city,
      if (subdistrict != null) 'subdistrict': subdistrict,
      if (district != null) 'district': district,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (locationSource != null) 'location_source': locationSource,
      if (locationUpdatedAt != null) 'location_updated_at': locationUpdatedAt,
    };
  }
}
