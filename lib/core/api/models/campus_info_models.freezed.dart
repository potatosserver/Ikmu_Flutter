// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'campus_info_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NewsItem {
  String get id;
  String get title;
  String get publishDate;
  String? get summary;
  String? get content;
  String? get category;
  String? get categoryName;
  String? get author;
  String? get source;
  String? get imageUrl;
  String? get linkUrl;
  bool get isImportant;
  int get views;
  List<NewsAttachment> get attachments;

  /// Create a copy of NewsItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsItemCopyWith<NewsItem> get copyWith =>
      _$NewsItemCopyWithImpl<NewsItem>(this as NewsItem, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as NewsItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsItem &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.publishDate, _this.publishDate) ||
                other.publishDate == _this.publishDate) &&
            (identical(other.summary, _this.summary) ||
                other.summary == _this.summary) &&
            (identical(other.content, _this.content) ||
                other.content == _this.content) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.categoryName, _this.categoryName) ||
                other.categoryName == _this.categoryName) &&
            (identical(other.author, _this.author) ||
                other.author == _this.author) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.imageUrl, _this.imageUrl) ||
                other.imageUrl == _this.imageUrl) &&
            (identical(other.linkUrl, _this.linkUrl) ||
                other.linkUrl == _this.linkUrl) &&
            (identical(other.isImportant, _this.isImportant) ||
                other.isImportant == _this.isImportant) &&
            (identical(other.views, _this.views) ||
                other.views == _this.views) &&
            const DeepCollectionEquality()
                .equals(other.attachments, _this.attachments));
  }

  @override
  int get hashCode {
    final _this = this as NewsItem;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.title,
        _this.publishDate,
        _this.summary,
        _this.content,
        _this.category,
        _this.categoryName,
        _this.author,
        _this.source,
        _this.imageUrl,
        _this.linkUrl,
        _this.isImportant,
        _this.views,
        const DeepCollectionEquality().hash(_this.attachments));
  }

  @override
  String toString() {
    final _this = this as NewsItem;
    return 'NewsItem(id: ${_this.id}, title: ${_this.title}, publishDate: ${_this.publishDate}, summary: ${_this.summary}, content: ${_this.content}, category: ${_this.category}, categoryName: ${_this.categoryName}, author: ${_this.author}, source: ${_this.source}, imageUrl: ${_this.imageUrl}, linkUrl: ${_this.linkUrl}, isImportant: ${_this.isImportant}, views: ${_this.views}, attachments: ${_this.attachments})';
  }
}

/// @nodoc
abstract mixin class $NewsItemCopyWith<$Res> {
  factory $NewsItemCopyWith(NewsItem value, $Res Function(NewsItem) _then) =
      _$NewsItemCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String title,
      String publishDate,
      String? summary,
      String? content,
      String? category,
      String? categoryName,
      String? author,
      String? source,
      String? imageUrl,
      String? linkUrl,
      bool isImportant,
      int views,
      List<NewsAttachment> attachments});
}

/// @nodoc
class _$NewsItemCopyWithImpl<$Res> implements $NewsItemCopyWith<$Res> {
  _$NewsItemCopyWithImpl(this._self, this._then);

  final NewsItem _self;
  final $Res Function(NewsItem) _then;

  /// Create a copy of NewsItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? publishDate = null,
    Object? summary = freezed,
    Object? content = freezed,
    Object? category = freezed,
    Object? categoryName = freezed,
    Object? author = freezed,
    Object? source = freezed,
    Object? imageUrl = freezed,
    Object? linkUrl = freezed,
    Object? isImportant = null,
    Object? views = null,
    Object? attachments = null,
  }) {
    return _then(NewsItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      publishDate: null == publishDate
          ? _self.publishDate
          : publishDate // ignore: cast_nullable_to_non_nullable
              as String,
      summary: freezed == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String?,
      content: freezed == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      categoryName: freezed == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String?,
      author: freezed == author
          ? _self.author
          : author // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      linkUrl: freezed == linkUrl
          ? _self.linkUrl
          : linkUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isImportant: null == isImportant
          ? _self.isImportant
          : isImportant // ignore: cast_nullable_to_non_nullable
              as bool,
      views: null == views
          ? _self.views
          : views // ignore: cast_nullable_to_non_nullable
              as int,
      attachments: null == attachments
          ? _self.attachments
          : attachments // ignore: cast_nullable_to_non_nullable
              as List<NewsAttachment>,
    ));
  }
}

/// Adds pattern-matching-related methods to [NewsItem].
extension NewsItemPatterns on NewsItem {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsItem() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsItem():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsItem() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String title,
            String publishDate,
            String? summary,
            String? content,
            String? category,
            String? categoryName,
            String? author,
            String? source,
            String? imageUrl,
            String? linkUrl,
            bool isImportant,
            int views,
            List<NewsAttachment> attachments)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsItem() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.publishDate,
            _that.summary,
            _that.content,
            _that.category,
            _that.categoryName,
            _that.author,
            _that.source,
            _that.imageUrl,
            _that.linkUrl,
            _that.isImportant,
            _that.views,
            _that.attachments);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String title,
            String publishDate,
            String? summary,
            String? content,
            String? category,
            String? categoryName,
            String? author,
            String? source,
            String? imageUrl,
            String? linkUrl,
            bool isImportant,
            int views,
            List<NewsAttachment> attachments)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsItem():
        return $default(
            _that.id,
            _that.title,
            _that.publishDate,
            _that.summary,
            _that.content,
            _that.category,
            _that.categoryName,
            _that.author,
            _that.source,
            _that.imageUrl,
            _that.linkUrl,
            _that.isImportant,
            _that.views,
            _that.attachments);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String title,
            String publishDate,
            String? summary,
            String? content,
            String? category,
            String? categoryName,
            String? author,
            String? source,
            String? imageUrl,
            String? linkUrl,
            bool isImportant,
            int views,
            List<NewsAttachment> attachments)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsItem() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.publishDate,
            _that.summary,
            _that.content,
            _that.category,
            _that.categoryName,
            _that.author,
            _that.source,
            _that.imageUrl,
            _that.linkUrl,
            _that.isImportant,
            _that.views,
            _that.attachments);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _NewsItem implements NewsItem {
  const _NewsItem(
      {required this.id,
      required this.title,
      required this.publishDate,
      this.summary,
      this.content,
      this.category,
      this.categoryName,
      this.author,
      this.source,
      this.imageUrl,
      this.linkUrl,
      this.isImportant = false,
      this.views = 0,
      List<NewsAttachment> attachments = const []})
      : _attachments = attachments;

  @override
  final String id;
  @override
  final String title;
  @override
  final String publishDate;
  @override
  final String? summary;
  @override
  final String? content;
  @override
  final String? category;
  @override
  final String? categoryName;
  @override
  final String? author;
  @override
  final String? source;
  @override
  final String? imageUrl;
  @override
  final String? linkUrl;
  @override
  @JsonKey()
  final bool isImportant;
  @override
  @JsonKey()
  final int views;
  final List<NewsAttachment> _attachments;
  @override
  @JsonKey()
  List<NewsAttachment> get attachments {
    if (_attachments is EqualUnmodifiableListView) return _attachments;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_attachments);
  }

  /// Create a copy of NewsItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsItemCopyWith<_NewsItem> get copyWith =>
      __$NewsItemCopyWithImpl<_NewsItem>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsItem &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.publishDate, publishDate) ||
                other.publishDate == publishDate) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.author, author) || other.author == author) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.linkUrl, linkUrl) || other.linkUrl == linkUrl) &&
            (identical(other.isImportant, isImportant) ||
                other.isImportant == isImportant) &&
            (identical(other.views, views) || other.views == views) &&
            const DeepCollectionEquality()
                .equals(other.attachments, _attachments));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        title,
        publishDate,
        summary,
        content,
        category,
        categoryName,
        author,
        source,
        imageUrl,
        linkUrl,
        isImportant,
        views,
        const DeepCollectionEquality().hash(_attachments));
  }

  @override
  String toString() {
    return 'NewsItem(id: $id, title: $title, publishDate: $publishDate, summary: $summary, content: $content, category: $category, categoryName: $categoryName, author: $author, source: $source, imageUrl: $imageUrl, linkUrl: $linkUrl, isImportant: $isImportant, views: $views, attachments: $attachments)';
  }
}

