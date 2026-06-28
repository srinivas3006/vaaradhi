// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterPayload _$RegisterPayloadFromJson(Map<String, dynamic> json) =>
    _RegisterPayload(
      email: json['email'] as String,
      password: json['password'] as String,
      passwordConfirm: json['password_confirm'] as String,
      fullName: json['full_name'] as String,
      preferredLanguage: json['preferred_language'] as String,
      deviceId: json['device_id'] as String,
      deviceName: json['device_name'] as String,
      deviceType: json['device_type'] as String,
      fcmToken: json['fcm_token'] as String?,
    );

Map<String, dynamic> _$RegisterPayloadToJson(_RegisterPayload instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'password_confirm': instance.passwordConfirm,
      'full_name': instance.fullName,
      'preferred_language': instance.preferredLanguage,
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'device_type': instance.deviceType,
      'fcm_token': instance.fcmToken,
    };

_LoginPayload _$LoginPayloadFromJson(Map<String, dynamic> json) =>
    _LoginPayload(
      email: json['email'] as String,
      password: json['password'] as String,
      deviceId: json['device_id'] as String,
      deviceName: json['device_name'] as String,
      deviceType: json['device_type'] as String,
      fcmToken: json['fcm_token'] as String?,
    );

Map<String, dynamic> _$LoginPayloadToJson(_LoginPayload instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'device_type': instance.deviceType,
      'fcm_token': instance.fcmToken,
    };
