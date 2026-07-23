class AdModel {
  final String id;
  final String imageUrl;
  final String destinationUrl;
  final String adType;
  final String placementZone;
  final String targetScope;
  final String? area;
  final int displayFrequency;
  final double ctr;

  AdModel({
    required this.id,
    required this.imageUrl,
    required this.destinationUrl,
    required this.adType,
    required this.placementZone,
    required this.targetScope,
    this.area,
    required this.displayFrequency,
    required this.ctr,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) {
    return AdModel(
      id: json['id'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      destinationUrl: json['destination_url'] as String? ?? '',
      adType: json['ad_type'] as String? ?? '',
      placementZone: json['placement_zone'] as String? ?? '',
      targetScope: json['target_scope'] as String? ?? '',
      area: json['area']?.toString(),
      displayFrequency: json['display_frequency'] as int? ?? 1,
      ctr: (json['ctr'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'destination_url': destinationUrl,
      'ad_type': adType,
      'placement_zone': placementZone,
      'target_scope': targetScope,
      'area': area,
      'display_frequency': displayFrequency,
      'ctr': ctr,
    };
  }
}