/// @nodoc
abstract mixin class _$NewsItemCopyWith<$Res>
    implements $NewsItemCopyWith<$Res> {
  factory _$NewsItemCopyWith(_NewsItem value, $Res Function(_NewsItem) _then) =
      __$NewsItemCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String publishDate,
      String? summary,
      String? content,
      String? category,
      String? categoryName,
      String? author,
      String? source,
      String? imageUrl,
      String? linkUrl,
      bool isImportant,
      int views,
      List<NewsAttachment> attachments});
}

/// @nodoc
class __$NewsItemCopyWithImpl<$Res> implements _$NewsItemCopyWith<$Res> {
  __$NewsItemCopyWithImpl(this._self, this._then);

  final _NewsItem _self;
  final $Res Function(_NewsItem) _then;

  /// Create a copy of NewsItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? publishDate = null,
    Object? summary = freezed,
    Object? content = freezed,
    Object? category = freezed,
    Object? categoryName = freezed,
    Object? author = freezed,
    Object? source = freezed,
    Object? imageUrl = freezed,
    Object? linkUrl = freezed,
    Object? isImportant = null,
    Object? views = null,
    Object? attachments = null,
  }) {
    return _then(_NewsItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      publishDate: null == publishDate
          ? _self.publishDate
          : publishDate // ignore: cast_nullable_to_non_nullable
              as String,
      summary: freezed == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String?,
      content: freezed == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      categoryName: freezed == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String?,
      author: freezed == author
          ? _self.author
          : author // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      linkUrl: freezed == linkUrl
          ? _self.linkUrl
          : linkUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isImportant: null == isImportant
          ? _self.isImportant
          : isImportant // ignore: cast_nullable_to_non_nullable
              as bool,
      views: null == views
          ? _self.views
          : views // ignore: cast_nullable_to_non_nullable
              as int,
      attachments: null == attachments
          ? _self._attachments
          : attachments // ignore: cast_nullable_to_non_nullable
              as List<NewsAttachment>,
    ));
  }
}

/// @nodoc
mixin _$NewsAttachment {
  String get name;
  String get url;
  int? get size;
  String? get type;

  /// Create a copy of NewsAttachment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsAttachmentCopyWith<NewsAttachment> get copyWith =>
      _$NewsAttachmentCopyWithImpl<NewsAttachment>(
          this as NewsAttachment, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as NewsAttachment;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsAttachment &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            (identical(other.size, _this.size) || other.size == _this.size) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as NewsAttachment;
    return Object.hash(
        runtimeType, _this.name, _this.url, _this.size, _this.type);
  }

  @override
  String toString() {
    final _this = this as NewsAttachment;
    return 'NewsAttachment(name: ${_this.name}, url: ${_this.url}, size: ${_this.size}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $NewsAttachmentCopyWith<$Res> {
  factory $NewsAttachmentCopyWith(
          NewsAttachment value, $Res Function(NewsAttachment) _then) =
      _$NewsAttachmentCopyWithImpl;
  @useResult
  $Res call({String name, String url, int? size, String? type});
}

/// @nodoc
class _$NewsAttachmentCopyWithImpl<$Res>
    implements $NewsAttachmentCopyWith<$Res> {
  _$NewsAttachmentCopyWithImpl(this._self, this._then);

  final NewsAttachment _self;
  final $Res Function(NewsAttachment) _then;

  /// Create a copy of NewsAttachment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? url = null,
    Object? size = freezed,
    Object? type = freezed,
  }) {
    return _then(NewsAttachment(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      size: freezed == size
          ? _self.size
          : size // ignore: cast_nullable_to_non_nullable
              as int?,
      type: freezed == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [NewsAttachment].
extension NewsAttachmentPatterns on NewsAttachment {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsAttachment value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsAttachment value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsAttachment value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String name, String url, int? size, String? type)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment() when $default != null:
        return $default(_that.name, _that.url, _that.size, _that.type);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String name, String url, int? size, String? type) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment():
        return $default(_that.name, _that.url, _that.size, _that.type);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String name, String url, int? size, String? type)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsAttachment() when $default != null:
        return $default(_that.name, _that.url, _that.size, _that.type);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _NewsAttachment implements NewsAttachment {
  const _NewsAttachment(
      {required this.name, required this.url, this.size, this.type});

  @override
  final String name;
  @override
  final String url;
  @override
  final int? size;
  @override
  final String? type;

  /// Create a copy of NewsAttachment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsAttachmentCopyWith<_NewsAttachment> get copyWith =>
      __$NewsAttachmentCopyWithImpl<_NewsAttachment>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsAttachment &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.size, size) || other.size == size) &&
            (identical(other.type, type) || other.type == type));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, name, url, size, type);
  }

  @override
  String toString() {
    return 'NewsAttachment(name: $name, url: $url, size: $size, type: $type)';
  }
}

/// @nodoc
abstract mixin class _$NewsAttachmentCopyWith<$Res>
    implements $NewsAttachmentCopyWith<$Res> {
  factory _$NewsAttachmentCopyWith(
          _NewsAttachment value, $Res Function(_NewsAttachment) _then) =
      __$NewsAttachmentCopyWithImpl;
  @override
  @useResult
  $Res call({String name, String url, int? size, String? type});
}

