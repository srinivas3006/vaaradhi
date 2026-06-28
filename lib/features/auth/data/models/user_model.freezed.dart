// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserModel {

 String? get id; String? get email; String? get mobile;@JsonKey(name: 'full_name') String? get fullName;@JsonKey(name: 'profile_image') String? get profileImage;@JsonKey(name: 'preferred_language') String? get preferredLanguage; String? get theme;@JsonKey(name: 'font_size') int? get fontSize;@JsonKey(name: 'is_contributor') bool get isContributor;@JsonKey(name: 'is_admin') bool get isAdmin;@JsonKey(name: 'created_at') String? get createdAt;
/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserModelCopyWith<UserModel> get copyWith => _$UserModelCopyWithImpl<UserModel>(this as UserModel, _$identity);

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileImage, profileImage) || other.profileImage == profileImage)&&(identical(other.preferredLanguage, preferredLanguage) || other.preferredLanguage == preferredLanguage)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.isContributor, isContributor) || other.isContributor == isContributor)&&(identical(other.isAdmin, isAdmin) || other.isAdmin == isAdmin)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,email,mobile,fullName,profileImage,preferredLanguage,theme,fontSize,isContributor,isAdmin,createdAt);

@override
String toString() {
  return 'UserModel(id: $id, email: $email, mobile: $mobile, fullName: $fullName, profileImage: $profileImage, preferredLanguage: $preferredLanguage, theme: $theme, fontSize: $fontSize, isContributor: $isContributor, isAdmin: $isAdmin, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $UserModelCopyWith<$Res>  {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) _then) = _$UserModelCopyWithImpl;
@useResult
$Res call({
 String? id, String? email, String? mobile,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_image') String? profileImage,@JsonKey(name: 'preferred_language') String? preferredLanguage, String? theme,@JsonKey(name: 'font_size') int? fontSize,@JsonKey(name: 'is_contributor') bool isContributor,@JsonKey(name: 'is_admin') bool isAdmin,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class _$UserModelCopyWithImpl<$Res>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._self, this._then);

  final UserModel _self;
  final $Res Function(UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? email = freezed,Object? mobile = freezed,Object? fullName = freezed,Object? profileImage = freezed,Object? preferredLanguage = freezed,Object? theme = freezed,Object? fontSize = freezed,Object? isContributor = null,Object? isAdmin = null,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,mobile: freezed == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileImage: freezed == profileImage ? _self.profileImage : profileImage // ignore: cast_nullable_to_non_nullable
as String?,preferredLanguage: freezed == preferredLanguage ? _self.preferredLanguage : preferredLanguage // ignore: cast_nullable_to_non_nullable
as String?,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String?,fontSize: freezed == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as int?,isContributor: null == isContributor ? _self.isContributor : isContributor // ignore: cast_nullable_to_non_nullable
as bool,isAdmin: null == isAdmin ? _self.isAdmin : isAdmin // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserModel].
extension UserModelPatterns on UserModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserModel value)  $default,){
final _that = this;
switch (_that) {
case _UserModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? email,  String? mobile, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_image')  String? profileImage, @JsonKey(name: 'preferred_language')  String? preferredLanguage,  String? theme, @JsonKey(name: 'font_size')  int? fontSize, @JsonKey(name: 'is_contributor')  bool isContributor, @JsonKey(name: 'is_admin')  bool isAdmin, @JsonKey(name: 'created_at')  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.id,_that.email,_that.mobile,_that.fullName,_that.profileImage,_that.preferredLanguage,_that.theme,_that.fontSize,_that.isContributor,_that.isAdmin,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? email,  String? mobile, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_image')  String? profileImage, @JsonKey(name: 'preferred_language')  String? preferredLanguage,  String? theme, @JsonKey(name: 'font_size')  int? fontSize, @JsonKey(name: 'is_contributor')  bool isContributor, @JsonKey(name: 'is_admin')  bool isAdmin, @JsonKey(name: 'created_at')  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _UserModel():
return $default(_that.id,_that.email,_that.mobile,_that.fullName,_that.profileImage,_that.preferredLanguage,_that.theme,_that.fontSize,_that.isContributor,_that.isAdmin,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? email,  String? mobile, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_image')  String? profileImage, @JsonKey(name: 'preferred_language')  String? preferredLanguage,  String? theme, @JsonKey(name: 'font_size')  int? fontSize, @JsonKey(name: 'is_contributor')  bool isContributor, @JsonKey(name: 'is_admin')  bool isAdmin, @JsonKey(name: 'created_at')  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.id,_that.email,_that.mobile,_that.fullName,_that.profileImage,_that.preferredLanguage,_that.theme,_that.fontSize,_that.isContributor,_that.isAdmin,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserModel implements UserModel {
  const _UserModel({this.id, this.email, this.mobile, @JsonKey(name: 'full_name') this.fullName, @JsonKey(name: 'profile_image') this.profileImage, @JsonKey(name: 'preferred_language') this.preferredLanguage, this.theme, @JsonKey(name: 'font_size') this.fontSize, @JsonKey(name: 'is_contributor') this.isContributor = false, @JsonKey(name: 'is_admin') this.isAdmin = false, @JsonKey(name: 'created_at') this.createdAt});
  factory _UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

@override final  String? id;
@override final  String? email;
@override final  String? mobile;
@override@JsonKey(name: 'full_name') final  String? fullName;
@override@JsonKey(name: 'profile_image') final  String? profileImage;
@override@JsonKey(name: 'preferred_language') final  String? preferredLanguage;
@override final  String? theme;
@override@JsonKey(name: 'font_size') final  int? fontSize;
@override@JsonKey(name: 'is_contributor') final  bool isContributor;
@override@JsonKey(name: 'is_admin') final  bool isAdmin;
@override@JsonKey(name: 'created_at') final  String? createdAt;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserModelCopyWith<_UserModel> get copyWith => __$UserModelCopyWithImpl<_UserModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileImage, profileImage) || other.profileImage == profileImage)&&(identical(other.preferredLanguage, preferredLanguage) || other.preferredLanguage == preferredLanguage)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.isContributor, isContributor) || other.isContributor == isContributor)&&(identical(other.isAdmin, isAdmin) || other.isAdmin == isAdmin)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,email,mobile,fullName,profileImage,preferredLanguage,theme,fontSize,isContributor,isAdmin,createdAt);

