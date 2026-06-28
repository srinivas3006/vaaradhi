// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'article_detail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ArticleDetailModel {

 String get id;@JsonKey(readValue: _readSlug) String get slug; String get title;@JsonKey(readValue: _readExcerpt) String? get summary;@JsonKey(readValue: _readContent) String? get content;@JsonKey(readValue: _readImageUrl) String? get thumbnailUrl;@JsonKey(readValue: _readAuthor) String? get authorName;@JsonKey(name: 'source_name') String? get sourceName;@JsonKey(name: 'published_at') DateTime? get publishedAt;@JsonKey(readValue: _readReadTime) int? get readTimeMinutes;@JsonKey(name: 'is_bookmarked', defaultValue: false) bool get isBookmarked;@JsonKey(readValue: _readTags, defaultValue: []) List<String> get tags;@JsonKey(readValue: _readCategorySlug) String? get categorySlug;
/// Create a copy of ArticleDetailModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleDetailModelCopyWith<ArticleDetailModel> get copyWith => _$ArticleDetailModelCopyWithImpl<ArticleDetailModel>(this as ArticleDetailModel, _$identity);

  /// Serializes this ArticleDetailModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticleDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.content, content) || other.content == content)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.sourceName, sourceName) || other.sourceName == sourceName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.readTimeMinutes, readTimeMinutes) || other.readTimeMinutes == readTimeMinutes)&&(identical(other.isBookmarked, isBookmarked) || other.isBookmarked == isBookmarked)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,summary,content,thumbnailUrl,authorName,sourceName,publishedAt,readTimeMinutes,isBookmarked,const DeepCollectionEquality().hash(tags),categorySlug);

@override
String toString() {
  return 'ArticleDetailModel(id: $id, slug: $slug, title: $title, summary: $summary, content: $content, thumbnailUrl: $thumbnailUrl, authorName: $authorName, sourceName: $sourceName, publishedAt: $publishedAt, readTimeMinutes: $readTimeMinutes, isBookmarked: $isBookmarked, tags: $tags, categorySlug: $categorySlug)';
}


}