/// @nodoc
class __$NewsAttachmentCopyWithImpl<$Res>
    implements _$NewsAttachmentCopyWith<$Res> {
  __$NewsAttachmentCopyWithImpl(this._self, this._then);

  final _NewsAttachment _self;
  final $Res Function(_NewsAttachment) _then;

  /// Create a copy of NewsAttachment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? url = null,
    Object? size = freezed,
    Object? type = freezed,
  }) {
    return _then(_NewsAttachment(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      size: freezed == size
          ? _self.size
          : size // ignore: cast_nullable_to_non_nullable
              as int?,
      type: freezed == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$NewsListResponse {
  bool get success;
  String get message;
  Map<String, dynamic>? get data;

  /// Create a copy of NewsListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsListResponseCopyWith<NewsListResponse> get copyWith =>
      _$NewsListResponseCopyWithImpl<NewsListResponse>(
          this as NewsListResponse, _$identity);

  /// Serializes this NewsListResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as NewsListResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsListResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as NewsListResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as NewsListResponse;
    return 'NewsListResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $NewsListResponseCopyWith<$Res> {
  factory $NewsListResponseCopyWith(
          NewsListResponse value, $Res Function(NewsListResponse) _then) =
      _$NewsListResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class _$NewsListResponseCopyWithImpl<$Res>
    implements $NewsListResponseCopyWith<$Res> {
  _$NewsListResponseCopyWithImpl(this._self, this._then);

  final NewsListResponse _self;
  final $Res Function(NewsListResponse) _then;

  /// Create a copy of NewsListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(NewsListResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [NewsListResponse].
extension NewsListResponsePatterns on NewsListResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsListResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsListResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsListResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(bool success, String message, Map<String, dynamic>? data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool success, String message, Map<String, dynamic>? data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse():
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(bool success, String message, Map<String, dynamic>? data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _NewsListResponse implements NewsListResponse {
  const _NewsListResponse(
      {required this.success,
      required this.message,
      Map<String, dynamic>? data})
      : _data = data;
  factory _NewsListResponse.fromJson(Map<String, dynamic> json) =>
      _$NewsListResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  final Map<String, dynamic>? _data;
  @override
  Map<String, dynamic>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Create a copy of NewsListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsListResponseCopyWith<_NewsListResponse> get copyWith =>
      __$NewsListResponseCopyWithImpl<_NewsListResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$NewsListResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsListResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message,
        const DeepCollectionEquality().hash(_data));
  }

  @override
  String toString() {
    return 'NewsListResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$NewsListResponseCopyWith<$Res>
    implements $NewsListResponseCopyWith<$Res> {
  factory _$NewsListResponseCopyWith(
          _NewsListResponse value, $Res Function(_NewsListResponse) _then) =
      __$NewsListResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class __$NewsListResponseCopyWithImpl<$Res>
    implements _$NewsListResponseCopyWith<$Res> {
  __$NewsListResponseCopyWithImpl(this._self, this._then);

  final _NewsListResponse _self;
  final $Res Function(_NewsListResponse) _then;

  /// Create a copy of NewsListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_NewsListResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
mixin _$NewsListData {
  List<dynamic> get items;
  Pagination? get pagination;
  List<NewsCategory> get categories;

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsListDataCopyWith<NewsListData> get copyWith =>
      _$NewsListDataCopyWithImpl<NewsListData>(
          this as NewsListData, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as NewsListData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsListData &&
            const DeepCollectionEquality().equals(other.items, _this.items) &&
            (identical(other.pagination, _this.pagination) ||
                other.pagination == _this.pagination) &&
            const DeepCollectionEquality()
                .equals(other.categories, _this.categories));
  }

  @override
  int get hashCode {
    final _this = this as NewsListData;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.items),
        _this.pagination,
        const DeepCollectionEquality().hash(_this.categories));
  }

  @override
  String toString() {
    final _this = this as NewsListData;
    return 'NewsListData(items: ${_this.items}, pagination: ${_this.pagination}, categories: ${_this.categories})';
  }
}

/// @nodoc
abstract mixin class $NewsListDataCopyWith<$Res> {
  factory $NewsListDataCopyWith(
          NewsListData value, $Res Function(NewsListData) _then) =
      _$NewsListDataCopyWithImpl;
  @useResult
  $Res call(
      {List<dynamic> items,
      Pagination? pagination,
      List<NewsCategory> categories});

  $PaginationCopyWith<$Res>? get pagination;
}

/// @nodoc
class _$NewsListDataCopyWithImpl<$Res> implements $NewsListDataCopyWith<$Res> {
  _$NewsListDataCopyWithImpl(this._self, this._then);

  final NewsListData _self;
  final $Res Function(NewsListData) _then;

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? pagination = freezed,
    Object? categories = null,
  }) {
    return _then(NewsListData(
      items: null == items
          ? _self.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
      pagination: freezed == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as Pagination?,
      categories: null == categories
          ? _self.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<NewsCategory>,
    ));
  }

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PaginationCopyWith<$Res>? get pagination {
    if (_self.pagination == null) {
      return null;
    }

    return $PaginationCopyWith<$Res>(_self.pagination!, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

/// Adds pattern-matching-related methods to [NewsListData].
extension NewsListDataPatterns on NewsListData {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsListData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsListData() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsListData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListData():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsListData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListData() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(List<dynamic> items, Pagination? pagination,
            List<NewsCategory> categories)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsListData() when $default != null:
        return $default(_that.items, _that.pagination, _that.categories);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(List<dynamic> items, Pagination? pagination,
            List<NewsCategory> categories)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListData():
        return $default(_that.items, _that.pagination, _that.categories);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(List<dynamic> items, Pagination? pagination,
            List<NewsCategory> categories)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsListData() when $default != null:
        return $default(_that.items, _that.pagination, _that.categories);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _NewsListData implements NewsListData {
  const _NewsListData(
      {List<dynamic> items = const [],
      this.pagination,
      List<NewsCategory> categories = const []})
      : _items = items,
        _categories = categories;

  final List<dynamic> _items;
  @override
  @JsonKey()
  List<dynamic> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final Pagination? pagination;
  final List<NewsCategory> _categories;
  @override
  @JsonKey()
  List<NewsCategory> get categories {
    if (_categories is EqualUnmodifiableListView) return _categories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_categories);
  }

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsListDataCopyWith<_NewsListData> get copyWith =>
      __$NewsListDataCopyWithImpl<_NewsListData>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsListData &&
            const DeepCollectionEquality().equals(other.items, _items) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination) &&
            const DeepCollectionEquality()
                .equals(other.categories, _categories));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, const DeepCollectionEquality().hash(_items),
        pagination, const DeepCollectionEquality().hash(_categories));
  }

  @override
  String toString() {
    return 'NewsListData(items: $items, pagination: $pagination, categories: $categories)';
  }
}

/// @nodoc
abstract mixin class _$NewsListDataCopyWith<$Res>
    implements $NewsListDataCopyWith<$Res> {
  factory _$NewsListDataCopyWith(
          _NewsListData value, $Res Function(_NewsListData) _then) =
      __$NewsListDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<dynamic> items,
      Pagination? pagination,
      List<NewsCategory> categories});

  @override
  $PaginationCopyWith<$Res>? get pagination;
}

/// @nodoc
class __$NewsListDataCopyWithImpl<$Res>
    implements _$NewsListDataCopyWith<$Res> {
  __$NewsListDataCopyWithImpl(this._self, this._then);

  final _NewsListData _self;
  final $Res Function(_NewsListData) _then;

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? items = null,
    Object? pagination = freezed,
    Object? categories = null,
  }) {
    return _then(_NewsListData(
      items: null == items
          ? _self._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
      pagination: freezed == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as Pagination?,
      categories: null == categories
          ? _self._categories
          : categories // ignore: cast_nullable_to_non_nullable
              as List<NewsCategory>,
    ));
  }

  /// Create a copy of NewsListData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PaginationCopyWith<$Res>? get pagination {
    if (_self.pagination == null) {
      return null;
    }

    return $PaginationCopyWith<$Res>(_self.pagination!, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

/// @nodoc
mixin _$NewsCategory {
  String get id;
  String get name;
  int get count;

  /// Create a copy of NewsCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsCategoryCopyWith<NewsCategory> get copyWith =>
      _$NewsCategoryCopyWithImpl<NewsCategory>(
          this as NewsCategory, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as NewsCategory;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsCategory &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.count, _this.count) ||
                other.count == _this.count));
  }

  @override
  int get hashCode {
    final _this = this as NewsCategory;
    return Object.hash(runtimeType, _this.id, _this.name, _this.count);
  }

  @override
  String toString() {
    final _this = this as NewsCategory;
    return 'NewsCategory(id: ${_this.id}, name: ${_this.name}, count: ${_this.count})';
  }
}

