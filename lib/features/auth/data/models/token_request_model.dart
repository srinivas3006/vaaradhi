import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_request_model.freezed.dart';
part 'token_request_model.g.dart';

@freezed
abstract class RegisterPayload with _$RegisterPayload {
  const factory RegisterPayload({
    required String email,
    required String password,
    @JsonKey(name: 'password_confirm') required String passwordConfirm,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'preferred_language') required String preferredLanguage,
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'device_name') required String deviceName,
    @JsonKey(name: 'device_type') required String deviceType,
    @JsonKey(name: 'fcm_token') String? fcmToken,
  }) = _RegisterPayload;

  factory RegisterPayload.fromJson(Map<String, dynamic> json) => _$RegisterPayloadFromJson(json);
}

@freezed
abstract class LoginPayload with _$LoginPayload {
  const factory LoginPayload({
    required String email,
    required String password,
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'device_name') required String deviceName,
    @JsonKey(name: 'device_type') required String deviceType,
    @JsonKey(name: 'fcm_token') String? fcmToken,
  }) = _LoginPayload;

  factory LoginPayload.fromJson(Map<String, dynamic> json) => _$LoginPayloadFromJson(json);
}