/// @nodoc
abstract mixin class $ArticleDetailModelCopyWith<$Res>  {
  factory $ArticleDetailModelCopyWith(ArticleDetailModel value, $Res Function(ArticleDetailModel) _then) = _$ArticleDetailModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title,@JsonKey(readValue: _readExcerpt) String? summary,@JsonKey(readValue: _readContent) String? content,@JsonKey(readValue: _readImageUrl) String? thumbnailUrl,@JsonKey(readValue: _readAuthor) String? authorName,@JsonKey(name: 'source_name') String? sourceName,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(readValue: _readReadTime) int? readTimeMinutes,@JsonKey(name: 'is_bookmarked', defaultValue: false) bool isBookmarked,@JsonKey(readValue: _readTags, defaultValue: []) List<String> tags,@JsonKey(readValue: _readCategorySlug) String? categorySlug
});




}
/// @nodoc
class _$ArticleDetailModelCopyWithImpl<$Res>
    implements $ArticleDetailModelCopyWith<$Res> {
  _$ArticleDetailModelCopyWithImpl(this._self, this._then);

  final ArticleDetailModel _self;
  final $Res Function(ArticleDetailModel) _then;

/// Create a copy of ArticleDetailModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? summary = freezed,Object? content = freezed,Object? thumbnailUrl = freezed,Object? authorName = freezed,Object? sourceName = freezed,Object? publishedAt = freezed,Object? readTimeMinutes = freezed,Object? isBookmarked = null,Object? tags = null,Object? categorySlug = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,sourceName: freezed == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,readTimeMinutes: freezed == readTimeMinutes ? _self.readTimeMinutes : readTimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,isBookmarked: null == isBookmarked ? _self.isBookmarked : isBookmarked // ignore: cast_nullable_to_non_nullable
as bool,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ArticleDetailModel].
extension ArticleDetailModelPatterns on ArticleDetailModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArticleDetailModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticleDetailModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArticleDetailModel value)  $default,){
final _that = this;
switch (_that) {
case _ArticleDetailModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArticleDetailModel value)?  $default,){
final _that = this;
switch (_that) {
case _ArticleDetailModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(readValue: _readExcerpt)  String? summary, @JsonKey(readValue: _readContent)  String? content, @JsonKey(readValue: _readImageUrl)  String? thumbnailUrl, @JsonKey(readValue: _readAuthor)  String? authorName, @JsonKey(name: 'source_name')  String? sourceName, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readReadTime)  int? readTimeMinutes, @JsonKey(name: 'is_bookmarked', defaultValue: false)  bool isBookmarked, @JsonKey(readValue: _readTags, defaultValue: [])  List<String> tags, @JsonKey(readValue: _readCategorySlug)  String? categorySlug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticleDetailModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.summary,_that.content,_that.thumbnailUrl,_that.authorName,_that.sourceName,_that.publishedAt,_that.readTimeMinutes,_that.isBookmarked,_that.tags,_that.categorySlug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(readValue: _readExcerpt)  String? summary, @JsonKey(readValue: _readContent)  String? content, @JsonKey(readValue: _readImageUrl)  String? thumbnailUrl, @JsonKey(readValue: _readAuthor)  String? authorName, @JsonKey(name: 'source_name')  String? sourceName, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readReadTime)  int? readTimeMinutes, @JsonKey(name: 'is_bookmarked', defaultValue: false)  bool isBookmarked, @JsonKey(readValue: _readTags, defaultValue: [])  List<String> tags, @JsonKey(readValue: _readCategorySlug)  String? categorySlug)  $default,) {final _that = this;
switch (_that) {
case _ArticleDetailModel():
return $default(_that.id,_that.slug,_that.title,_that.summary,_that.content,_that.thumbnailUrl,_that.authorName,_that.sourceName,_that.publishedAt,_that.readTimeMinutes,_that.isBookmarked,_that.tags,_that.categorySlug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(readValue: _readSlug)  String slug,  String title, @JsonKey(readValue: _readExcerpt)  String? summary, @JsonKey(readValue: _readContent)  String? content, @JsonKey(readValue: _readImageUrl)  String? thumbnailUrl, @JsonKey(readValue: _readAuthor)  String? authorName, @JsonKey(name: 'source_name')  String? sourceName, @JsonKey(name: 'published_at')  DateTime? publishedAt, @JsonKey(readValue: _readReadTime)  int? readTimeMinutes, @JsonKey(name: 'is_bookmarked', defaultValue: false)  bool isBookmarked, @JsonKey(readValue: _readTags, defaultValue: [])  List<String> tags, @JsonKey(readValue: _readCategorySlug)  String? categorySlug)?  $default,) {final _that = this;
switch (_that) {
case _ArticleDetailModel() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.summary,_that.content,_that.thumbnailUrl,_that.authorName,_that.sourceName,_that.publishedAt,_that.readTimeMinutes,_that.isBookmarked,_that.tags,_that.categorySlug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ArticleDetailModel implements ArticleDetailModel {
  const _ArticleDetailModel({required this.id, @JsonKey(readValue: _readSlug) required this.slug, required this.title, @JsonKey(readValue: _readExcerpt) this.summary, @JsonKey(readValue: _readContent) this.content, @JsonKey(readValue: _readImageUrl) this.thumbnailUrl, @JsonKey(readValue: _readAuthor) this.authorName, @JsonKey(name: 'source_name') this.sourceName, @JsonKey(name: 'published_at') this.publishedAt, @JsonKey(readValue: _readReadTime) this.readTimeMinutes, @JsonKey(name: 'is_bookmarked', defaultValue: false) required this.isBookmarked, @JsonKey(readValue: _readTags, defaultValue: []) required final  List<String> tags, @JsonKey(readValue: _readCategorySlug) this.categorySlug}): _tags = tags;
  factory _ArticleDetailModel.fromJson(Map<String, dynamic> json) => _$ArticleDetailModelFromJson(json);

@override final  String id;
@override@JsonKey(readValue: _readSlug) final  String slug;
@override final  String title;
@override@JsonKey(readValue: _readExcerpt) final  String? summary;
@override@JsonKey(readValue: _readContent) final  String? content;
@override@JsonKey(readValue: _readImageUrl) final  String? thumbnailUrl;
@override@JsonKey(readValue: _readAuthor) final  String? authorName;
@override@JsonKey(name: 'source_name') final  String? sourceName;
@override@JsonKey(name: 'published_at') final  DateTime? publishedAt;
@override@JsonKey(readValue: _readReadTime) final  int? readTimeMinutes;
@override@JsonKey(name: 'is_bookmarked', defaultValue: false) final  bool isBookmarked;
 final  List<String> _tags;
@override@JsonKey(readValue: _readTags, defaultValue: []) List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(readValue: _readCategorySlug) final  String? categorySlug;

/// Create a copy of ArticleDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleDetailModelCopyWith<_ArticleDetailModel> get copyWith => __$ArticleDetailModelCopyWithImpl<_ArticleDetailModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ArticleDetailModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticleDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.content, content) || other.content == content)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.sourceName, sourceName) || other.sourceName == sourceName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.readTimeMinutes, readTimeMinutes) || other.readTimeMinutes == readTimeMinutes)&&(identical(other.isBookmarked, isBookmarked) || other.isBookmarked == isBookmarked)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,summary,content,thumbnailUrl,authorName,sourceName,publishedAt,readTimeMinutes,isBookmarked,const DeepCollectionEquality().hash(_tags),categorySlug);

@override
String toString() {
  return 'ArticleDetailModel(id: $id, slug: $slug, title: $title, summary: $summary, content: $content, thumbnailUrl: $thumbnailUrl, authorName: $authorName, sourceName: $sourceName, publishedAt: $publishedAt, readTimeMinutes: $readTimeMinutes, isBookmarked: $isBookmarked, tags: $tags, categorySlug: $categorySlug)';
}


}

/// @nodoc
abstract mixin class _$ArticleDetailModelCopyWith<$Res> implements $ArticleDetailModelCopyWith<$Res> {
  factory _$ArticleDetailModelCopyWith(_ArticleDetailModel value, $Res Function(_ArticleDetailModel) _then) = __$ArticleDetailModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(readValue: _readSlug) String slug, String title,@JsonKey(readValue: _readExcerpt) String? summary,@JsonKey(readValue: _readContent) String? content,@JsonKey(readValue: _readImageUrl) String? thumbnailUrl,@JsonKey(readValue: _readAuthor) String? authorName,@JsonKey(name: 'source_name') String? sourceName,@JsonKey(name: 'published_at') DateTime? publishedAt,@JsonKey(readValue: _readReadTime) int? readTimeMinutes,@JsonKey(name: 'is_bookmarked', defaultValue: false) bool isBookmarked,@JsonKey(readValue: _readTags, defaultValue: []) List<String> tags,@JsonKey(readValue: _readCategorySlug) String? categorySlug
});




}
/// @nodoc
class __$ArticleDetailModelCopyWithImpl<$Res>
    implements _$ArticleDetailModelCopyWith<$Res> {
  __$ArticleDetailModelCopyWithImpl(this._self, this._then);

  final _ArticleDetailModel _self;
  final $Res Function(_ArticleDetailModel) _then;

/// Create a copy of ArticleDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? summary = freezed,Object? content = freezed,Object? thumbnailUrl = freezed,Object? authorName = freezed,Object? sourceName = freezed,Object? publishedAt = freezed,Object? readTimeMinutes = freezed,Object? isBookmarked = null,Object? tags = null,Object? categorySlug = freezed,}) {
  return _then(_ArticleDetailModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,sourceName: freezed == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,readTimeMinutes: freezed == readTimeMinutes ? _self.readTimeMinutes : readTimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,isBookmarked: null == isBookmarked ? _self.isBookmarked : isBookmarked // ignore: cast_nullable_to_non_nullable
as bool,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