/// @nodoc
abstract mixin class $NewsCategoryCopyWith<$Res> {
  factory $NewsCategoryCopyWith(
          NewsCategory value, $Res Function(NewsCategory) _then) =
      _$NewsCategoryCopyWithImpl;
  @useResult
  $Res call({String id, String name, int count});
}

/// @nodoc
class _$NewsCategoryCopyWithImpl<$Res> implements $NewsCategoryCopyWith<$Res> {
  _$NewsCategoryCopyWithImpl(this._self, this._then);

  final NewsCategory _self;
  final $Res Function(NewsCategory) _then;

  /// Create a copy of NewsCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? count = null,
  }) {
    return _then(NewsCategory(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      count: null == count
          ? _self.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [NewsCategory].
extension NewsCategoryPatterns on NewsCategory {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsCategory value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsCategory() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsCategory value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsCategory():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsCategory value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsCategory() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String name, int count)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsCategory() when $default != null:
        return $default(_that.id, _that.name, _that.count);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String name, int count) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsCategory():
        return $default(_that.id, _that.name, _that.count);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String name, int count)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsCategory() when $default != null:
        return $default(_that.id, _that.name, _that.count);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _NewsCategory implements NewsCategory {
  const _NewsCategory({required this.id, required this.name, this.count = 0});

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final int count;

  /// Create a copy of NewsCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsCategoryCopyWith<_NewsCategory> get copyWith =>
      __$NewsCategoryCopyWithImpl<_NewsCategory>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsCategory &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.count, count) || other.count == count));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, count);
  }

  @override
  String toString() {
    return 'NewsCategory(id: $id, name: $name, count: $count)';
  }
}

/// @nodoc
abstract mixin class _$NewsCategoryCopyWith<$Res>
    implements $NewsCategoryCopyWith<$Res> {
  factory _$NewsCategoryCopyWith(
          _NewsCategory value, $Res Function(_NewsCategory) _then) =
      __$NewsCategoryCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name, int count});
}

/// @nodoc
class __$NewsCategoryCopyWithImpl<$Res>
    implements _$NewsCategoryCopyWith<$Res> {
  __$NewsCategoryCopyWithImpl(this._self, this._then);

  final _NewsCategory _self;
  final $Res Function(_NewsCategory) _then;

  /// Create a copy of NewsCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? count = null,
  }) {
    return _then(_NewsCategory(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      count: null == count
          ? _self.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$NewsDetailResponse {
  bool get success;
  String get message;
  Map<String, dynamic>? get data;

  /// Create a copy of NewsDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewsDetailResponseCopyWith<NewsDetailResponse> get copyWith =>
      _$NewsDetailResponseCopyWithImpl<NewsDetailResponse>(
          this as NewsDetailResponse, _$identity);

  /// Serializes this NewsDetailResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as NewsDetailResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewsDetailResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as NewsDetailResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as NewsDetailResponse;
    return 'NewsDetailResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $NewsDetailResponseCopyWith<$Res> {
  factory $NewsDetailResponseCopyWith(
          NewsDetailResponse value, $Res Function(NewsDetailResponse) _then) =
      _$NewsDetailResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class _$NewsDetailResponseCopyWithImpl<$Res>
    implements $NewsDetailResponseCopyWith<$Res> {
  _$NewsDetailResponseCopyWithImpl(this._self, this._then);

  final NewsDetailResponse _self;
  final $Res Function(NewsDetailResponse) _then;

  /// Create a copy of NewsDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(NewsDetailResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [NewsDetailResponse].
extension NewsDetailResponsePatterns on NewsDetailResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_NewsDetailResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_NewsDetailResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_NewsDetailResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(bool success, String message, Map<String, dynamic>? data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool success, String message, Map<String, dynamic>? data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse():
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(bool success, String message, Map<String, dynamic>? data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewsDetailResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _NewsDetailResponse implements NewsDetailResponse {
  const _NewsDetailResponse(
      {required this.success,
      required this.message,
      Map<String, dynamic>? data})
      : _data = data;
  factory _NewsDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$NewsDetailResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  final Map<String, dynamic>? _data;
  @override
  Map<String, dynamic>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Create a copy of NewsDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewsDetailResponseCopyWith<_NewsDetailResponse> get copyWith =>
      __$NewsDetailResponseCopyWithImpl<_NewsDetailResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$NewsDetailResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewsDetailResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message,
        const DeepCollectionEquality().hash(_data));
  }

  @override
  String toString() {
    return 'NewsDetailResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$NewsDetailResponseCopyWith<$Res>
    implements $NewsDetailResponseCopyWith<$Res> {
  factory _$NewsDetailResponseCopyWith(
          _NewsDetailResponse value, $Res Function(_NewsDetailResponse) _then) =
      __$NewsDetailResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class __$NewsDetailResponseCopyWithImpl<$Res>
    implements _$NewsDetailResponseCopyWith<$Res> {
  __$NewsDetailResponseCopyWithImpl(this._self, this._then);

  final _NewsDetailResponse _self;
  final $Res Function(_NewsDetailResponse) _then;

  /// Create a copy of NewsDetailResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_NewsDetailResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
mixin _$POI {
  String get id;
  String get name;
  String get category;
  double get latitude;
  double get longitude;
  String? get categoryName;
  String? get description;
  String? get address;
  String? get phone;
  String? get imageUrl;
  String? get openTime;
  String? get closeTime;
  List<String> get tags;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $POICopyWith<POI> get copyWith =>
      _$POICopyWithImpl<POI>(this as POI, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as POI;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is POI &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.categoryName, _this.categoryName) ||
                other.categoryName == _this.categoryName) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address) &&
            (identical(other.phone, _this.phone) ||
                other.phone == _this.phone) &&
            (identical(other.imageUrl, _this.imageUrl) ||
                other.imageUrl == _this.imageUrl) &&
            (identical(other.openTime, _this.openTime) ||
                other.openTime == _this.openTime) &&
            (identical(other.closeTime, _this.closeTime) ||
                other.closeTime == _this.closeTime) &&
            const DeepCollectionEquality().equals(other.tags, _this.tags));
  }

  @override
  int get hashCode {
    final _this = this as POI;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.category,
        _this.latitude,
        _this.longitude,
        _this.categoryName,
        _this.description,
        _this.address,
        _this.phone,
        _this.imageUrl,
        _this.openTime,
        _this.closeTime,
        const DeepCollectionEquality().hash(_this.tags));
  }

  @override
  String toString() {
    final _this = this as POI;
    return 'POI(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, categoryName: ${_this.categoryName}, description: ${_this.description}, address: ${_this.address}, phone: ${_this.phone}, imageUrl: ${_this.imageUrl}, openTime: ${_this.openTime}, closeTime: ${_this.closeTime}, tags: ${_this.tags})';
  }
}

/// @nodoc
abstract mixin class $POICopyWith<$Res> {
  factory $POICopyWith(POI value, $Res Function(POI) _then) = _$POICopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String category,
      double latitude,
      double longitude,
      String? categoryName,
      String? description,
      String? address,
      String? phone,
      String? imageUrl,
      String? openTime,
      String? closeTime,
      List<String> tags});
}

/// @nodoc
class _$POICopyWithImpl<$Res> implements $POICopyWith<$Res> {
  _$POICopyWithImpl(this._self, this._then);

  final POI _self;
  final $Res Function(POI) _then;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? categoryName = freezed,
    Object? description = freezed,
    Object? address = freezed,
    Object? phone = freezed,
    Object? imageUrl = freezed,
    Object? openTime = freezed,
    Object? closeTime = freezed,
    Object? tags = null,
  }) {
    return _then(POI(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      categoryName: freezed == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      openTime: freezed == openTime
          ? _self.openTime
          : openTime // ignore: cast_nullable_to_non_nullable
              as String?,
      closeTime: freezed == closeTime
          ? _self.closeTime
          : closeTime // ignore: cast_nullable_to_non_nullable
              as String?,
      tags: null == tags
          ? _self.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [POI].
extension POIPatterns on POI {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_POI value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_POI value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_POI value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String name,
            String category,
            double latitude,
            double longitude,
            String? categoryName,
            String? description,
            String? address,
            String? phone,
            String? imageUrl,
            String? openTime,
            String? closeTime,
            List<String> tags)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.category,
            _that.latitude,
            _that.longitude,
            _that.categoryName,
            _that.description,
            _that.address,
            _that.phone,
            _that.imageUrl,
            _that.openTime,
            _that.closeTime,
            _that.tags);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String name,
            String category,
            double latitude,
            double longitude,
            String? categoryName,
            String? description,
            String? address,
            String? phone,
            String? imageUrl,
            String? openTime,
            String? closeTime,
            List<String> tags)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI():
        return $default(
            _that.id,
            _that.name,
            _that.category,
            _that.latitude,
            _that.longitude,
            _that.categoryName,
            _that.description,
            _that.address,
            _that.phone,
            _that.imageUrl,
            _that.openTime,
            _that.closeTime,
            _that.tags);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String name,
            String category,
            double latitude,
            double longitude,
            String? categoryName,
            String? description,
            String? address,
            String? phone,
            String? imageUrl,
            String? openTime,
            String? closeTime,
            List<String> tags)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.category,
            _that.latitude,
            _that.longitude,
            _that.categoryName,
            _that.description,
            _that.address,
            _that.phone,
            _that.imageUrl,
            _that.openTime,
            _that.closeTime,
            _that.tags);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _POI implements POI {
  const _POI(
      {required this.id,
      required this.name,
      required this.category,
      required this.latitude,
      required this.longitude,
      this.categoryName,
      this.description,
      this.address,
      this.phone,
      this.imageUrl,
      this.openTime,
      this.closeTime,
      List<String> tags = const []})
      : _tags = tags;

  @override
  final String id;
  @override
  final String name;
  @override
  final String category;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String? categoryName;
  @override
  final String? description;
  @override
  final String? address;
  @override
  final String? phone;
  @override
  final String? imageUrl;
  @override
  final String? openTime;
  @override
  final String? closeTime;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$POICopyWith<_POI> get copyWith =>
      __$POICopyWithImpl<_POI>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _POI &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.openTime, openTime) ||
                other.openTime == openTime) &&
            (identical(other.closeTime, closeTime) ||
                other.closeTime == closeTime) &&
            const DeepCollectionEquality().equals(other.tags, _tags));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        name,
        category,
        latitude,
        longitude,
        categoryName,
        description,
        address,
        phone,
        imageUrl,
        openTime,
        closeTime,
        const DeepCollectionEquality().hash(_tags));
  }

  @override
  String toString() {
    return 'POI(id: $id, name: $name, category: $category, latitude: $latitude, longitude: $longitude, categoryName: $categoryName, description: $description, address: $address, phone: $phone, imageUrl: $imageUrl, openTime: $openTime, closeTime: $closeTime, tags: $tags)';
  }
}