@override
String toString() {
  return 'UserModel(id: $id, email: $email, mobile: $mobile, fullName: $fullName, profileImage: $profileImage, preferredLanguage: $preferredLanguage, theme: $theme, fontSize: $fontSize, isContributor: $isContributor, isAdmin: $isAdmin, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$UserModelCopyWith<$Res> implements $UserModelCopyWith<$Res> {
  factory _$UserModelCopyWith(_UserModel value, $Res Function(_UserModel) _then) = __$UserModelCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? email, String? mobile,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_image') String? profileImage,@JsonKey(name: 'preferred_language') String? preferredLanguage, String? theme,@JsonKey(name: 'font_size') int? fontSize,@JsonKey(name: 'is_contributor') bool isContributor,@JsonKey(name: 'is_admin') bool isAdmin,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class __$UserModelCopyWithImpl<$Res>
    implements _$UserModelCopyWith<$Res> {
  __$UserModelCopyWithImpl(this._self, this._then);

  final _UserModel _self;
  final $Res Function(_UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? email = freezed,Object? mobile = freezed,Object? fullName = freezed,Object? profileImage = freezed,Object? preferredLanguage = freezed,Object? theme = freezed,Object? fontSize = freezed,Object? isContributor = null,Object? isAdmin = null,Object? createdAt = freezed,}) {
  return _then(_UserModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,mobile: freezed == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileImage: freezed == profileImage ? _self.profileImage : profileImage // ignore: cast_nullable_to_non_nullable
as String?,preferredLanguage: freezed == preferredLanguage ? _self.preferredLanguage : preferredLanguage // ignore: cast_nullable_to_non_nullable
as String?,theme: freezed == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String?,fontSize: freezed == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as int?,isContributor: null == isContributor ? _self.isContributor : isContributor // ignore: cast_nullable_to_non_nullable
as bool,isAdmin: null == isAdmin ? _self.isAdmin : isAdmin // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
