// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'epaper_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EpaperModel {

 String get id;@JsonKey(readValue: _readSlug) String get slug; String get title;@JsonKey(name: 'published_at') DateTime? get publishedAt;@JsonKey(readValue: _readPdfUrl) String? get pdfUrl;@JsonKey(readValue: _readThumbnailUrl) String? get thumbnailUrl;@JsonKey(readValue: _readPages) List<String>? get pages;
/// Create a copy of EpaperModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EpaperModelCopyWith<EpaperModel> get copyWith => _$EpaperModelCopyWithImpl<EpaperModel>(this as EpaperModel, _$identity);

  /// Serializes this EpaperModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EpaperModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&const DeepCollectionEquality().equals(other.pages, pages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,publishedAt,pdfUrl,thumbnailUrl,const DeepCollectionEquality().hash(pages));

@override
String toString() {
  return 'EpaperModel(id: $id, slug: $slug, title: $title, publishedAt: $publishedAt, pdfUrl: $pdfUrl, thumbnailUrl: $thumbnailUrl, pages: $pages)';
}


}

/// @nodoc
abstract mixin class $EpaperModelCopyWith<$Res>  {
  factory $EpaperModelCopyWith(EpaperModel value, $Res Function(EpaperModel) _then) = _$EpaperModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(readValue: _readPdfUrl) String? pdfUrl,@JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,@JsonKey(readValue: _readPages) List<String>? pages
});




}
/// @nodoc
class _$EpaperModelCopyWithImpl<$Res>
    implements $EpaperModelCopyWith<$Res> {
  _$EpaperModelCopyWithImpl(this._self, this._then);

  final EpaperModel _self;
  final $Res Function(EpaperModel) _then;

/// Create a copy of EpaperModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? publishedAt = freezed,Object? pdfUrl = freezed,Object? thumbnailUrl = freezed,Object? pages = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,pages: freezed == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [EpaperModel].
extension EpaperModelPatterns on EpaperModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EpaperModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EpaperModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EpaperModel value)  $default,){
final _that = this;
switch (_that) {
case _EpaperModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EpaperModel value)?  $default,){
final _that = this;
switch (_that) {
case _EpaperModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readPdfUrl)  String? pdfUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(readValue: _readPages)  List<String>? pages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EpaperModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.publishedAt,_that.pdfUrl,_that.thumbnailUrl,_that.pages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readPdfUrl)  String? pdfUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(readValue: _readPages)  List<String>? pages)  $default,) {final _that = this;
switch (_that) {
case _EpaperModel():
return $default(_that.id,_that.slug,_that.title,_that.publishedAt,_that.pdfUrl,_that.thumbnailUrl,_that.pages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readPdfUrl)  String? pdfUrl, @JsonKey(readValue: _readThumbnailUrl)  String? thumbnailUrl, @JsonKey(readValue: _readPages)  List<String>? pages)?  $default,) {final _that = this;
switch (_that) {
case _EpaperModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.publishedAt,_that.pdfUrl,_that.thumbnailUrl,_that.pages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EpaperModel implements EpaperModel {
  const _EpaperModel({required this.id, @JsonKey(readValue: _readSlug) required this.slug, required this.title, @JsonKey(name: 'published_at') this.publishedAt, @JsonKey(readValue: _readPdfUrl) this.pdfUrl, @JsonKey(readValue: _readThumbnailUrl) this.thumbnailUrl, @JsonKey(readValue: _readPages) final  List<String>? pages}): _pages = pages;
  factory _EpaperModel.fromJson(Map<String, dynamic> json) => _$EpaperModelFromJson(json);

@override final  String id;
@override@JsonKey(readValue: _readSlug) final  String slug;
@override final  String title;
@override@JsonKey(name: 'published_at') final  DateTime? publishedAt;
@override@JsonKey(readValue: _readPdfUrl) final  String? pdfUrl;
@override@JsonKey(readValue: _readThumbnailUrl) final  String? thumbnailUrl;
 final  List<String>? _pages;
@override@JsonKey(readValue: _readPages) List<String>? get pages {
  final value = _pages;
  if (value == null) return null;
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of EpaperModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EpaperModelCopyWith<_EpaperModel> get copyWith => __$EpaperModelCopyWithImpl<_EpaperModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EpaperModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EpaperModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&const DeepCollectionEquality().equals(other._pages, _pages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,publishedAt,pdfUrl,thumbnailUrl,const DeepCollectionEquality().hash(_pages));

@override
String toString() {
  return 'EpaperModel(id: $id, slug: $slug, title: $title, publishedAt: $publishedAt, pdfUrl: $pdfUrl, thumbnailUrl: $thumbnailUrl, pages: $pages)';
}


}

/// @nodoc
abstract mixin class _$EpaperModelCopyWith<$Res> implements $EpaperModelCopyWith<$Res> {
  factory _$EpaperModelCopyWith(_EpaperModel value, $Res Function(_EpaperModel) _then) = __$EpaperModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(readValue: _readPdfUrl) String? pdfUrl,@JsonKey(readValue: _readThumbnailUrl) String? thumbnailUrl,@JsonKey(readValue: _readPages) List<String>? pages
});




}
/// @nodoc
class __$EpaperModelCopyWithImpl<$Res>
    implements _$EpaperModelCopyWith<$Res> {
  __$EpaperModelCopyWithImpl(this._self, this._then);

  final _EpaperModel _self;
  final $Res Function(_EpaperModel) _then;

/// Create a copy of EpaperModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? publishedAt = freezed,Object? pdfUrl = freezed,Object? thumbnailUrl = freezed,Object? pages = freezed,}) {
  return _then(_EpaperModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,pages: freezed == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