/// @nodoc
abstract mixin class _$POICopyWith<$Res> implements $POICopyWith<$Res> {
  factory _$POICopyWith(_POI value, $Res Function(_POI) _then) =
      __$POICopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String category,
      double latitude,
      double longitude,
      String? categoryName,
      String? description,
      String? address,
      String? phone,
      String? imageUrl,
      String? openTime,
      String? closeTime,
      List<String> tags});
}

/// @nodoc
class __$POICopyWithImpl<$Res> implements _$POICopyWith<$Res> {
  __$POICopyWithImpl(this._self, this._then);

  final _POI _self;
  final $Res Function(_POI) _then;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? categoryName = freezed,
    Object? description = freezed,
    Object? address = freezed,
    Object? phone = freezed,
    Object? imageUrl = freezed,
    Object? openTime = freezed,
    Object? closeTime = freezed,
    Object? tags = null,
  }) {
    return _then(_POI(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      categoryName: freezed == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      openTime: freezed == openTime
          ? _self.openTime
          : openTime // ignore: cast_nullable_to_non_nullable
              as String?,
      closeTime: freezed == closeTime
          ? _self.closeTime
          : closeTime // ignore: cast_nullable_to_non_nullable
              as String?,
      tags: null == tags
          ? _self._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
mixin _$POIResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of POIResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $POIResponseCopyWith<POIResponse> get copyWith =>
      _$POIResponseCopyWithImpl<POIResponse>(this as POIResponse, _$identity);

  /// Serializes this POIResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as POIResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is POIResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as POIResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as POIResponse;
    return 'POIResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $POIResponseCopyWith<$Res> {
  factory $POIResponseCopyWith(
          POIResponse value, $Res Function(POIResponse) _then) =
      _$POIResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$POIResponseCopyWithImpl<$Res> implements $POIResponseCopyWith<$Res> {
  _$POIResponseCopyWithImpl(this._self, this._then);

  final POIResponse _self;
  final $Res Function(POIResponse) _then;

  /// Create a copy of POIResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(POIResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
    ));
  }
}

/// Adds pattern-matching-related methods to [POIResponse].
extension POIResponsePatterns on POIResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_POIResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POIResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_POIResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POIResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_POIResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POIResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(bool success, String message, List<dynamic> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POIResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool success, String message, List<dynamic> data) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POIResponse():
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(bool success, String message, List<dynamic> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POIResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _POIResponse implements POIResponse {
  const _POIResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _POIResponse.fromJson(Map<String, dynamic> json) =>
      _$POIResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  final List<dynamic> _data;
  @override
  @JsonKey()
  List<dynamic> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of POIResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$POIResponseCopyWith<_POIResponse> get copyWith =>
      __$POIResponseCopyWithImpl<_POIResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$POIResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _POIResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message,
        const DeepCollectionEquality().hash(_data));
  }

  @override
  String toString() {
    return 'POIResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$POIResponseCopyWith<$Res>
    implements $POIResponseCopyWith<$Res> {
  factory _$POIResponseCopyWith(
          _POIResponse value, $Res Function(_POIResponse) _then) =
      __$POIResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$POIResponseCopyWithImpl<$Res> implements _$POIResponseCopyWith<$Res> {
  __$POIResponseCopyWithImpl(this._self, this._then);

  final _POIResponse _self;
  final $Res Function(_POIResponse) _then;

  /// Create a copy of POIResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_POIResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
    ));
  }
}

