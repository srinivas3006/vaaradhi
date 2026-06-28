// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_articles_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaginatedArticlesResponse {

@JsonKey(readValue: _readResults, defaultValue: []) List<ArticleModel> get results;@JsonKey(readValue: _readPage, defaultValue: 1) int get page;@JsonKey(readValue: _readPageSize, defaultValue: 20) int get pageSize;@JsonKey(readValue: _readTotal) int? get total;
/// Create a copy of PaginatedArticlesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedArticlesResponseCopyWith<PaginatedArticlesResponse> get copyWith => _$PaginatedArticlesResponseCopyWithImpl<PaginatedArticlesResponse>(this as PaginatedArticlesResponse, _$identity);

  /// Serializes this PaginatedArticlesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedArticlesResponse&&const DeepCollectionEquality().equals(other.results, results)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(results),page,pageSize,total);

@override
String toString() {
  return 'PaginatedArticlesResponse(results: $results, page: $page, pageSize: $pageSize, total: $total)';
}


}

/// @nodoc
abstract mixin class $PaginatedArticlesResponseCopyWith<$Res>  {
  factory $PaginatedArticlesResponseCopyWith(PaginatedArticlesResponse value, $Res Function(PaginatedArticlesResponse) _then) = _$PaginatedArticlesResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readResults, defaultValue: []) List<ArticleModel> results,@JsonKey(readValue: _readPage, defaultValue: 1) int page,@JsonKey(readValue: _readPageSize, defaultValue: 20) int pageSize,@JsonKey(readValue: _readTotal) int? total
});




}
/// @nodoc
class _$PaginatedArticlesResponseCopyWithImpl<$Res>
    implements $PaginatedArticlesResponseCopyWith<$Res> {
  _$PaginatedArticlesResponseCopyWithImpl(this._self, this._then);

  final PaginatedArticlesResponse _self;
  final $Res Function(PaginatedArticlesResponse) _then;

/// Create a copy of PaginatedArticlesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,Object? page = null,Object? pageSize = null,Object? total = freezed,}) {
  return _then(_self.copyWith(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<ArticleModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginatedArticlesResponse].
extension PaginatedArticlesResponsePatterns on PaginatedArticlesResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginatedArticlesResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginatedArticlesResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginatedArticlesResponse value)  $default,){
final _that = this;
switch (_that) {
case _PaginatedArticlesResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginatedArticlesResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PaginatedArticlesResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readResults, defaultValue: [])  List<ArticleModel> results, @JsonKey(readValue: _readPage, defaultValue: 1)  int page, @JsonKey(readValue: _readPageSize, defaultValue: 20)  int pageSize, @JsonKey(readValue: _readTotal)  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginatedArticlesResponse() when $default != null:
return $default(_that.results,_that.page,_that.pageSize,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readResults, defaultValue: [])  List<ArticleModel> results, @JsonKey(readValue: _readPage, defaultValue: 1)  int page, @JsonKey(readValue: _readPageSize, defaultValue: 20)  int pageSize, @JsonKey(readValue: _readTotal)  int? total)  $default,) {final _that = this;
switch (_that) {
case _PaginatedArticlesResponse():
return $default(_that.results,_that.page,_that.pageSize,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readResults, defaultValue: [])  List<ArticleModel> results, @JsonKey(readValue: _readPage, defaultValue: 1)  int page, @JsonKey(readValue: _readPageSize, defaultValue: 20)  int pageSize, @JsonKey(readValue: _readTotal)  int? total)?  $default,) {final _that = this;
switch (_that) {
case _PaginatedArticlesResponse() when $default != null:
return $default(_that.results,_that.page,_that.pageSize,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaginatedArticlesResponse implements PaginatedArticlesResponse {
  const _PaginatedArticlesResponse({@JsonKey(readValue: _readResults, defaultValue: []) required final  List<ArticleModel> results, @JsonKey(readValue: _readPage, defaultValue: 1) required this.page, @JsonKey(readValue: _readPageSize, defaultValue: 20) required this.pageSize, @JsonKey(readValue: _readTotal) this.total}): _results = results;
  factory _PaginatedArticlesResponse.fromJson(Map<String, dynamic> json) => _$PaginatedArticlesResponseFromJson(json);

 final  List<ArticleModel> _results;
@override@JsonKey(readValue: _readResults, defaultValue: []) List<ArticleModel> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

@override@JsonKey(readValue: _readPage, defaultValue: 1) final  int page;
@override@JsonKey(readValue: _readPageSize, defaultValue: 20) final  int pageSize;
@override@JsonKey(readValue: _readTotal) final  int? total;

/// Create a copy of PaginatedArticlesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedArticlesResponseCopyWith<_PaginatedArticlesResponse> get copyWith => __$PaginatedArticlesResponseCopyWithImpl<_PaginatedArticlesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaginatedArticlesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedArticlesResponse&&const DeepCollectionEquality().equals(other._results, _results)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_results),page,pageSize,total);

@override
String toString() {
  return 'PaginatedArticlesResponse(results: $results, page: $page, pageSize: $pageSize, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PaginatedArticlesResponseCopyWith<$Res> implements $PaginatedArticlesResponseCopyWith<$Res> {
  factory _$PaginatedArticlesResponseCopyWith(_PaginatedArticlesResponse value, $Res Function(_PaginatedArticlesResponse) _then) = __$PaginatedArticlesResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readResults, defaultValue: []) List<ArticleModel> results,@JsonKey(readValue: _readPage, defaultValue: 1) int page,@JsonKey(readValue: _readPageSize, defaultValue: 20) int pageSize,@JsonKey(readValue: _readTotal) int? total
});




}
/// @nodoc
class __$PaginatedArticlesResponseCopyWithImpl<$Res>
    implements _$PaginatedArticlesResponseCopyWith<$Res> {
  __$PaginatedArticlesResponseCopyWithImpl(this._self, this._then);

  final _PaginatedArticlesResponse _self;
  final $Res Function(_PaginatedArticlesResponse) _then;

/// Create a copy of PaginatedArticlesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,Object? page = null,Object? pageSize = null,Object? total = freezed,}) {
  return _then(_PaginatedArticlesResponse(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<ArticleModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
