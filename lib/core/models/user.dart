class User {
  final String id;
  final String email;
  final String mobile;
  final String fullName;
  final String? profileImage;
  final String preferredLanguage;
  final String theme;
  final int fontSize;
  final bool isContributor;
  final bool isAdmin;
  final String? createdAt;
  final int rewardPoints; // For dummy/mock logic if still needed locally

  User({
    required this.id,
    required this.email,
    required this.mobile,
    required this.fullName,
    this.profileImage,
    required this.preferredLanguage,
    required this.theme,
    required this.fontSize,
    required this.isContributor,
    required this.isAdmin,
    this.createdAt,
    this.rewardPoints = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      fullName: json['full_name'] ?? '',
      profileImage: json['profile_image'],
      preferredLanguage: json['preferred_language'] ?? 'en',
      theme: json['theme'] ?? 'system',
      fontSize: json['font_size'] ?? 16,
      isContributor: json['is_contributor'] ?? false,
      isAdmin: json['is_admin'] ?? false,
      createdAt: json['created_at'],
    );
  }
}
