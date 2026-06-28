// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'token_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RegisterPayload {

 String get email; String get password;@JsonKey(name: 'password_confirm') String get passwordConfirm;@JsonKey(name: 'full_name') String get fullName;@JsonKey(name: 'preferred_language') String get preferredLanguage;@JsonKey(name: 'device_id') String get deviceId;@JsonKey(name: 'device_name') String get deviceName;@JsonKey(name: 'device_type') String get deviceType;@JsonKey(name: 'fcm_token') String? get fcmToken;
/// Create a copy of RegisterPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterPayloadCopyWith<RegisterPayload> get copyWith => _$RegisterPayloadCopyWithImpl<RegisterPayload>(this as RegisterPayload, _$identity);

  /// Serializes this RegisterPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterPayload&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordConfirm, passwordConfirm) || other.passwordConfirm == passwordConfirm)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.preferredLanguage, preferredLanguage) || other.preferredLanguage == preferredLanguage)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.deviceType, deviceType) || other.deviceType == deviceType)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,email,password,passwordConfirm,fullName,preferredLanguage,deviceId,deviceName,deviceType,fcmToken);

@override
String toString() {
  return 'RegisterPayload(email: $email, password: $password, passwordConfirm: $passwordConfirm, fullName: $fullName, preferredLanguage: $preferredLanguage, deviceId: $deviceId, deviceName: $deviceName, deviceType: $deviceType, fcmToken: $fcmToken)';
}


}