/// @nodoc
mixin _$GalleryItem {
  String get id;
  String get title;
  String get imageUrl;
  String? get thumbnailUrl;
  String? get description;
  String? get category;
  String? get photographer;
  String? get date;

  /// Create a copy of GalleryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GalleryItemCopyWith<GalleryItem> get copyWith =>
      _$GalleryItemCopyWithImpl<GalleryItem>(this as GalleryItem, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as GalleryItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GalleryItem &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.imageUrl, _this.imageUrl) ||
                other.imageUrl == _this.imageUrl) &&
            (identical(other.thumbnailUrl, _this.thumbnailUrl) ||
                other.thumbnailUrl == _this.thumbnailUrl) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.photographer, _this.photographer) ||
                other.photographer == _this.photographer) &&
            (identical(other.date, _this.date) || other.date == _this.date));
  }

  @override
  int get hashCode {
    final _this = this as GalleryItem;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.title,
        _this.imageUrl,
        _this.thumbnailUrl,
        _this.description,
        _this.category,
        _this.photographer,
        _this.date);
  }

  @override
  String toString() {
    final _this = this as GalleryItem;
    return 'GalleryItem(id: ${_this.id}, title: ${_this.title}, imageUrl: ${_this.imageUrl}, thumbnailUrl: ${_this.thumbnailUrl}, description: ${_this.description}, category: ${_this.category}, photographer: ${_this.photographer}, date: ${_this.date})';
  }
}

/// @nodoc
abstract mixin class $GalleryItemCopyWith<$Res> {
  factory $GalleryItemCopyWith(
          GalleryItem value, $Res Function(GalleryItem) _then) =
      _$GalleryItemCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String title,
      String imageUrl,
      String? thumbnailUrl,
      String? description,
      String? category,
      String? photographer,
      String? date});
}

/// @nodoc
class _$GalleryItemCopyWithImpl<$Res> implements $GalleryItemCopyWith<$Res> {
  _$GalleryItemCopyWithImpl(this._self, this._then);

  final GalleryItem _self;
  final $Res Function(GalleryItem) _then;

  /// Create a copy of GalleryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? imageUrl = null,
    Object? thumbnailUrl = freezed,
    Object? description = freezed,
    Object? category = freezed,
    Object? photographer = freezed,
    Object? date = freezed,
  }) {
    return _then(GalleryItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: null == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      thumbnailUrl: freezed == thumbnailUrl
          ? _self.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      photographer: freezed == photographer
          ? _self.photographer
          : photographer // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [GalleryItem].
extension GalleryItemPatterns on GalleryItem {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_GalleryItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GalleryItem() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_GalleryItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryItem():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_GalleryItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryItem() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String title,
            String imageUrl,
            String? thumbnailUrl,
            String? description,
            String? category,
            String? photographer,
            String? date)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GalleryItem() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.imageUrl,
            _that.thumbnailUrl,
            _that.description,
            _that.category,
            _that.photographer,
            _that.date);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String title,
            String imageUrl,
            String? thumbnailUrl,
            String? description,
            String? category,
            String? photographer,
            String? date)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryItem():
        return $default(
            _that.id,
            _that.title,
            _that.imageUrl,
            _that.thumbnailUrl,
            _that.description,
            _that.category,
            _that.photographer,
            _that.date);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String title,
            String imageUrl,
            String? thumbnailUrl,
            String? description,
            String? category,
            String? photographer,
            String? date)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryItem() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.imageUrl,
            _that.thumbnailUrl,
            _that.description,
            _that.category,
            _that.photographer,
            _that.date);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GalleryItem implements GalleryItem {
  const _GalleryItem(
      {required this.id,
      required this.title,
      required this.imageUrl,
      this.thumbnailUrl,
      this.description,
      this.category,
      this.photographer,
      this.date});

  @override
  final String id;
  @override
  final String title;
  @override
  final String imageUrl;
  @override
  final String? thumbnailUrl;
  @override
  final String? description;
  @override
  final String? category;
  @override
  final String? photographer;
  @override
  final String? date;

  /// Create a copy of GalleryItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GalleryItemCopyWith<_GalleryItem> get copyWith =>
      __$GalleryItemCopyWithImpl<_GalleryItem>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GalleryItem &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.thumbnailUrl, thumbnailUrl) ||
                other.thumbnailUrl == thumbnailUrl) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.photographer, photographer) ||
                other.photographer == photographer) &&
            (identical(other.date, date) || other.date == date));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, imageUrl, thumbnailUrl,
        description, category, photographer, date);
  }

  @override
  String toString() {
    return 'GalleryItem(id: $id, title: $title, imageUrl: $imageUrl, thumbnailUrl: $thumbnailUrl, description: $description, category: $category, photographer: $photographer, date: $date)';
  }
}

/// @nodoc
abstract mixin class _$GalleryItemCopyWith<$Res>
    implements $GalleryItemCopyWith<$Res> {
  factory _$GalleryItemCopyWith(
          _GalleryItem value, $Res Function(_GalleryItem) _then) =
      __$GalleryItemCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String imageUrl,
      String? thumbnailUrl,
      String? description,
      String? category,
      String? photographer,
      String? date});
}

/// @nodoc
class __$GalleryItemCopyWithImpl<$Res> implements _$GalleryItemCopyWith<$Res> {
  __$GalleryItemCopyWithImpl(this._self, this._then);

  final _GalleryItem _self;
  final $Res Function(_GalleryItem) _then;

  /// Create a copy of GalleryItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? imageUrl = null,
    Object? thumbnailUrl = freezed,
    Object? description = freezed,
    Object? category = freezed,
    Object? photographer = freezed,
    Object? date = freezed,
  }) {
    return _then(_GalleryItem(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: null == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      thumbnailUrl: freezed == thumbnailUrl
          ? _self.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      photographer: freezed == photographer
          ? _self.photographer
          : photographer // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$GalleryResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of GalleryResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GalleryResponseCopyWith<GalleryResponse> get copyWith =>
      _$GalleryResponseCopyWithImpl<GalleryResponse>(
          this as GalleryResponse, _$identity);

  /// Serializes this GalleryResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as GalleryResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GalleryResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as GalleryResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as GalleryResponse;
    return 'GalleryResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $GalleryResponseCopyWith<$Res> {
  factory $GalleryResponseCopyWith(
          GalleryResponse value, $Res Function(GalleryResponse) _then) =
      _$GalleryResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$GalleryResponseCopyWithImpl<$Res>
    implements $GalleryResponseCopyWith<$Res> {
  _$GalleryResponseCopyWithImpl(this._self, this._then);

  final GalleryResponse _self;
  final $Res Function(GalleryResponse) _then;

  /// Create a copy of GalleryResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(GalleryResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
    ));
  }
}

