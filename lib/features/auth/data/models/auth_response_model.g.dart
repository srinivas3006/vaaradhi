// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthResponseModel _$AuthResponseModelFromJson(Map<String, dynamic> json) =>
    _AuthResponseModel(
      data: AuthData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AuthResponseModelToJson(_AuthResponseModel instance) =>
    <String, dynamic>{'data': instance.data};

_AuthData _$AuthDataFromJson(Map<String, dynamic> json) => _AuthData(
  access: json['access'] as String?,
  refresh: json['refresh'] as String?,
  sessionId: json['session_id'] as String?,
  user: json['user'] == null
      ? null
      : UserModel.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuthDataToJson(_AuthData instance) => <String, dynamic>{
  'access': instance.access,
  'refresh': instance.refresh,
  'session_id': instance.sessionId,
  'user': instance.user,
};