/// @nodoc
abstract mixin class $RegisterPayloadCopyWith<$Res>  {
  factory $RegisterPayloadCopyWith(RegisterPayload value, $Res Function(RegisterPayload) _then) = _$RegisterPayloadCopyWithImpl;
@useResult
$Res call({
 String email, String password,@JsonKey(name: 'password_confirm') String passwordConfirm,@JsonKey(name: 'full_name') String fullName,@JsonKey(name: 'preferred_language') String preferredLanguage,@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'device_name') String deviceName,@JsonKey(name: 'device_type') String deviceType,@JsonKey(name: 'fcm_token') String? fcmToken
});




}
/// @nodoc
class _$RegisterPayloadCopyWithImpl<$Res>
    implements $RegisterPayloadCopyWith<$Res> {
  _$RegisterPayloadCopyWithImpl(this._self, this._then);

  final RegisterPayload _self;
  final $Res Function(RegisterPayload) _then;

/// Create a copy of RegisterPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? password = null,Object? passwordConfirm = null,Object? fullName = null,Object? preferredLanguage = null,Object? deviceId = null,Object? deviceName = null,Object? deviceType = null,Object? fcmToken = freezed,}) {
  return _then(_self.copyWith(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,passwordConfirm: null == passwordConfirm ? _self.passwordConfirm : passwordConfirm // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,preferredLanguage: null == preferredLanguage ? _self.preferredLanguage : preferredLanguage // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterPayload].
extension RegisterPayloadPatterns on RegisterPayload {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterPayload() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterPayload value)  $default,){
final _that = this;
switch (_that) {
case _RegisterPayload():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterPayload value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterPayload() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  String password, @JsonKey(name: 'password_confirm')  String passwordConfirm, @JsonKey(name: 'full_name')  String fullName, @JsonKey(name: 'preferred_language')  String preferredLanguage, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterPayload() when $default != null:
return $default(_that.email,_that.password,_that.passwordConfirm,_that.fullName,_that.preferredLanguage,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  String password, @JsonKey(name: 'password_confirm')  String passwordConfirm, @JsonKey(name: 'full_name')  String fullName, @JsonKey(name: 'preferred_language')  String preferredLanguage, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)  $default,) {final _that = this;
switch (_that) {
case _RegisterPayload():
return $default(_that.email,_that.password,_that.passwordConfirm,_that.fullName,_that.preferredLanguage,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  String password, @JsonKey(name: 'password_confirm')  String passwordConfirm, @JsonKey(name: 'full_name')  String fullName, @JsonKey(name: 'preferred_language')  String preferredLanguage, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)?  $default,) {final _that = this;
switch (_that) {
case _RegisterPayload() when $default != null:
return $default(_that.email,_that.password,_that.passwordConfirm,_that.fullName,_that.preferredLanguage,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterPayload implements RegisterPayload {
  const _RegisterPayload({required this.email, required this.password, @JsonKey(name: 'password_confirm') required this.passwordConfirm, @JsonKey(name: 'full_name') required this.fullName, @JsonKey(name: 'preferred_language') required this.preferredLanguage, @JsonKey(name: 'device_id') required this.deviceId, @JsonKey(name: 'device_name') required this.deviceName, @JsonKey(name: 'device_type') required this.deviceType, @JsonKey(name: 'fcm_token') this.fcmToken});
  factory _RegisterPayload.fromJson(Map<String, dynamic> json) => _$RegisterPayloadFromJson(json);

@override final  String email;
@override final  String password;
@override@JsonKey(name: 'password_confirm') final  String passwordConfirm;
@override@JsonKey(name: 'full_name') final  String fullName;
@override@JsonKey(name: 'preferred_language') final  String preferredLanguage;
@override@JsonKey(name: 'device_id') final  String deviceId;
@override@JsonKey(name: 'device_name') final  String deviceName;
@override@JsonKey(name: 'device_type') final  String deviceType;
@override@JsonKey(name: 'fcm_token') final  String? fcmToken;

/// Create a copy of RegisterPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterPayloadCopyWith<_RegisterPayload> get copyWith => __$RegisterPayloadCopyWithImpl<_RegisterPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterPayload&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordConfirm, passwordConfirm) || other.passwordConfirm == passwordConfirm)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.preferredLanguage, preferredLanguage) || other.preferredLanguage == preferredLanguage)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.deviceType, deviceType) || other.deviceType == deviceType)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,email,password,passwordConfirm,fullName,preferredLanguage,deviceId,deviceName,deviceType,fcmToken);

@override
String toString() {
  return 'RegisterPayload(email: $email, password: $password, passwordConfirm: $passwordConfirm, fullName: $fullName, preferredLanguage: $preferredLanguage, deviceId: $deviceId, deviceName: $deviceName, deviceType: $deviceType, fcmToken: $fcmToken)';
}


}

/// @nodoc
abstract mixin class _$RegisterPayloadCopyWith<$Res> implements $RegisterPayloadCopyWith<$Res> {
  factory _$RegisterPayloadCopyWith(_RegisterPayload value, $Res Function(_RegisterPayload) _then) = __$RegisterPayloadCopyWithImpl;
@override @useResult
$Res call({
 String email, String password,@JsonKey(name: 'password_confirm') String passwordConfirm,@JsonKey(name: 'full_name') String fullName,@JsonKey(name: 'preferred_language') String preferredLanguage,@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'device_name') String deviceName,@JsonKey(name: 'device_type') String deviceType,@JsonKey(name: 'fcm_token') String? fcmToken
});




}
/// @nodoc
class __$RegisterPayloadCopyWithImpl<$Res>
    implements _$RegisterPayloadCopyWith<$Res> {
  __$RegisterPayloadCopyWithImpl(this._self, this._then);

  final _RegisterPayload _self;
  final $Res Function(_RegisterPayload) _then;

/// Create a copy of RegisterPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,Object? passwordConfirm = null,Object? fullName = null,Object? preferredLanguage = null,Object? deviceId = null,Object? deviceName = null,Object? deviceType = null,Object? fcmToken = freezed,}) {
  return _then(_RegisterPayload(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,passwordConfirm: null == passwordConfirm ? _self.passwordConfirm : passwordConfirm // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,preferredLanguage: null == preferredLanguage ? _self.preferredLanguage : preferredLanguage // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LoginPayload {

 String get email; String get password;@JsonKey(name: 'device_id') String get deviceId;@JsonKey(name: 'device_name') String get deviceName;@JsonKey(name: 'device_type') String get deviceType;@JsonKey(name: 'fcm_token') String? get fcmToken;
/// Create a copy of LoginPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginPayloadCopyWith<LoginPayload> get copyWith => _$LoginPayloadCopyWithImpl<LoginPayload>(this as LoginPayload, _$identity);

  /// Serializes this LoginPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginPayload&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.deviceType, deviceType) || other.deviceType == deviceType)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,email,password,deviceId,deviceName,deviceType,fcmToken);

@override
String toString() {
  return 'LoginPayload(email: $email, password: $password, deviceId: $deviceId, deviceName: $deviceName, deviceType: $deviceType, fcmToken: $fcmToken)';
}


}

/// @nodoc
abstract mixin class $LoginPayloadCopyWith<$Res>  {
  factory $LoginPayloadCopyWith(LoginPayload value, $Res Function(LoginPayload) _then) = _$LoginPayloadCopyWithImpl;
@useResult
$Res call({
 String email, String password,@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'device_name') String deviceName,@JsonKey(name: 'device_type') String deviceType,@JsonKey(name: 'fcm_token') String? fcmToken
});




}
/// @nodoc
class _$LoginPayloadCopyWithImpl<$Res>
    implements $LoginPayloadCopyWith<$Res> {
  _$LoginPayloadCopyWithImpl(this._self, this._then);

  final LoginPayload _self;
  final $Res Function(LoginPayload) _then;

/// Create a copy of LoginPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? password = null,Object? deviceId = null,Object? deviceName = null,Object? deviceType = null,Object? fcmToken = freezed,}) {
  return _then(_self.copyWith(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginPayload].
extension LoginPayloadPatterns on LoginPayload {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginPayload() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginPayload value)  $default,){
final _that = this;
switch (_that) {
case _LoginPayload():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginPayload value)?  $default,){
final _that = this;
switch (_that) {
case _LoginPayload() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  String password, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginPayload() when $default != null:
return $default(_that.email,_that.password,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  String password, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)  $default,) {final _that = this;
switch (_that) {
case _LoginPayload():
return $default(_that.email,_that.password,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  String password, @JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'device_name')  String deviceName, @JsonKey(name: 'device_type')  String deviceType, @JsonKey(name: 'fcm_token')  String? fcmToken)?  $default,) {final _that = this;
switch (_that) {
case _LoginPayload() when $default != null:
return $default(_that.email,_that.password,_that.deviceId,_that.deviceName,_that.deviceType,_that.fcmToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoginPayload implements LoginPayload {
  const _LoginPayload({required this.email, required this.password, @JsonKey(name: 'device_id') required this.deviceId, @JsonKey(name: 'device_name') required this.deviceName, @JsonKey(name: 'device_type') required this.deviceType, @JsonKey(name: 'fcm_token') this.fcmToken});
  factory _LoginPayload.fromJson(Map<String, dynamic> json) => _$LoginPayloadFromJson(json);

@override final  String email;
@override final  String password;
@override@JsonKey(name: 'device_id') final  String deviceId;
@override@JsonKey(name: 'device_name') final  String deviceName;
@override@JsonKey(name: 'device_type') final  String deviceType;
@override@JsonKey(name: 'fcm_token') final  String? fcmToken;

/// Create a copy of LoginPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginPayloadCopyWith<_LoginPayload> get copyWith => __$LoginPayloadCopyWithImpl<_LoginPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginPayload&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.deviceType, deviceType) || other.deviceType == deviceType)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,email,password,deviceId,deviceName,deviceType,fcmToken);

@override
String toString() {
  return 'LoginPayload(email: $email, password: $password, deviceId: $deviceId, deviceName: $deviceName, deviceType: $deviceType, fcmToken: $fcmToken)';
}


}

/// @nodoc
abstract mixin class _$LoginPayloadCopyWith<$Res> implements $LoginPayloadCopyWith<$Res> {
  factory _$LoginPayloadCopyWith(_LoginPayload value, $Res Function(_LoginPayload) _then) = __$LoginPayloadCopyWithImpl;
@override @useResult
$Res call({
 String email, String password,@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'device_name') String deviceName,@JsonKey(name: 'device_type') String deviceType,@JsonKey(name: 'fcm_token') String? fcmToken
});




}
/// @nodoc
class __$LoginPayloadCopyWithImpl<$Res>
    implements _$LoginPayloadCopyWith<$Res> {
  __$LoginPayloadCopyWithImpl(this._self, this._then);

  final _LoginPayload _self;
  final $Res Function(_LoginPayload) _then;

/// Create a copy of LoginPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,Object? deviceId = null,Object? deviceName = null,Object? deviceType = null,Object? fcmToken = freezed,}) {
  return _then(_LoginPayload(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