/// Adds pattern-matching-related methods to [GalleryResponse].
extension GalleryResponsePatterns on GalleryResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_GalleryResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_GalleryResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_GalleryResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(bool success, String message, List<dynamic> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool success, String message, List<dynamic> data) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse():
        return $default(_that.success, _that.message, _that.data);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(bool success, String message, List<dynamic> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GalleryResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GalleryResponse implements GalleryResponse {
  const _GalleryResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _GalleryResponse.fromJson(Map<String, dynamic> json) =>
      _$GalleryResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  final List<dynamic> _data;
  @override
  @JsonKey()
  List<dynamic> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of GalleryResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GalleryResponseCopyWith<_GalleryResponse> get copyWith =>
      __$GalleryResponseCopyWithImpl<_GalleryResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GalleryResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GalleryResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message,
        const DeepCollectionEquality().hash(_data));
  }

  @override
  String toString() {
    return 'GalleryResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$GalleryResponseCopyWith<$Res>
    implements $GalleryResponseCopyWith<$Res> {
  factory _$GalleryResponseCopyWith(
          _GalleryResponse value, $Res Function(_GalleryResponse) _then) =
      __$GalleryResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$GalleryResponseCopyWithImpl<$Res>
    implements _$GalleryResponseCopyWith<$Res> {
  __$GalleryResponseCopyWithImpl(this._self, this._then);

  final _GalleryResponse _self;
  final $Res Function(_GalleryResponse) _then;

  /// Create a copy of GalleryResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_GalleryResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<dynamic>,
    ));
  }
}

/// @nodoc
mixin _$CampusInfoState {
  List<NewsItem> get newsList;
  List<NewsCategory> get newsCategories;
  String? get selectedCategoryId;
  NewsItem? get selectedNews;
  List<POI> get pois;
  List<GalleryItem> get gallery;
  bool get isLoadingNews;
  bool get isLoadingPois;
  bool get isLoadingGallery;
  String? get error;

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CampusInfoStateCopyWith<CampusInfoState> get copyWith =>
      _$CampusInfoStateCopyWithImpl<CampusInfoState>(
          this as CampusInfoState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CampusInfoState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CampusInfoState &&
            const DeepCollectionEquality()
                .equals(other.newsList, _this.newsList) &&
            const DeepCollectionEquality()
                .equals(other.newsCategories, _this.newsCategories) &&
            (identical(other.selectedCategoryId, _this.selectedCategoryId) ||
                other.selectedCategoryId == _this.selectedCategoryId) &&
            (identical(other.selectedNews, _this.selectedNews) ||
                other.selectedNews == _this.selectedNews) &&
            const DeepCollectionEquality().equals(other.pois, _this.pois) &&
            const DeepCollectionEquality()
                .equals(other.gallery, _this.gallery) &&
            (identical(other.isLoadingNews, _this.isLoadingNews) ||
                other.isLoadingNews == _this.isLoadingNews) &&
            (identical(other.isLoadingPois, _this.isLoadingPois) ||
                other.isLoadingPois == _this.isLoadingPois) &&
            (identical(other.isLoadingGallery, _this.isLoadingGallery) ||
                other.isLoadingGallery == _this.isLoadingGallery) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error));
  }

  @override
  int get hashCode {
    final _this = this as CampusInfoState;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.newsList),
        const DeepCollectionEquality().hash(_this.newsCategories),
        _this.selectedCategoryId,
        _this.selectedNews,
        const DeepCollectionEquality().hash(_this.pois),
        const DeepCollectionEquality().hash(_this.gallery),
        _this.isLoadingNews,
        _this.isLoadingPois,
        _this.isLoadingGallery,
        _this.error);
  }

  @override
  String toString() {
    final _this = this as CampusInfoState;
    return 'CampusInfoState(newsList: ${_this.newsList}, newsCategories: ${_this.newsCategories}, selectedCategoryId: ${_this.selectedCategoryId}, selectedNews: ${_this.selectedNews}, pois: ${_this.pois}, gallery: ${_this.gallery}, isLoadingNews: ${_this.isLoadingNews}, isLoadingPois: ${_this.isLoadingPois}, isLoadingGallery: ${_this.isLoadingGallery}, error: ${_this.error})';
  }
}

/// @nodoc
abstract mixin class $CampusInfoStateCopyWith<$Res> {
  factory $CampusInfoStateCopyWith(
          CampusInfoState value, $Res Function(CampusInfoState) _then) =
      _$CampusInfoStateCopyWithImpl;
  @useResult
  $Res call(
      {List<NewsItem> newsList,
      List<NewsCategory> newsCategories,
      String? selectedCategoryId,
      NewsItem? selectedNews,
      List<POI> pois,
      List<GalleryItem> gallery,
      bool isLoadingNews,
      bool isLoadingPois,
      bool isLoadingGallery,
      String? error});

  $NewsItemCopyWith<$Res>? get selectedNews;
}

