class UserModel {
  final String name;
  final String phone;
  final bool isReporter;
  final int rewardPoints;

  UserModel({
    required this.name,
    required this.phone,
    this.isReporter = false,
    this.rewardPoints = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] as String,
      phone: json['phone'] as String? ?? '',
      isReporter: json['isReporter'] as bool? ?? false,
      rewardPoints: json['rewardPoints'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'isReporter': isReporter,
      'rewardPoints': rewardPoints,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    bool? isReporter,
    int? rewardPoints,
  }) {
    return UserModel(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isReporter: isReporter ?? this.isReporter,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }
}
