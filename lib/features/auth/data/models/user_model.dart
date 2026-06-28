import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    String? id,
    String? email,
    String? mobile,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'profile_image') String? profileImage,
    @JsonKey(name: 'preferred_language') String? preferredLanguage,
    String? theme,
    @JsonKey(name: 'font_size') int? fontSize,
    @JsonKey(name: 'is_contributor') @Default(false) bool isContributor,
    @JsonKey(name: 'is_admin') @Default(false) bool isAdmin,
    @JsonKey(name: 'created_at') String? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}
