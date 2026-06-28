// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reel_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReelModel {

 String get id;@JsonKey(readValue: _readSlug) String get slug; String get title; String? get description;@JsonKey(readValue: _readVideoUrl) String get videoUrl;@JsonKey(readValue: _readThumbnailUrl) String? get thumbnailUrl;@JsonKey(name: 'views_count') int? get viewsCount;@JsonKey(name: 'likes_count') int? get likesCount;
/// Create a copy of ReelModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReelModelCopyWith<ReelModel> get copyWith => _$ReelModelCopyWithImpl<ReelModel>(this as ReelModel, _$identity);

  /// Serializes this ReelModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReelModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.viewsCount, viewsCount) || other.viewsCount == viewsCount)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,description,videoUrl,thumbnailUrl,viewsCount,likesCount);

@override
String toString() {
  return 'ReelModel(id: $id, slug: $slug, title: $title, description: $description, videoUrl: $videoUrl, thumbnailUrl: $thumbnailUrl, viewsCount: $viewsCount, likesCount: $likesCount)';
}


}

/// @nodoc
abstract mixin class $ReelModelCopyWith<$Res>  {
  factory $ReelModelCopyWith(ReelModel value, $Res Function(ReelModel) _then) = _$ReelModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title, String? description,@JsonKey(readValue: _readVideoUrl) String videoUrl,@JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,@JsonKey(name: 'views_count') int? viewsCount,@JsonKey(name: 'likes_count') int? likesCount
});




}
/// @nodoc
class _$ReelModelCopyWithImpl<$Res>
    implements $ReelModelCopyWith<$Res> {
  _$ReelModelCopyWithImpl(this._self, this._then);

  final ReelModel _self;
  final $Res Function(ReelModel) _then;

/// Create a copy of ReelModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = freezed,Object? videoUrl = null,Object? thumbnailUrl = freezed,Object? viewsCount = freezed,Object? likesCount = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,viewsCount: freezed == viewsCount ? _self.viewsCount : viewsCount // ignore: cast_nullable_to_non_nullable
as int?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReelModel].
extension ReelModelPatterns on ReelModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReelModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReelModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReelModel value)  $default,){
final _that = this;
switch (_that) {
case _ReelModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReelModel value)?  $default,){
final _that = this;
switch (_that) {
case _ReelModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title,  String? description, @JsonKey(readValue: _readVideoUrl)  String videoUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(name: 'views_count')  int? viewsCount, @JsonKey(name: 'likes_count')  int? likesCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReelModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.videoUrl,_that.thumbnailUrl,_that.viewsCount,_that.likesCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title,  String? description, @JsonKey(readValue: _readVideoUrl)  String videoUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(name: 'views_count')  int? viewsCount, @JsonKey(name: 'likes_count')  int? likesCount)  $default,) {final _that = this;
switch (_that) {
case _ReelModel():
return $default(_that.id,_that.slug,_that.title,_that.description,_that.videoUrl,_that.thumbnailUrl,_that.viewsCount,_that.likesCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title,  String? description, @JsonKey(readValue: _readVideoUrl)  String videoUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(name: 'views_count')  int? viewsCount, @JsonKey(name: 'likes_count')  int? likesCount)?  $default,) {final _that = this;
switch (_that) {
case _ReelModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.description,_that.videoUrl,_that.thumbnailUrl,_that.viewsCount,_that.likesCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReelModel implements ReelModel {
  const _ReelModel({required this.id, @JsonKey(readValue: _readSlug) required this.slug, required this.title, this.description, @JsonKey(readValue: _readVideoUrl) required this.videoUrl, @JsonKey(readValue: _readThumbnailUrl) this.thumbnailUrl, @JsonKey(name: 'views_count') this.viewsCount, @JsonKey(name: 'likes_count') this.likesCount});
  factory _ReelModel.fromJson(Map<String, dynamic> json) => _$ReelModelFromJson(json);

@override final  String id;
@override@JsonKey(readValue: _readSlug) final  String slug;
@override final  String title;
@override final  String? description;
@override@JsonKey(readValue: _readVideoUrl) final  String videoUrl;
@override@JsonKey(readValue: _readThumbnailUrl) final  String? thumbnailUrl;
@override@JsonKey(name: 'views_count') final  int? viewsCount;
@override@JsonKey(name: 'likes_count') final  int? likesCount;

/// Create a copy of ReelModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReelModelCopyWith<_ReelModel> get copyWith => __$ReelModelCopyWithImpl<_ReelModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReelModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReelModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.viewsCount, viewsCount) || other.viewsCount == viewsCount)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,description,videoUrl,thumbnailUrl,viewsCount,likesCount);

@override
String toString() {
  return 'ReelModel(id: $id, slug: $slug, title: $title, description: $description, videoUrl: $videoUrl, thumbnailUrl: $thumbnailUrl, viewsCount: $viewsCount, likesCount: $likesCount)';
}


}

/// @nodoc
abstract mixin class _$ReelModelCopyWith<$Res> implements $ReelModelCopyWith<$Res> {
  factory _$ReelModelCopyWith(_ReelModel value, $Res Function(_ReelModel) _then) = __$ReelModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title, String? description,@JsonKey(readValue: _readVideoUrl) String videoUrl,@JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,@JsonKey(name: 'views_count') int? viewsCount,@JsonKey(name: 'likes_count') int? likesCount
});




}
/// @nodoc
class __$ReelModelCopyWithImpl<$Res>
    implements _$ReelModelCopyWith<$Res> {
  __$ReelModelCopyWithImpl(this._self, this._then);

  final _ReelModel _self;
  final $Res Function(_ReelModel) _then;

/// Create a copy of ReelModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? description = freezed,Object? videoUrl = null,Object? thumbnailUrl = freezed,Object? viewsCount = freezed,Object? likesCount = freezed,}) {
  return _then(_ReelModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,viewsCount: freezed == viewsCount ? _self.viewsCount : viewsCount // ignore: cast_nullable_to_non_nullable
as int?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
