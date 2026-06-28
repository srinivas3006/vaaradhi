// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
  id: json['id'] as String?,
  email: json['email'] as String?,
  mobile: json['mobile'] as String?,
  fullName: json['full_name'] as String?,
  profileImage: json['profile_image'] as String?,
  preferredLanguage: json['preferred_language'] as String?,
  theme: json['theme'] as String?,
  fontSize: (json['font_size'] as num?)?.toInt(),
  isContributor: json['is_contributor'] as bool? ?? false,
  isAdmin: json['is_admin'] as bool? ?? false,
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'mobile': instance.mobile,
      'full_name': instance.fullName,
      'profile_image': instance.profileImage,
      'preferred_language': instance.preferredLanguage,
      'theme': instance.theme,
      'font_size': instance.fontSize,
      'is_contributor': instance.isContributor,
      'is_admin': instance.isAdmin,
      'created_at': instance.createdAt,
    };