/// @nodoc
class _$CampusInfoStateCopyWithImpl<$Res>
    implements $CampusInfoStateCopyWith<$Res> {
  _$CampusInfoStateCopyWithImpl(this._self, this._then);

  final CampusInfoState _self;
  final $Res Function(CampusInfoState) _then;

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? newsList = null,
    Object? newsCategories = null,
    Object? selectedCategoryId = freezed,
    Object? selectedNews = freezed,
    Object? pois = null,
    Object? gallery = null,
    Object? isLoadingNews = null,
    Object? isLoadingPois = null,
    Object? isLoadingGallery = null,
    Object? error = freezed,
  }) {
    return _then(CampusInfoState(
      newsList: null == newsList
          ? _self.newsList
          : newsList // ignore: cast_nullable_to_non_nullable
              as List<NewsItem>,
      newsCategories: null == newsCategories
          ? _self.newsCategories
          : newsCategories // ignore: cast_nullable_to_non_nullable
              as List<NewsCategory>,
      selectedCategoryId: freezed == selectedCategoryId
          ? _self.selectedCategoryId
          : selectedCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedNews: freezed == selectedNews
          ? _self.selectedNews
          : selectedNews // ignore: cast_nullable_to_non_nullable
              as NewsItem?,
      pois: null == pois
          ? _self.pois
          : pois // ignore: cast_nullable_to_non_nullable
              as List<POI>,
      gallery: null == gallery
          ? _self.gallery
          : gallery // ignore: cast_nullable_to_non_nullable
              as List<GalleryItem>,
      isLoadingNews: null == isLoadingNews
          ? _self.isLoadingNews
          : isLoadingNews // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingPois: null == isLoadingPois
          ? _self.isLoadingPois
          : isLoadingPois // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingGallery: null == isLoadingGallery
          ? _self.isLoadingGallery
          : isLoadingGallery // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NewsItemCopyWith<$Res>? get selectedNews {
    if (_self.selectedNews == null) {
      return null;
    }

    return $NewsItemCopyWith<$Res>(_self.selectedNews!, (value) {
      return _then(_self.copyWith(selectedNews: value));
    });
  }
}

/// Adds pattern-matching-related methods to [CampusInfoState].
extension CampusInfoStatePatterns on CampusInfoState {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_CampusInfoState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_CampusInfoState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_CampusInfoState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            List<NewsItem> newsList,
            List<NewsCategory> newsCategories,
            String? selectedCategoryId,
            NewsItem? selectedNews,
            List<POI> pois,
            List<GalleryItem> gallery,
            bool isLoadingNews,
            bool isLoadingPois,
            bool isLoadingGallery,
            String? error)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState() when $default != null:
        return $default(
            _that.newsList,
            _that.newsCategories,
            _that.selectedCategoryId,
            _that.selectedNews,
            _that.pois,
            _that.gallery,
            _that.isLoadingNews,
            _that.isLoadingPois,
            _that.isLoadingGallery,
            _that.error);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            List<NewsItem> newsList,
            List<NewsCategory> newsCategories,
            String? selectedCategoryId,
            NewsItem? selectedNews,
            List<POI> pois,
            List<GalleryItem> gallery,
            bool isLoadingNews,
            bool isLoadingPois,
            bool isLoadingGallery,
            String? error)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState():
        return $default(
            _that.newsList,
            _that.newsCategories,
            _that.selectedCategoryId,
            _that.selectedNews,
            _that.pois,
            _that.gallery,
            _that.isLoadingNews,
            _that.isLoadingPois,
            _that.isLoadingGallery,
            _that.error);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            List<NewsItem> newsList,
            List<NewsCategory> newsCategories,
            String? selectedCategoryId,
            NewsItem? selectedNews,
            List<POI> pois,
            List<GalleryItem> gallery,
            bool isLoadingNews,
            bool isLoadingPois,
            bool isLoadingGallery,
            String? error)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CampusInfoState() when $default != null:
        return $default(
            _that.newsList,
            _that.newsCategories,
            _that.selectedCategoryId,
            _that.selectedNews,
            _that.pois,
            _that.gallery,
            _that.isLoadingNews,
            _that.isLoadingPois,
            _that.isLoadingGallery,
            _that.error);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CampusInfoState implements CampusInfoState {
  const _CampusInfoState(
      {List<NewsItem> newsList = const [],
      List<NewsCategory> newsCategories = const [],
      this.selectedCategoryId,
      this.selectedNews,
      List<POI> pois = const [],
      List<GalleryItem> gallery = const [],
      this.isLoadingNews = false,
      this.isLoadingPois = false,
      this.isLoadingGallery = false,
      this.error})
      : _newsList = newsList,
        _newsCategories = newsCategories,
        _pois = pois,
        _gallery = gallery;

  final List<NewsItem> _newsList;
  @override
  @JsonKey()
  List<NewsItem> get newsList {
    if (_newsList is EqualUnmodifiableListView) return _newsList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_newsList);
  }

  final List<NewsCategory> _newsCategories;
  @override
  @JsonKey()
  List<NewsCategory> get newsCategories {
    if (_newsCategories is EqualUnmodifiableListView) return _newsCategories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_newsCategories);
  }

  @override
  final String? selectedCategoryId;
  @override
  final NewsItem? selectedNews;
  final List<POI> _pois;
  @override
  @JsonKey()
  List<POI> get pois {
    if (_pois is EqualUnmodifiableListView) return _pois;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_pois);
  }

  final List<GalleryItem> _gallery;
  @override
  @JsonKey()
  List<GalleryItem> get gallery {
    if (_gallery is EqualUnmodifiableListView) return _gallery;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_gallery);
  }

  @override
  @JsonKey()
  final bool isLoadingNews;
  @override
  @JsonKey()
  final bool isLoadingPois;
  @override
  @JsonKey()
  final bool isLoadingGallery;
  @override
  final String? error;

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CampusInfoStateCopyWith<_CampusInfoState> get copyWith =>
      __$CampusInfoStateCopyWithImpl<_CampusInfoState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CampusInfoState &&
            const DeepCollectionEquality().equals(other.newsList, _newsList) &&
            const DeepCollectionEquality()
                .equals(other.newsCategories, _newsCategories) &&
            (identical(other.selectedCategoryId, selectedCategoryId) ||
                other.selectedCategoryId == selectedCategoryId) &&
            (identical(other.selectedNews, selectedNews) ||
                other.selectedNews == selectedNews) &&
            const DeepCollectionEquality().equals(other.pois, _pois) &&
            const DeepCollectionEquality().equals(other.gallery, _gallery) &&
            (identical(other.isLoadingNews, isLoadingNews) ||
                other.isLoadingNews == isLoadingNews) &&
            (identical(other.isLoadingPois, isLoadingPois) ||
                other.isLoadingPois == isLoadingPois) &&
            (identical(other.isLoadingGallery, isLoadingGallery) ||
                other.isLoadingGallery == isLoadingGallery) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_newsList),
        const DeepCollectionEquality().hash(_newsCategories),
        selectedCategoryId,
        selectedNews,
        const DeepCollectionEquality().hash(_pois),
        const DeepCollectionEquality().hash(_gallery),
        isLoadingNews,
        isLoadingPois,
        isLoadingGallery,
        error);
  }

  @override
  String toString() {
    return 'CampusInfoState(newsList: $newsList, newsCategories: $newsCategories, selectedCategoryId: $selectedCategoryId, selectedNews: $selectedNews, pois: $pois, gallery: $gallery, isLoadingNews: $isLoadingNews, isLoadingPois: $isLoadingPois, isLoadingGallery: $isLoadingGallery, error: $error)';
  }
}

/// @nodoc
abstract mixin class _$CampusInfoStateCopyWith<$Res>
    implements $CampusInfoStateCopyWith<$Res> {
  factory _$CampusInfoStateCopyWith(
          _CampusInfoState value, $Res Function(_CampusInfoState) _then) =
      __$CampusInfoStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<NewsItem> newsList,
      List<NewsCategory> newsCategories,
      String? selectedCategoryId,
      NewsItem? selectedNews,
      List<POI> pois,
      List<GalleryItem> gallery,
      bool isLoadingNews,
      bool isLoadingPois,
      bool isLoadingGallery,
      String? error});

  @override
  $NewsItemCopyWith<$Res>? get selectedNews;
}

/// @nodoc
class __$CampusInfoStateCopyWithImpl<$Res>
    implements _$CampusInfoStateCopyWith<$Res> {
  __$CampusInfoStateCopyWithImpl(this._self, this._then);

  final _CampusInfoState _self;
  final $Res Function(_CampusInfoState) _then;

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? newsList = null,
    Object? newsCategories = null,
    Object? selectedCategoryId = freezed,
    Object? selectedNews = freezed,
    Object? pois = null,
    Object? gallery = null,
    Object? isLoadingNews = null,
    Object? isLoadingPois = null,
    Object? isLoadingGallery = null,
    Object? error = freezed,
  }) {
    return _then(_CampusInfoState(
      newsList: null == newsList
          ? _self._newsList
          : newsList // ignore: cast_nullable_to_non_nullable
              as List<NewsItem>,
      newsCategories: null == newsCategories
          ? _self._newsCategories
          : newsCategories // ignore: cast_nullable_to_non_nullable
              as List<NewsCategory>,
      selectedCategoryId: freezed == selectedCategoryId
          ? _self.selectedCategoryId
          : selectedCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedNews: freezed == selectedNews
          ? _self.selectedNews
          : selectedNews // ignore: cast_nullable_to_non_nullable
              as NewsItem?,
      pois: null == pois
          ? _self._pois
          : pois // ignore: cast_nullable_to_non_nullable
              as List<POI>,
      gallery: null == gallery
          ? _self._gallery
          : gallery // ignore: cast_nullable_to_non_nullable
              as List<GalleryItem>,
      isLoadingNews: null == isLoadingNews
          ? _self.isLoadingNews
          : isLoadingNews // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingPois: null == isLoadingPois
          ? _self.isLoadingPois
          : isLoadingPois // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingGallery: null == isLoadingGallery
          ? _self.isLoadingGallery
          : isLoadingGallery // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of CampusInfoState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NewsItemCopyWith<$Res>? get selectedNews {
    if (_self.selectedNews == null) {
      return null;
    }

    return $NewsItemCopyWith<$Res>(_self.selectedNews!, (value) {
      return _then(_self.copyWith(selectedNews: value));
    });
  }
}

// dart format on
