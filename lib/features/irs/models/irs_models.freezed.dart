// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'irs_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IrsQuestionnaire {
  String get id;
  String get title;
  String get description;
  String get startTime;
  String get endTime;
  bool get isActive;
  int get questionCount;
  String? get category;
  String? get targetAudience;
  bool get isSubmitted;

  /// Create a copy of IrsQuestionnaire
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireCopyWith<IrsQuestionnaire> get copyWith =>
      _$IrsQuestionnaireCopyWithImpl<IrsQuestionnaire>(
          this as IrsQuestionnaire, _$identity);

  /// Serializes this IrsQuestionnaire to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsQuestionnaire;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsQuestionnaire &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.isActive, _this.isActive) ||
                other.isActive == _this.isActive) &&
            (identical(other.questionCount, _this.questionCount) ||
                other.questionCount == _this.questionCount) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.targetAudience, _this.targetAudience) ||
                other.targetAudience == _this.targetAudience) &&
            (identical(other.isSubmitted, _this.isSubmitted) ||
                other.isSubmitted == _this.isSubmitted));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsQuestionnaire;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.title,
        _this.description,
        _this.startTime,
        _this.endTime,
        _this.isActive,
        _this.questionCount,
        _this.category,
        _this.targetAudience,
        _this.isSubmitted);
  }

  @override
  String toString() {
    final _this = this as IrsQuestionnaire;
    return 'IrsQuestionnaire(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, isActive: ${_this.isActive}, questionCount: ${_this.questionCount}, category: ${_this.category}, targetAudience: ${_this.targetAudience}, isSubmitted: ${_this.isSubmitted})';
  }
}

/// @nodoc
abstract mixin class $IrsQuestionnaireCopyWith<$Res> {
  factory $IrsQuestionnaireCopyWith(
          IrsQuestionnaire value, $Res Function(IrsQuestionnaire) _then) =
      _$IrsQuestionnaireCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String startTime,
      String endTime,
      bool isActive,
      int questionCount,
      String? category,
      String? targetAudience,
      bool isSubmitted});
}

/// @nodoc
class _$IrsQuestionnaireCopyWithImpl<$Res>
    implements $IrsQuestionnaireCopyWith<$Res> {
  _$IrsQuestionnaireCopyWithImpl(this._self, this._then);

  final IrsQuestionnaire _self;
  final $Res Function(IrsQuestionnaire) _then;

  /// Create a copy of IrsQuestionnaire
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? isActive = null,
    Object? questionCount = null,
    Object? category = freezed,
    Object? targetAudience = freezed,
    Object? isSubmitted = null,
  }) {
    return _then(IrsQuestionnaire(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      questionCount: null == questionCount
          ? _self.questionCount
          : questionCount // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      targetAudience: freezed == targetAudience
          ? _self.targetAudience
          : targetAudience // ignore: cast_nullable_to_non_nullable
              as String?,
      isSubmitted: null == isSubmitted
          ? _self.isSubmitted
          : isSubmitted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsQuestionnaire].
extension IrsQuestionnairePatterns on IrsQuestionnaire {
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
    TResult Function(_IrsQuestionnaire value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire() when $default != null:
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
    TResult Function(_IrsQuestionnaire value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire():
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
    TResult? Function(_IrsQuestionnaire value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire() when $default != null:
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
            String description,
            String startTime,
            String endTime,
            bool isActive,
            int questionCount,
            String? category,
            String? targetAudience,
            bool isSubmitted)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.startTime,
            _that.endTime,
            _that.isActive,
            _that.questionCount,
            _that.category,
            _that.targetAudience,
            _that.isSubmitted);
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
            String description,
            String startTime,
            String endTime,
            bool isActive,
            int questionCount,
            String? category,
            String? targetAudience,
            bool isSubmitted)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire():
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.startTime,
            _that.endTime,
            _that.isActive,
            _that.questionCount,
            _that.category,
            _that.targetAudience,
            _that.isSubmitted);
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
            String description,
            String startTime,
            String endTime,
            bool isActive,
            int questionCount,
            String? category,
            String? targetAudience,
            bool isSubmitted)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaire() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.startTime,
            _that.endTime,
            _that.isActive,
            _that.questionCount,
            _that.category,
            _that.targetAudience,
            _that.isSubmitted);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsQuestionnaire implements IrsQuestionnaire {
  const _IrsQuestionnaire(
      {required this.id,
      required this.title,
      required this.description,
      required this.startTime,
      required this.endTime,
      required this.isActive,
      required this.questionCount,
      this.category,
      this.targetAudience,
      this.isSubmitted = false});
  factory _IrsQuestionnaire.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionnaireFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final String startTime;
  @override
  final String endTime;
  @override
  final bool isActive;
  @override
  final int questionCount;
  @override
  final String? category;
  @override
  final String? targetAudience;
  @override
  @JsonKey()
  final bool isSubmitted;

  /// Create a copy of IrsQuestionnaire
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsQuestionnaireCopyWith<_IrsQuestionnaire> get copyWith =>
      __$IrsQuestionnaireCopyWithImpl<_IrsQuestionnaire>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsQuestionnaireToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsQuestionnaire &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.questionCount, questionCount) ||
                other.questionCount == questionCount) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.targetAudience, targetAudience) ||
                other.targetAudience == targetAudience) &&
            (identical(other.isSubmitted, isSubmitted) ||
                other.isSubmitted == isSubmitted));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, description, startTime, endTime,
        isActive, questionCount, category, targetAudience, isSubmitted);
  }

  @override
  String toString() {
    return 'IrsQuestionnaire(id: $id, title: $title, description: $description, startTime: $startTime, endTime: $endTime, isActive: $isActive, questionCount: $questionCount, category: $category, targetAudience: $targetAudience, isSubmitted: $isSubmitted)';
  }
}

/// @nodoc
abstract mixin class _$IrsQuestionnaireCopyWith<$Res>
    implements $IrsQuestionnaireCopyWith<$Res> {
  factory _$IrsQuestionnaireCopyWith(
          _IrsQuestionnaire value, $Res Function(_IrsQuestionnaire) _then) =
      __$IrsQuestionnaireCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      String startTime,
      String endTime,
      bool isActive,
      int questionCount,
      String? category,
      String? targetAudience,
      bool isSubmitted});
}

/// @nodoc
class __$IrsQuestionnaireCopyWithImpl<$Res>
    implements _$IrsQuestionnaireCopyWith<$Res> {
  __$IrsQuestionnaireCopyWithImpl(this._self, this._then);

  final _IrsQuestionnaire _self;
  final $Res Function(_IrsQuestionnaire) _then;

  /// Create a copy of IrsQuestionnaire
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? isActive = null,
    Object? questionCount = null,
    Object? category = freezed,
    Object? targetAudience = freezed,
    Object? isSubmitted = null,
  }) {
    return _then(_IrsQuestionnaire(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      questionCount: null == questionCount
          ? _self.questionCount
          : questionCount // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      targetAudience: freezed == targetAudience
          ? _self.targetAudience
          : targetAudience // ignore: cast_nullable_to_non_nullable
              as String?,
      isSubmitted: null == isSubmitted
          ? _self.isSubmitted
          : isSubmitted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$IrsQuestion {
  String get id;
  String get questionnaireId;
  int get sequence;
  String get content;
  IrsQuestionType get type;
  List<IrsOption> get options;
  bool get isRequired;
  String? get description;
  int? get maxSelections;

  /// Create a copy of IrsQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsQuestionCopyWith<IrsQuestion> get copyWith =>
      _$IrsQuestionCopyWithImpl<IrsQuestion>(this as IrsQuestion, _$identity);

  /// Serializes this IrsQuestion to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsQuestion &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.questionnaireId, _this.questionnaireId) ||
                other.questionnaireId == _this.questionnaireId) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.content, _this.content) ||
                other.content == _this.content) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            const DeepCollectionEquality()
                .equals(other.options, _this.options) &&
            (identical(other.isRequired, _this.isRequired) ||
                other.isRequired == _this.isRequired) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.maxSelections, _this.maxSelections) ||
                other.maxSelections == _this.maxSelections));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsQuestion;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.questionnaireId,
        _this.sequence,
        _this.content,
        _this.type,
        const DeepCollectionEquality().hash(_this.options),
        _this.isRequired,
        _this.description,
        _this.maxSelections);
  }

  @override
  String toString() {
    final _this = this as IrsQuestion;
    return 'IrsQuestion(id: ${_this.id}, questionnaireId: ${_this.questionnaireId}, sequence: ${_this.sequence}, content: ${_this.content}, type: ${_this.type}, options: ${_this.options}, isRequired: ${_this.isRequired}, description: ${_this.description}, maxSelections: ${_this.maxSelections})';
  }
}

/// @nodoc
abstract mixin class $IrsQuestionCopyWith<$Res> {
  factory $IrsQuestionCopyWith(
          IrsQuestion value, $Res Function(IrsQuestion) _then) =
      _$IrsQuestionCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String questionnaireId,
      int sequence,
      String content,
      IrsQuestionType type,
      List<IrsOption> options,
      bool isRequired,
      String? description,
      int? maxSelections});
}

/// @nodoc
class _$IrsQuestionCopyWithImpl<$Res> implements $IrsQuestionCopyWith<$Res> {
  _$IrsQuestionCopyWithImpl(this._self, this._then);

  final IrsQuestion _self;
  final $Res Function(IrsQuestion) _then;

  /// Create a copy of IrsQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? questionnaireId = null,
    Object? sequence = null,
    Object? content = null,
    Object? type = null,
    Object? options = null,
    Object? isRequired = null,
    Object? description = freezed,
    Object? maxSelections = freezed,
  }) {
    return _then(IrsQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      questionnaireId: null == questionnaireId
          ? _self.questionnaireId
          : questionnaireId // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as IrsQuestionType,
      options: null == options
          ? _self.options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsOption>,
      isRequired: null == isRequired
          ? _self.isRequired
          : isRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      maxSelections: freezed == maxSelections
          ? _self.maxSelections
          : maxSelections // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsQuestion].
extension IrsQuestionPatterns on IrsQuestion {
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
    TResult Function(_IrsQuestion value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion() when $default != null:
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
    TResult Function(_IrsQuestion value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion():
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
    TResult? Function(_IrsQuestion value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion() when $default != null:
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
            String questionnaireId,
            int sequence,
            String content,
            IrsQuestionType type,
            List<IrsOption> options,
            bool isRequired,
            String? description,
            int? maxSelections)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion() when $default != null:
        return $default(
            _that.id,
            _that.questionnaireId,
            _that.sequence,
            _that.content,
            _that.type,
            _that.options,
            _that.isRequired,
            _that.description,
            _that.maxSelections);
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
            String questionnaireId,
            int sequence,
            String content,
            IrsQuestionType type,
            List<IrsOption> options,
            bool isRequired,
            String? description,
            int? maxSelections)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion():
        return $default(
            _that.id,
            _that.questionnaireId,
            _that.sequence,
            _that.content,
            _that.type,
            _that.options,
            _that.isRequired,
            _that.description,
            _that.maxSelections);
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
            String questionnaireId,
            int sequence,
            String content,
            IrsQuestionType type,
            List<IrsOption> options,
            bool isRequired,
            String? description,
            int? maxSelections)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestion() when $default != null:
        return $default(
            _that.id,
            _that.questionnaireId,
            _that.sequence,
            _that.content,
            _that.type,
            _that.options,
            _that.isRequired,
            _that.description,
            _that.maxSelections);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsQuestion implements IrsQuestion {
  const _IrsQuestion(
      {required this.id,
      required this.questionnaireId,
      required this.sequence,
      required this.content,
      required this.type,
      required List<IrsOption> options,
      required this.isRequired,
      this.description,
      this.maxSelections})
      : _options = options;
  factory _IrsQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionFromJson(json);

  @override
  final String id;
  @override
  final String questionnaireId;
  @override
  final int sequence;
  @override
  final String content;
  @override
  final IrsQuestionType type;
  final List<IrsOption> _options;
  @override
  List<IrsOption> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  @override
  final bool isRequired;
  @override
  final String? description;
  @override
  final int? maxSelections;

  /// Create a copy of IrsQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsQuestionCopyWith<_IrsQuestion> get copyWith =>
      __$IrsQuestionCopyWithImpl<_IrsQuestion>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsQuestionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsQuestion &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.questionnaireId, questionnaireId) ||
                other.questionnaireId == questionnaireId) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other.options, _options) &&
            (identical(other.isRequired, isRequired) ||
                other.isRequired == isRequired) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.maxSelections, maxSelections) ||
                other.maxSelections == maxSelections));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        questionnaireId,
        sequence,
        content,
        type,
        const DeepCollectionEquality().hash(_options),
        isRequired,
        description,
        maxSelections);
  }

  @override
  String toString() {
    return 'IrsQuestion(id: $id, questionnaireId: $questionnaireId, sequence: $sequence, content: $content, type: $type, options: $options, isRequired: $isRequired, description: $description, maxSelections: $maxSelections)';
  }
}

/// @nodoc
abstract mixin class _$IrsQuestionCopyWith<$Res>
    implements $IrsQuestionCopyWith<$Res> {
  factory _$IrsQuestionCopyWith(
          _IrsQuestion value, $Res Function(_IrsQuestion) _then) =
      __$IrsQuestionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String questionnaireId,
      int sequence,
      String content,
      IrsQuestionType type,
      List<IrsOption> options,
      bool isRequired,
      String? description,
      int? maxSelections});
}

/// @nodoc
class __$IrsQuestionCopyWithImpl<$Res> implements _$IrsQuestionCopyWith<$Res> {
  __$IrsQuestionCopyWithImpl(this._self, this._then);

  final _IrsQuestion _self;
  final $Res Function(_IrsQuestion) _then;

  /// Create a copy of IrsQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? questionnaireId = null,
    Object? sequence = null,
    Object? content = null,
    Object? type = null,
    Object? options = null,
    Object? isRequired = null,
    Object? description = freezed,
    Object? maxSelections = freezed,
  }) {
    return _then(_IrsQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      questionnaireId: null == questionnaireId
          ? _self.questionnaireId
          : questionnaireId // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as IrsQuestionType,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsOption>,
      isRequired: null == isRequired
          ? _self.isRequired
          : isRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      maxSelections: freezed == maxSelections
          ? _self.maxSelections
          : maxSelections // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
mixin _$IrsOption {
  String get id;
  String get content;
  int? get score;

  /// Create a copy of IrsOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsOptionCopyWith<IrsOption> get copyWith =>
      _$IrsOptionCopyWithImpl<IrsOption>(this as IrsOption, _$identity);

  /// Serializes this IrsOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsOption &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.content, _this.content) ||
                other.content == _this.content) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsOption;
    return Object.hash(runtimeType, _this.id, _this.content, _this.score);
  }

  @override
  String toString() {
    final _this = this as IrsOption;
    return 'IrsOption(id: ${_this.id}, content: ${_this.content}, score: ${_this.score})';
  }
}

/// @nodoc
abstract mixin class $IrsOptionCopyWith<$Res> {
  factory $IrsOptionCopyWith(IrsOption value, $Res Function(IrsOption) _then) =
      _$IrsOptionCopyWithImpl;
  @useResult
  $Res call({String id, String content, int? score});
}

/// @nodoc
class _$IrsOptionCopyWithImpl<$Res> implements $IrsOptionCopyWith<$Res> {
  _$IrsOptionCopyWithImpl(this._self, this._then);

  final IrsOption _self;
  final $Res Function(IrsOption) _then;

  /// Create a copy of IrsOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? score = freezed,
  }) {
    return _then(IrsOption(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      score: freezed == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsOption].
extension IrsOptionPatterns on IrsOption {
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
    TResult Function(_IrsOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsOption() when $default != null:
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
    TResult Function(_IrsOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsOption():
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
    TResult? Function(_IrsOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsOption() when $default != null:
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
    TResult Function(String id, String content, int? score)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsOption() when $default != null:
        return $default(_that.id, _that.content, _that.score);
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
    TResult Function(String id, String content, int? score) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsOption():
        return $default(_that.id, _that.content, _that.score);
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
    TResult? Function(String id, String content, int? score)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsOption() when $default != null:
        return $default(_that.id, _that.content, _that.score);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsOption implements IrsOption {
  const _IrsOption({required this.id, required this.content, this.score});
  factory _IrsOption.fromJson(Map<String, dynamic> json) =>
      _$IrsOptionFromJson(json);

  @override
  final String id;
  @override
  final String content;
  @override
  final int? score;

  /// Create a copy of IrsOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsOptionCopyWith<_IrsOption> get copyWith =>
      __$IrsOptionCopyWithImpl<_IrsOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsOptionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsOption &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.score, score) || other.score == score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, content, score);
  }

  @override
  String toString() {
    return 'IrsOption(id: $id, content: $content, score: $score)';
  }
}

/// @nodoc
abstract mixin class _$IrsOptionCopyWith<$Res>
    implements $IrsOptionCopyWith<$Res> {
  factory _$IrsOptionCopyWith(
          _IrsOption value, $Res Function(_IrsOption) _then) =
      __$IrsOptionCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String content, int? score});
}

/// @nodoc
class __$IrsOptionCopyWithImpl<$Res> implements _$IrsOptionCopyWith<$Res> {
  __$IrsOptionCopyWithImpl(this._self, this._then);

  final _IrsOption _self;
  final $Res Function(_IrsOption) _then;

  /// Create a copy of IrsOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? score = freezed,
  }) {
    return _then(_IrsOption(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      score: freezed == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
mixin _$IrsSubmissionRequest {
  String get questionnaireId;
  List<IrsAnswer> get answers;
  String? get userId;

  /// Create a copy of IrsSubmissionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsSubmissionRequestCopyWith<IrsSubmissionRequest> get copyWith =>
      _$IrsSubmissionRequestCopyWithImpl<IrsSubmissionRequest>(
          this as IrsSubmissionRequest, _$identity);

  /// Serializes this IrsSubmissionRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsSubmissionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsSubmissionRequest &&
            (identical(other.questionnaireId, _this.questionnaireId) ||
                other.questionnaireId == _this.questionnaireId) &&
            const DeepCollectionEquality()
                .equals(other.answers, _this.answers) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsSubmissionRequest;
    return Object.hash(runtimeType, _this.questionnaireId,
        const DeepCollectionEquality().hash(_this.answers), _this.userId);
  }

  @override
  String toString() {
    final _this = this as IrsSubmissionRequest;
    return 'IrsSubmissionRequest(questionnaireId: ${_this.questionnaireId}, answers: ${_this.answers}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $IrsSubmissionRequestCopyWith<$Res> {
  factory $IrsSubmissionRequestCopyWith(IrsSubmissionRequest value,
          $Res Function(IrsSubmissionRequest) _then) =
      _$IrsSubmissionRequestCopyWithImpl;
  @useResult
  $Res call({String questionnaireId, List<IrsAnswer> answers, String? userId});
}

/// @nodoc
class _$IrsSubmissionRequestCopyWithImpl<$Res>
    implements $IrsSubmissionRequestCopyWith<$Res> {
  _$IrsSubmissionRequestCopyWithImpl(this._self, this._then);

  final IrsSubmissionRequest _self;
  final $Res Function(IrsSubmissionRequest) _then;

  /// Create a copy of IrsSubmissionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionnaireId = null,
    Object? answers = null,
    Object? userId = freezed,
  }) {
    return _then(IrsSubmissionRequest(
      questionnaireId: null == questionnaireId
          ? _self.questionnaireId
          : questionnaireId // ignore: cast_nullable_to_non_nullable
              as String,
      answers: null == answers
          ? _self.answers
          : answers // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswer>,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsSubmissionRequest].
extension IrsSubmissionRequestPatterns on IrsSubmissionRequest {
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
    TResult Function(_IrsSubmissionRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest() when $default != null:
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
    TResult Function(_IrsSubmissionRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest():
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
    TResult? Function(_IrsSubmissionRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest() when $default != null:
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
            String questionnaireId, List<IrsAnswer> answers, String? userId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest() when $default != null:
        return $default(_that.questionnaireId, _that.answers, _that.userId);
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
            String questionnaireId, List<IrsAnswer> answers, String? userId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest():
        return $default(_that.questionnaireId, _that.answers, _that.userId);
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
            String questionnaireId, List<IrsAnswer> answers, String? userId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionRequest() when $default != null:
        return $default(_that.questionnaireId, _that.answers, _that.userId);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsSubmissionRequest implements IrsSubmissionRequest {
  const _IrsSubmissionRequest(
      {required this.questionnaireId,
      required List<IrsAnswer> answers,
      this.userId})
      : _answers = answers;
  factory _IrsSubmissionRequest.fromJson(Map<String, dynamic> json) =>
      _$IrsSubmissionRequestFromJson(json);

  @override
  final String questionnaireId;
  final List<IrsAnswer> _answers;
  @override
  List<IrsAnswer> get answers {
    if (_answers is EqualUnmodifiableListView) return _answers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answers);
  }

  @override
  final String? userId;

  /// Create a copy of IrsSubmissionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsSubmissionRequestCopyWith<_IrsSubmissionRequest> get copyWith =>
      __$IrsSubmissionRequestCopyWithImpl<_IrsSubmissionRequest>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsSubmissionRequestToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsSubmissionRequest &&
            (identical(other.questionnaireId, questionnaireId) ||
                other.questionnaireId == questionnaireId) &&
            const DeepCollectionEquality().equals(other.answers, _answers) &&
            (identical(other.userId, userId) || other.userId == userId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, questionnaireId,
        const DeepCollectionEquality().hash(_answers), userId);
  }

  @override
  String toString() {
    return 'IrsSubmissionRequest(questionnaireId: $questionnaireId, answers: $answers, userId: $userId)';
  }
}

/// @nodoc
abstract mixin class _$IrsSubmissionRequestCopyWith<$Res>
    implements $IrsSubmissionRequestCopyWith<$Res> {
  factory _$IrsSubmissionRequestCopyWith(_IrsSubmissionRequest value,
          $Res Function(_IrsSubmissionRequest) _then) =
      __$IrsSubmissionRequestCopyWithImpl;
  @override
  @useResult
  $Res call({String questionnaireId, List<IrsAnswer> answers, String? userId});
}

/// @nodoc
class __$IrsSubmissionRequestCopyWithImpl<$Res>
    implements _$IrsSubmissionRequestCopyWith<$Res> {
  __$IrsSubmissionRequestCopyWithImpl(this._self, this._then);

  final _IrsSubmissionRequest _self;
  final $Res Function(_IrsSubmissionRequest) _then;

  /// Create a copy of IrsSubmissionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionnaireId = null,
    Object? answers = null,
    Object? userId = freezed,
  }) {
    return _then(_IrsSubmissionRequest(
      questionnaireId: null == questionnaireId
          ? _self.questionnaireId
          : questionnaireId // ignore: cast_nullable_to_non_nullable
              as String,
      answers: null == answers
          ? _self._answers
          : answers // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswer>,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$IrsAnswer {
  String get questionId;
  List<String> get optionIds;
  String? get textAnswer;

  /// Create a copy of IrsAnswer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsAnswerCopyWith<IrsAnswer> get copyWith =>
      _$IrsAnswerCopyWithImpl<IrsAnswer>(this as IrsAnswer, _$identity);

  /// Serializes this IrsAnswer to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsAnswer;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsAnswer &&
            (identical(other.questionId, _this.questionId) ||
                other.questionId == _this.questionId) &&
            const DeepCollectionEquality()
                .equals(other.optionIds, _this.optionIds) &&
            (identical(other.textAnswer, _this.textAnswer) ||
                other.textAnswer == _this.textAnswer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsAnswer;
    return Object.hash(runtimeType, _this.questionId,
        const DeepCollectionEquality().hash(_this.optionIds), _this.textAnswer);
  }

  @override
  String toString() {
    final _this = this as IrsAnswer;
    return 'IrsAnswer(questionId: ${_this.questionId}, optionIds: ${_this.optionIds}, textAnswer: ${_this.textAnswer})';
  }
}

/// @nodoc
abstract mixin class $IrsAnswerCopyWith<$Res> {
  factory $IrsAnswerCopyWith(IrsAnswer value, $Res Function(IrsAnswer) _then) =
      _$IrsAnswerCopyWithImpl;
  @useResult
  $Res call({String questionId, List<String> optionIds, String? textAnswer});
}

/// @nodoc
class _$IrsAnswerCopyWithImpl<$Res> implements $IrsAnswerCopyWith<$Res> {
  _$IrsAnswerCopyWithImpl(this._self, this._then);

  final IrsAnswer _self;
  final $Res Function(IrsAnswer) _then;

  /// Create a copy of IrsAnswer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionId = null,
    Object? optionIds = null,
    Object? textAnswer = freezed,
  }) {
    return _then(IrsAnswer(
      questionId: null == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String,
      optionIds: null == optionIds
          ? _self.optionIds
          : optionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      textAnswer: freezed == textAnswer
          ? _self.textAnswer
          : textAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsAnswer].
extension IrsAnswerPatterns on IrsAnswer {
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
    TResult Function(_IrsAnswer value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer() when $default != null:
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
    TResult Function(_IrsAnswer value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer():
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
    TResult? Function(_IrsAnswer value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer() when $default != null:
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
            String questionId, List<String> optionIds, String? textAnswer)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer() when $default != null:
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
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
            String questionId, List<String> optionIds, String? textAnswer)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer():
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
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
            String questionId, List<String> optionIds, String? textAnswer)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswer() when $default != null:
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsAnswer implements IrsAnswer {
  const _IrsAnswer(
      {required this.questionId,
      required List<String> optionIds,
      this.textAnswer})
      : _optionIds = optionIds;
  factory _IrsAnswer.fromJson(Map<String, dynamic> json) =>
      _$IrsAnswerFromJson(json);

  @override
  final String questionId;
  final List<String> _optionIds;
  @override
  List<String> get optionIds {
    if (_optionIds is EqualUnmodifiableListView) return _optionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_optionIds);
  }

  @override
  final String? textAnswer;

  /// Create a copy of IrsAnswer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsAnswerCopyWith<_IrsAnswer> get copyWith =>
      __$IrsAnswerCopyWithImpl<_IrsAnswer>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsAnswerToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsAnswer &&
            (identical(other.questionId, questionId) ||
                other.questionId == questionId) &&
            const DeepCollectionEquality()
                .equals(other.optionIds, _optionIds) &&
            (identical(other.textAnswer, textAnswer) ||
                other.textAnswer == textAnswer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, questionId,
        const DeepCollectionEquality().hash(_optionIds), textAnswer);
  }

  @override
  String toString() {
    return 'IrsAnswer(questionId: $questionId, optionIds: $optionIds, textAnswer: $textAnswer)';
  }
}

/// @nodoc
abstract mixin class _$IrsAnswerCopyWith<$Res>
    implements $IrsAnswerCopyWith<$Res> {
  factory _$IrsAnswerCopyWith(
          _IrsAnswer value, $Res Function(_IrsAnswer) _then) =
      __$IrsAnswerCopyWithImpl;
  @override
  @useResult
  $Res call({String questionId, List<String> optionIds, String? textAnswer});
}

/// @nodoc
class __$IrsAnswerCopyWithImpl<$Res> implements _$IrsAnswerCopyWith<$Res> {
  __$IrsAnswerCopyWithImpl(this._self, this._then);

  final _IrsAnswer _self;
  final $Res Function(_IrsAnswer) _then;

  /// Create a copy of IrsAnswer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionId = null,
    Object? optionIds = null,
    Object? textAnswer = freezed,
  }) {
    return _then(_IrsAnswer(
      questionId: null == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String,
      optionIds: null == optionIds
          ? _self._optionIds
          : optionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      textAnswer: freezed == textAnswer
          ? _self.textAnswer
          : textAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$IrsSubmissionResponse {
  bool get success;
  String get message;
  String? get submissionId;
  int get score;

  /// Create a copy of IrsSubmissionResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsSubmissionResponseCopyWith<IrsSubmissionResponse> get copyWith =>
      _$IrsSubmissionResponseCopyWithImpl<IrsSubmissionResponse>(
          this as IrsSubmissionResponse, _$identity);

  /// Serializes this IrsSubmissionResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsSubmissionResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsSubmissionResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.submissionId, _this.submissionId) ||
                other.submissionId == _this.submissionId) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsSubmissionResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        _this.submissionId, _this.score);
  }

  @override
  String toString() {
    final _this = this as IrsSubmissionResponse;
    return 'IrsSubmissionResponse(success: ${_this.success}, message: ${_this.message}, submissionId: ${_this.submissionId}, score: ${_this.score})';
  }
}

/// @nodoc
abstract mixin class $IrsSubmissionResponseCopyWith<$Res> {
  factory $IrsSubmissionResponseCopyWith(IrsSubmissionResponse value,
          $Res Function(IrsSubmissionResponse) _then) =
      _$IrsSubmissionResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, String? submissionId, int score});
}

/// @nodoc
class _$IrsSubmissionResponseCopyWithImpl<$Res>
    implements $IrsSubmissionResponseCopyWith<$Res> {
  _$IrsSubmissionResponseCopyWithImpl(this._self, this._then);

  final IrsSubmissionResponse _self;
  final $Res Function(IrsSubmissionResponse) _then;

  /// Create a copy of IrsSubmissionResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? submissionId = freezed,
    Object? score = null,
  }) {
    return _then(IrsSubmissionResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      submissionId: freezed == submissionId
          ? _self.submissionId
          : submissionId // ignore: cast_nullable_to_non_nullable
              as String?,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsSubmissionResponse].
extension IrsSubmissionResponsePatterns on IrsSubmissionResponse {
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
    TResult Function(_IrsSubmissionResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse() when $default != null:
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
    TResult Function(_IrsSubmissionResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse():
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
    TResult? Function(_IrsSubmissionResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse() when $default != null:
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
            bool success, String message, String? submissionId, int score)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse() when $default != null:
        return $default(
            _that.success, _that.message, _that.submissionId, _that.score);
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
            bool success, String message, String? submissionId, int score)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse():
        return $default(
            _that.success, _that.message, _that.submissionId, _that.score);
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
            bool success, String message, String? submissionId, int score)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubmissionResponse() when $default != null:
        return $default(
            _that.success, _that.message, _that.submissionId, _that.score);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsSubmissionResponse implements IrsSubmissionResponse {
  const _IrsSubmissionResponse(
      {required this.success,
      required this.message,
      this.submissionId,
      this.score = 0});
  factory _IrsSubmissionResponse.fromJson(Map<String, dynamic> json) =>
      _$IrsSubmissionResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final String? submissionId;
  @override
  @JsonKey()
  final int score;

  /// Create a copy of IrsSubmissionResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsSubmissionResponseCopyWith<_IrsSubmissionResponse> get copyWith =>
      __$IrsSubmissionResponseCopyWithImpl<_IrsSubmissionResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsSubmissionResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsSubmissionResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.submissionId, submissionId) ||
                other.submissionId == submissionId) &&
            (identical(other.score, score) || other.score == score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message, submissionId, score);
  }

  @override
  String toString() {
    return 'IrsSubmissionResponse(success: $success, message: $message, submissionId: $submissionId, score: $score)';
  }
}

/// @nodoc
abstract mixin class _$IrsSubmissionResponseCopyWith<$Res>
    implements $IrsSubmissionResponseCopyWith<$Res> {
  factory _$IrsSubmissionResponseCopyWith(_IrsSubmissionResponse value,
          $Res Function(_IrsSubmissionResponse) _then) =
      __$IrsSubmissionResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, String? submissionId, int score});
}

/// @nodoc
class __$IrsSubmissionResponseCopyWithImpl<$Res>
    implements _$IrsSubmissionResponseCopyWith<$Res> {
  __$IrsSubmissionResponseCopyWithImpl(this._self, this._then);

  final _IrsSubmissionResponse _self;
  final $Res Function(_IrsSubmissionResponse) _then;

  /// Create a copy of IrsSubmissionResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? submissionId = freezed,
    Object? score = null,
  }) {
    return _then(_IrsSubmissionResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      submissionId: freezed == submissionId
          ? _self.submissionId
          : submissionId // ignore: cast_nullable_to_non_nullable
              as String?,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$IrsQuestionnaireDetail {
  IrsQuestionnaire get questionnaire;
  List<IrsQuestion> get questions;

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireDetailCopyWith<IrsQuestionnaireDetail> get copyWith =>
      _$IrsQuestionnaireDetailCopyWithImpl<IrsQuestionnaireDetail>(
          this as IrsQuestionnaireDetail, _$identity);

  /// Serializes this IrsQuestionnaireDetail to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsQuestionnaireDetail;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsQuestionnaireDetail &&
            (identical(other.questionnaire, _this.questionnaire) ||
                other.questionnaire == _this.questionnaire) &&
            const DeepCollectionEquality()
                .equals(other.questions, _this.questions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsQuestionnaireDetail;
    return Object.hash(runtimeType, _this.questionnaire,
        const DeepCollectionEquality().hash(_this.questions));
  }

  @override
  String toString() {
    final _this = this as IrsQuestionnaireDetail;
    return 'IrsQuestionnaireDetail(questionnaire: ${_this.questionnaire}, questions: ${_this.questions})';
  }
}

/// @nodoc
abstract mixin class $IrsQuestionnaireDetailCopyWith<$Res> {
  factory $IrsQuestionnaireDetailCopyWith(IrsQuestionnaireDetail value,
          $Res Function(IrsQuestionnaireDetail) _then) =
      _$IrsQuestionnaireDetailCopyWithImpl;
  @useResult
  $Res call({IrsQuestionnaire questionnaire, List<IrsQuestion> questions});

  $IrsQuestionnaireCopyWith<$Res> get questionnaire;
}

/// @nodoc
class _$IrsQuestionnaireDetailCopyWithImpl<$Res>
    implements $IrsQuestionnaireDetailCopyWith<$Res> {
  _$IrsQuestionnaireDetailCopyWithImpl(this._self, this._then);

  final IrsQuestionnaireDetail _self;
  final $Res Function(IrsQuestionnaireDetail) _then;

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionnaire = null,
    Object? questions = null,
  }) {
    return _then(IrsQuestionnaireDetail(
      questionnaire: null == questionnaire
          ? _self.questionnaire
          : questionnaire // ignore: cast_nullable_to_non_nullable
              as IrsQuestionnaire,
      questions: null == questions
          ? _self.questions
          : questions // ignore: cast_nullable_to_non_nullable
              as List<IrsQuestion>,
    ));
  }

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireCopyWith<$Res> get questionnaire {
    return $IrsQuestionnaireCopyWith<$Res>(_self.questionnaire, (value) {
      return _then(_self.copyWith(questionnaire: value));
    });
  }
}

/// Adds pattern-matching-related methods to [IrsQuestionnaireDetail].
extension IrsQuestionnaireDetailPatterns on IrsQuestionnaireDetail {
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
    TResult Function(_IrsQuestionnaireDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail() when $default != null:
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
    TResult Function(_IrsQuestionnaireDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail():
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
    TResult? Function(_IrsQuestionnaireDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail() when $default != null:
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
            IrsQuestionnaire questionnaire, List<IrsQuestion> questions)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail() when $default != null:
        return $default(_that.questionnaire, _that.questions);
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
            IrsQuestionnaire questionnaire, List<IrsQuestion> questions)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail():
        return $default(_that.questionnaire, _that.questions);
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
            IrsQuestionnaire questionnaire, List<IrsQuestion> questions)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsQuestionnaireDetail() when $default != null:
        return $default(_that.questionnaire, _that.questions);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsQuestionnaireDetail implements IrsQuestionnaireDetail {
  const _IrsQuestionnaireDetail(
      {required this.questionnaire, required List<IrsQuestion> questions})
      : _questions = questions;
  factory _IrsQuestionnaireDetail.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionnaireDetailFromJson(json);

  @override
  final IrsQuestionnaire questionnaire;
  final List<IrsQuestion> _questions;
  @override
  List<IrsQuestion> get questions {
    if (_questions is EqualUnmodifiableListView) return _questions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_questions);
  }

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsQuestionnaireDetailCopyWith<_IrsQuestionnaireDetail> get copyWith =>
      __$IrsQuestionnaireDetailCopyWithImpl<_IrsQuestionnaireDetail>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsQuestionnaireDetailToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsQuestionnaireDetail &&
            (identical(other.questionnaire, questionnaire) ||
                other.questionnaire == questionnaire) &&
            const DeepCollectionEquality().equals(other.questions, _questions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, questionnaire,
        const DeepCollectionEquality().hash(_questions));
  }

  @override
  String toString() {
    return 'IrsQuestionnaireDetail(questionnaire: $questionnaire, questions: $questions)';
  }
}

/// @nodoc
abstract mixin class _$IrsQuestionnaireDetailCopyWith<$Res>
    implements $IrsQuestionnaireDetailCopyWith<$Res> {
  factory _$IrsQuestionnaireDetailCopyWith(_IrsQuestionnaireDetail value,
          $Res Function(_IrsQuestionnaireDetail) _then) =
      __$IrsQuestionnaireDetailCopyWithImpl;
  @override
  @useResult
  $Res call({IrsQuestionnaire questionnaire, List<IrsQuestion> questions});

  @override
  $IrsQuestionnaireCopyWith<$Res> get questionnaire;
}

/// @nodoc
class __$IrsQuestionnaireDetailCopyWithImpl<$Res>
    implements _$IrsQuestionnaireDetailCopyWith<$Res> {
  __$IrsQuestionnaireDetailCopyWithImpl(this._self, this._then);

  final _IrsQuestionnaireDetail _self;
  final $Res Function(_IrsQuestionnaireDetail) _then;

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionnaire = null,
    Object? questions = null,
  }) {
    return _then(_IrsQuestionnaireDetail(
      questionnaire: null == questionnaire
          ? _self.questionnaire
          : questionnaire // ignore: cast_nullable_to_non_nullable
              as IrsQuestionnaire,
      questions: null == questions
          ? _self._questions
          : questions // ignore: cast_nullable_to_non_nullable
              as List<IrsQuestion>,
    ));
  }

  /// Create a copy of IrsQuestionnaireDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireCopyWith<$Res> get questionnaire {
    return $IrsQuestionnaireCopyWith<$Res>(_self.questionnaire, (value) {
      return _then(_self.copyWith(questionnaire: value));
    });
  }
}

/// @nodoc
mixin _$IrsState {
  List<IrsQuestionnaire> get questionnaires;
  IrsQuestionnaireDetail? get currentQuestionnaire;
  bool get isLoading;
  bool get isSubmitting;
  String? get error;
  int get currentQuestionIndex;
  Map<String, List<String>> get userAnswers;
  Map<String, String> get userTextAnswers;
  List<IrsStudentClass> get studentClasses;
  List<IrsAnswerRecord> get answerRecords;
  List<IrsAnswerRecord> get askRecords;
  int get historyTab;
  String? get selectedCourseId;
  List<IrsStudentClass> get currentClasses;
  List<IrsRealtimeTeacher> get availableTeachers;
  IrsExamDetail? get examDetail;
  bool get isLoadingHistory;
  bool get isLoadingExamDetail;
  String? get historyError;

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsStateCopyWith<IrsState> get copyWith =>
      _$IrsStateCopyWithImpl<IrsState>(this as IrsState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as IrsState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsState &&
            const DeepCollectionEquality()
                .equals(other.questionnaires, _this.questionnaires) &&
            (identical(
                    other.currentQuestionnaire, _this.currentQuestionnaire) ||
                other.currentQuestionnaire == _this.currentQuestionnaire) &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            (identical(other.isSubmitting, _this.isSubmitting) ||
                other.isSubmitting == _this.isSubmitting) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            (identical(
                    other.currentQuestionIndex, _this.currentQuestionIndex) ||
                other.currentQuestionIndex == _this.currentQuestionIndex) &&
            const DeepCollectionEquality()
                .equals(other.userAnswers, _this.userAnswers) &&
            const DeepCollectionEquality()
                .equals(other.userTextAnswers, _this.userTextAnswers) &&
            const DeepCollectionEquality()
                .equals(other.studentClasses, _this.studentClasses) &&
            const DeepCollectionEquality()
                .equals(other.answerRecords, _this.answerRecords) &&
            const DeepCollectionEquality()
                .equals(other.askRecords, _this.askRecords) &&
            (identical(other.historyTab, _this.historyTab) ||
                other.historyTab == _this.historyTab) &&
            (identical(other.selectedCourseId, _this.selectedCourseId) ||
                other.selectedCourseId == _this.selectedCourseId) &&
            const DeepCollectionEquality()
                .equals(other.currentClasses, _this.currentClasses) &&
            const DeepCollectionEquality()
                .equals(other.availableTeachers, _this.availableTeachers) &&
            (identical(other.examDetail, _this.examDetail) ||
                other.examDetail == _this.examDetail) &&
            (identical(other.isLoadingHistory, _this.isLoadingHistory) ||
                other.isLoadingHistory == _this.isLoadingHistory) &&
            (identical(other.isLoadingExamDetail, _this.isLoadingExamDetail) ||
                other.isLoadingExamDetail == _this.isLoadingExamDetail) &&
            (identical(other.historyError, _this.historyError) ||
                other.historyError == _this.historyError));
  }

  @override
  int get hashCode {
    final _this = this as IrsState;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.questionnaires),
      _this.currentQuestionnaire,
      _this.isLoading,
      _this.isSubmitting,
      _this.error,
      _this.currentQuestionIndex,
      const DeepCollectionEquality().hash(_this.userAnswers),
      const DeepCollectionEquality().hash(_this.userTextAnswers),
      const DeepCollectionEquality().hash(_this.studentClasses),
      const DeepCollectionEquality().hash(_this.answerRecords),
      const DeepCollectionEquality().hash(_this.askRecords),
      _this.historyTab,
      _this.selectedCourseId,
      const DeepCollectionEquality().hash(_this.currentClasses),
      const DeepCollectionEquality().hash(_this.availableTeachers),
      _this.examDetail,
      _this.isLoadingHistory,
      _this.isLoadingExamDetail,
      _this.historyError
    ]);
  }

  @override
  String toString() {
    final _this = this as IrsState;
    return 'IrsState(questionnaires: ${_this.questionnaires}, currentQuestionnaire: ${_this.currentQuestionnaire}, isLoading: ${_this.isLoading}, isSubmitting: ${_this.isSubmitting}, error: ${_this.error}, currentQuestionIndex: ${_this.currentQuestionIndex}, userAnswers: ${_this.userAnswers}, userTextAnswers: ${_this.userTextAnswers}, studentClasses: ${_this.studentClasses}, answerRecords: ${_this.answerRecords}, askRecords: ${_this.askRecords}, historyTab: ${_this.historyTab}, selectedCourseId: ${_this.selectedCourseId}, currentClasses: ${_this.currentClasses}, availableTeachers: ${_this.availableTeachers}, examDetail: ${_this.examDetail}, isLoadingHistory: ${_this.isLoadingHistory}, isLoadingExamDetail: ${_this.isLoadingExamDetail}, historyError: ${_this.historyError})';
  }
}

/// @nodoc
abstract mixin class $IrsStateCopyWith<$Res> {
  factory $IrsStateCopyWith(IrsState value, $Res Function(IrsState) _then) =
      _$IrsStateCopyWithImpl;
  @useResult
  $Res call(
      {List<IrsQuestionnaire> questionnaires,
      IrsQuestionnaireDetail? currentQuestionnaire,
      bool isLoading,
      bool isSubmitting,
      String? error,
      int currentQuestionIndex,
      Map<String, List<String>> userAnswers,
      Map<String, String> userTextAnswers,
      List<IrsStudentClass> studentClasses,
      List<IrsAnswerRecord> answerRecords,
      List<IrsAnswerRecord> askRecords,
      int historyTab,
      String? selectedCourseId,
      List<IrsStudentClass> currentClasses,
      List<IrsRealtimeTeacher> availableTeachers,
      IrsExamDetail? examDetail,
      bool isLoadingHistory,
      bool isLoadingExamDetail,
      String? historyError});

  $IrsQuestionnaireDetailCopyWith<$Res>? get currentQuestionnaire;
  $IrsExamDetailCopyWith<$Res>? get examDetail;
}

/// @nodoc
class _$IrsStateCopyWithImpl<$Res> implements $IrsStateCopyWith<$Res> {
  _$IrsStateCopyWithImpl(this._self, this._then);

  final IrsState _self;
  final $Res Function(IrsState) _then;

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionnaires = null,
    Object? currentQuestionnaire = freezed,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? error = freezed,
    Object? currentQuestionIndex = null,
    Object? userAnswers = null,
    Object? userTextAnswers = null,
    Object? studentClasses = null,
    Object? answerRecords = null,
    Object? askRecords = null,
    Object? historyTab = null,
    Object? selectedCourseId = freezed,
    Object? currentClasses = null,
    Object? availableTeachers = null,
    Object? examDetail = freezed,
    Object? isLoadingHistory = null,
    Object? isLoadingExamDetail = null,
    Object? historyError = freezed,
  }) {
    return _then(IrsState(
      questionnaires: null == questionnaires
          ? _self.questionnaires
          : questionnaires // ignore: cast_nullable_to_non_nullable
              as List<IrsQuestionnaire>,
      currentQuestionnaire: freezed == currentQuestionnaire
          ? _self.currentQuestionnaire
          : currentQuestionnaire // ignore: cast_nullable_to_non_nullable
              as IrsQuestionnaireDetail?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      currentQuestionIndex: null == currentQuestionIndex
          ? _self.currentQuestionIndex
          : currentQuestionIndex // ignore: cast_nullable_to_non_nullable
              as int,
      userAnswers: null == userAnswers
          ? _self.userAnswers
          : userAnswers // ignore: cast_nullable_to_non_nullable
              as Map<String, List<String>>,
      userTextAnswers: null == userTextAnswers
          ? _self.userTextAnswers
          : userTextAnswers // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      studentClasses: null == studentClasses
          ? _self.studentClasses
          : studentClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      answerRecords: null == answerRecords
          ? _self.answerRecords
          : answerRecords // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswerRecord>,
      askRecords: null == askRecords
          ? _self.askRecords
          : askRecords // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswerRecord>,
      historyTab: null == historyTab
          ? _self.historyTab
          : historyTab // ignore: cast_nullable_to_non_nullable
              as int,
      selectedCourseId: freezed == selectedCourseId
          ? _self.selectedCourseId
          : selectedCourseId // ignore: cast_nullable_to_non_nullable
              as String?,
      currentClasses: null == currentClasses
          ? _self.currentClasses
          : currentClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      availableTeachers: null == availableTeachers
          ? _self.availableTeachers
          : availableTeachers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
      examDetail: freezed == examDetail
          ? _self.examDetail
          : examDetail // ignore: cast_nullable_to_non_nullable
              as IrsExamDetail?,
      isLoadingHistory: null == isLoadingHistory
          ? _self.isLoadingHistory
          : isLoadingHistory // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingExamDetail: null == isLoadingExamDetail
          ? _self.isLoadingExamDetail
          : isLoadingExamDetail // ignore: cast_nullable_to_non_nullable
              as bool,
      historyError: freezed == historyError
          ? _self.historyError
          : historyError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireDetailCopyWith<$Res>? get currentQuestionnaire {
    if (_self.currentQuestionnaire == null) {
      return null;
    }

    return $IrsQuestionnaireDetailCopyWith<$Res>(_self.currentQuestionnaire!,
        (value) {
      return _then(_self.copyWith(currentQuestionnaire: value));
    });
  }

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsExamDetailCopyWith<$Res>? get examDetail {
    if (_self.examDetail == null) {
      return null;
    }

    return $IrsExamDetailCopyWith<$Res>(_self.examDetail!, (value) {
      return _then(_self.copyWith(examDetail: value));
    });
  }
}

/// Adds pattern-matching-related methods to [IrsState].
extension IrsStatePatterns on IrsState {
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
    TResult Function(_IrsState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsState() when $default != null:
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
    TResult Function(_IrsState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsState():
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
    TResult? Function(_IrsState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsState() when $default != null:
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
            List<IrsQuestionnaire> questionnaires,
            IrsQuestionnaireDetail? currentQuestionnaire,
            bool isLoading,
            bool isSubmitting,
            String? error,
            int currentQuestionIndex,
            Map<String, List<String>> userAnswers,
            Map<String, String> userTextAnswers,
            List<IrsStudentClass> studentClasses,
            List<IrsAnswerRecord> answerRecords,
            List<IrsAnswerRecord> askRecords,
            int historyTab,
            String? selectedCourseId,
            List<IrsStudentClass> currentClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsExamDetail? examDetail,
            bool isLoadingHistory,
            bool isLoadingExamDetail,
            String? historyError)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsState() when $default != null:
        return $default(
            _that.questionnaires,
            _that.currentQuestionnaire,
            _that.isLoading,
            _that.isSubmitting,
            _that.error,
            _that.currentQuestionIndex,
            _that.userAnswers,
            _that.userTextAnswers,
            _that.studentClasses,
            _that.answerRecords,
            _that.askRecords,
            _that.historyTab,
            _that.selectedCourseId,
            _that.currentClasses,
            _that.availableTeachers,
            _that.examDetail,
            _that.isLoadingHistory,
            _that.isLoadingExamDetail,
            _that.historyError);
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
            List<IrsQuestionnaire> questionnaires,
            IrsQuestionnaireDetail? currentQuestionnaire,
            bool isLoading,
            bool isSubmitting,
            String? error,
            int currentQuestionIndex,
            Map<String, List<String>> userAnswers,
            Map<String, String> userTextAnswers,
            List<IrsStudentClass> studentClasses,
            List<IrsAnswerRecord> answerRecords,
            List<IrsAnswerRecord> askRecords,
            int historyTab,
            String? selectedCourseId,
            List<IrsStudentClass> currentClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsExamDetail? examDetail,
            bool isLoadingHistory,
            bool isLoadingExamDetail,
            String? historyError)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsState():
        return $default(
            _that.questionnaires,
            _that.currentQuestionnaire,
            _that.isLoading,
            _that.isSubmitting,
            _that.error,
            _that.currentQuestionIndex,
            _that.userAnswers,
            _that.userTextAnswers,
            _that.studentClasses,
            _that.answerRecords,
            _that.askRecords,
            _that.historyTab,
            _that.selectedCourseId,
            _that.currentClasses,
            _that.availableTeachers,
            _that.examDetail,
            _that.isLoadingHistory,
            _that.isLoadingExamDetail,
            _that.historyError);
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
            List<IrsQuestionnaire> questionnaires,
            IrsQuestionnaireDetail? currentQuestionnaire,
            bool isLoading,
            bool isSubmitting,
            String? error,
            int currentQuestionIndex,
            Map<String, List<String>> userAnswers,
            Map<String, String> userTextAnswers,
            List<IrsStudentClass> studentClasses,
            List<IrsAnswerRecord> answerRecords,
            List<IrsAnswerRecord> askRecords,
            int historyTab,
            String? selectedCourseId,
            List<IrsStudentClass> currentClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsExamDetail? examDetail,
            bool isLoadingHistory,
            bool isLoadingExamDetail,
            String? historyError)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsState() when $default != null:
        return $default(
            _that.questionnaires,
            _that.currentQuestionnaire,
            _that.isLoading,
            _that.isSubmitting,
            _that.error,
            _that.currentQuestionIndex,
            _that.userAnswers,
            _that.userTextAnswers,
            _that.studentClasses,
            _that.answerRecords,
            _that.askRecords,
            _that.historyTab,
            _that.selectedCourseId,
            _that.currentClasses,
            _that.availableTeachers,
            _that.examDetail,
            _that.isLoadingHistory,
            _that.isLoadingExamDetail,
            _that.historyError);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _IrsState implements IrsState {
  const _IrsState(
      {List<IrsQuestionnaire> questionnaires = const [],
      this.currentQuestionnaire,
      this.isLoading = false,
      this.isSubmitting = false,
      this.error,
      this.currentQuestionIndex = 0,
      Map<String, List<String>> userAnswers = const {},
      Map<String, String> userTextAnswers = const {},
      List<IrsStudentClass> studentClasses = const [],
      List<IrsAnswerRecord> answerRecords = const [],
      List<IrsAnswerRecord> askRecords = const [],
      this.historyTab = 0,
      this.selectedCourseId,
      List<IrsStudentClass> currentClasses = const [],
      List<IrsRealtimeTeacher> availableTeachers = const [],
      this.examDetail,
      this.isLoadingHistory = false,
      this.isLoadingExamDetail = false,
      this.historyError})
      : _questionnaires = questionnaires,
        _userAnswers = userAnswers,
        _userTextAnswers = userTextAnswers,
        _studentClasses = studentClasses,
        _answerRecords = answerRecords,
        _askRecords = askRecords,
        _currentClasses = currentClasses,
        _availableTeachers = availableTeachers;

  final List<IrsQuestionnaire> _questionnaires;
  @override
  @JsonKey()
  List<IrsQuestionnaire> get questionnaires {
    if (_questionnaires is EqualUnmodifiableListView) return _questionnaires;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_questionnaires);
  }

  @override
  final IrsQuestionnaireDetail? currentQuestionnaire;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSubmitting;
  @override
  final String? error;
  @override
  @JsonKey()
  final int currentQuestionIndex;
  final Map<String, List<String>> _userAnswers;
  @override
  @JsonKey()
  Map<String, List<String>> get userAnswers {
    if (_userAnswers is EqualUnmodifiableMapView) return _userAnswers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_userAnswers);
  }

  final Map<String, String> _userTextAnswers;
  @override
  @JsonKey()
  Map<String, String> get userTextAnswers {
    if (_userTextAnswers is EqualUnmodifiableMapView) return _userTextAnswers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_userTextAnswers);
  }

  final List<IrsStudentClass> _studentClasses;
  @override
  @JsonKey()
  List<IrsStudentClass> get studentClasses {
    if (_studentClasses is EqualUnmodifiableListView) return _studentClasses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_studentClasses);
  }

  final List<IrsAnswerRecord> _answerRecords;
  @override
  @JsonKey()
  List<IrsAnswerRecord> get answerRecords {
    if (_answerRecords is EqualUnmodifiableListView) return _answerRecords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answerRecords);
  }

  final List<IrsAnswerRecord> _askRecords;
  @override
  @JsonKey()
  List<IrsAnswerRecord> get askRecords {
    if (_askRecords is EqualUnmodifiableListView) return _askRecords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_askRecords);
  }

  @override
  @JsonKey()
  final int historyTab;
  @override
  final String? selectedCourseId;
  final List<IrsStudentClass> _currentClasses;
  @override
  @JsonKey()
  List<IrsStudentClass> get currentClasses {
    if (_currentClasses is EqualUnmodifiableListView) return _currentClasses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_currentClasses);
  }

  final List<IrsRealtimeTeacher> _availableTeachers;
  @override
  @JsonKey()
  List<IrsRealtimeTeacher> get availableTeachers {
    if (_availableTeachers is EqualUnmodifiableListView)
      return _availableTeachers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableTeachers);
  }

  @override
  final IrsExamDetail? examDetail;
  @override
  @JsonKey()
  final bool isLoadingHistory;
  @override
  @JsonKey()
  final bool isLoadingExamDetail;
  @override
  final String? historyError;

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsStateCopyWith<_IrsState> get copyWith =>
      __$IrsStateCopyWithImpl<_IrsState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsState &&
            const DeepCollectionEquality()
                .equals(other.questionnaires, _questionnaires) &&
            (identical(other.currentQuestionnaire, currentQuestionnaire) ||
                other.currentQuestionnaire == currentQuestionnaire) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.currentQuestionIndex, currentQuestionIndex) ||
                other.currentQuestionIndex == currentQuestionIndex) &&
            const DeepCollectionEquality()
                .equals(other.userAnswers, _userAnswers) &&
            const DeepCollectionEquality()
                .equals(other.userTextAnswers, _userTextAnswers) &&
            const DeepCollectionEquality()
                .equals(other.studentClasses, _studentClasses) &&
            const DeepCollectionEquality()
                .equals(other.answerRecords, _answerRecords) &&
            const DeepCollectionEquality()
                .equals(other.askRecords, _askRecords) &&
            (identical(other.historyTab, historyTab) ||
                other.historyTab == historyTab) &&
            (identical(other.selectedCourseId, selectedCourseId) ||
                other.selectedCourseId == selectedCourseId) &&
            const DeepCollectionEquality()
                .equals(other.currentClasses, _currentClasses) &&
            const DeepCollectionEquality()
                .equals(other.availableTeachers, _availableTeachers) &&
            (identical(other.examDetail, examDetail) ||
                other.examDetail == examDetail) &&
            (identical(other.isLoadingHistory, isLoadingHistory) ||
                other.isLoadingHistory == isLoadingHistory) &&
            (identical(other.isLoadingExamDetail, isLoadingExamDetail) ||
                other.isLoadingExamDetail == isLoadingExamDetail) &&
            (identical(other.historyError, historyError) ||
                other.historyError == historyError));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_questionnaires),
      currentQuestionnaire,
      isLoading,
      isSubmitting,
      error,
      currentQuestionIndex,
      const DeepCollectionEquality().hash(_userAnswers),
      const DeepCollectionEquality().hash(_userTextAnswers),
      const DeepCollectionEquality().hash(_studentClasses),
      const DeepCollectionEquality().hash(_answerRecords),
      const DeepCollectionEquality().hash(_askRecords),
      historyTab,
      selectedCourseId,
      const DeepCollectionEquality().hash(_currentClasses),
      const DeepCollectionEquality().hash(_availableTeachers),
      examDetail,
      isLoadingHistory,
      isLoadingExamDetail,
      historyError
    ]);
  }

  @override
  String toString() {
    return 'IrsState(questionnaires: $questionnaires, currentQuestionnaire: $currentQuestionnaire, isLoading: $isLoading, isSubmitting: $isSubmitting, error: $error, currentQuestionIndex: $currentQuestionIndex, userAnswers: $userAnswers, userTextAnswers: $userTextAnswers, studentClasses: $studentClasses, answerRecords: $answerRecords, askRecords: $askRecords, historyTab: $historyTab, selectedCourseId: $selectedCourseId, currentClasses: $currentClasses, availableTeachers: $availableTeachers, examDetail: $examDetail, isLoadingHistory: $isLoadingHistory, isLoadingExamDetail: $isLoadingExamDetail, historyError: $historyError)';
  }
}

/// @nodoc
abstract mixin class _$IrsStateCopyWith<$Res>
    implements $IrsStateCopyWith<$Res> {
  factory _$IrsStateCopyWith(_IrsState value, $Res Function(_IrsState) _then) =
      __$IrsStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<IrsQuestionnaire> questionnaires,
      IrsQuestionnaireDetail? currentQuestionnaire,
      bool isLoading,
      bool isSubmitting,
      String? error,
      int currentQuestionIndex,
      Map<String, List<String>> userAnswers,
      Map<String, String> userTextAnswers,
      List<IrsStudentClass> studentClasses,
      List<IrsAnswerRecord> answerRecords,
      List<IrsAnswerRecord> askRecords,
      int historyTab,
      String? selectedCourseId,
      List<IrsStudentClass> currentClasses,
      List<IrsRealtimeTeacher> availableTeachers,
      IrsExamDetail? examDetail,
      bool isLoadingHistory,
      bool isLoadingExamDetail,
      String? historyError});

  @override
  $IrsQuestionnaireDetailCopyWith<$Res>? get currentQuestionnaire;
  @override
  $IrsExamDetailCopyWith<$Res>? get examDetail;
}

/// @nodoc
class __$IrsStateCopyWithImpl<$Res> implements _$IrsStateCopyWith<$Res> {
  __$IrsStateCopyWithImpl(this._self, this._then);

  final _IrsState _self;
  final $Res Function(_IrsState) _then;

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionnaires = null,
    Object? currentQuestionnaire = freezed,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? error = freezed,
    Object? currentQuestionIndex = null,
    Object? userAnswers = null,
    Object? userTextAnswers = null,
    Object? studentClasses = null,
    Object? answerRecords = null,
    Object? askRecords = null,
    Object? historyTab = null,
    Object? selectedCourseId = freezed,
    Object? currentClasses = null,
    Object? availableTeachers = null,
    Object? examDetail = freezed,
    Object? isLoadingHistory = null,
    Object? isLoadingExamDetail = null,
    Object? historyError = freezed,
  }) {
    return _then(_IrsState(
      questionnaires: null == questionnaires
          ? _self._questionnaires
          : questionnaires // ignore: cast_nullable_to_non_nullable
              as List<IrsQuestionnaire>,
      currentQuestionnaire: freezed == currentQuestionnaire
          ? _self.currentQuestionnaire
          : currentQuestionnaire // ignore: cast_nullable_to_non_nullable
              as IrsQuestionnaireDetail?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      currentQuestionIndex: null == currentQuestionIndex
          ? _self.currentQuestionIndex
          : currentQuestionIndex // ignore: cast_nullable_to_non_nullable
              as int,
      userAnswers: null == userAnswers
          ? _self._userAnswers
          : userAnswers // ignore: cast_nullable_to_non_nullable
              as Map<String, List<String>>,
      userTextAnswers: null == userTextAnswers
          ? _self._userTextAnswers
          : userTextAnswers // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      studentClasses: null == studentClasses
          ? _self._studentClasses
          : studentClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      answerRecords: null == answerRecords
          ? _self._answerRecords
          : answerRecords // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswerRecord>,
      askRecords: null == askRecords
          ? _self._askRecords
          : askRecords // ignore: cast_nullable_to_non_nullable
              as List<IrsAnswerRecord>,
      historyTab: null == historyTab
          ? _self.historyTab
          : historyTab // ignore: cast_nullable_to_non_nullable
              as int,
      selectedCourseId: freezed == selectedCourseId
          ? _self.selectedCourseId
          : selectedCourseId // ignore: cast_nullable_to_non_nullable
              as String?,
      currentClasses: null == currentClasses
          ? _self._currentClasses
          : currentClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      availableTeachers: null == availableTeachers
          ? _self._availableTeachers
          : availableTeachers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
      examDetail: freezed == examDetail
          ? _self.examDetail
          : examDetail // ignore: cast_nullable_to_non_nullable
              as IrsExamDetail?,
      isLoadingHistory: null == isLoadingHistory
          ? _self.isLoadingHistory
          : isLoadingHistory // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingExamDetail: null == isLoadingExamDetail
          ? _self.isLoadingExamDetail
          : isLoadingExamDetail // ignore: cast_nullable_to_non_nullable
              as bool,
      historyError: freezed == historyError
          ? _self.historyError
          : historyError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsQuestionnaireDetailCopyWith<$Res>? get currentQuestionnaire {
    if (_self.currentQuestionnaire == null) {
      return null;
    }

    return $IrsQuestionnaireDetailCopyWith<$Res>(_self.currentQuestionnaire!,
        (value) {
      return _then(_self.copyWith(currentQuestionnaire: value));
    });
  }

  /// Create a copy of IrsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsExamDetailCopyWith<$Res>? get examDetail {
    if (_self.examDetail == null) {
      return null;
    }

    return $IrsExamDetailCopyWith<$Res>(_self.examDetail!, (value) {
      return _then(_self.copyWith(examDetail: value));
    });
  }
}

/// @nodoc
mixin _$IrsStudentClass {
  @JsonKey(
      name: 'classId',
      readValue: _readClassId,
      fromJson: _parseStringKeyOrEmpty)
  String get id;
  @JsonKey(
      name: 'className',
      readValue: _readClassName,
      fromJson: _parseStringKeyOrEmpty)
  String get name;
  @JsonKey(name: 'englishco', fromJson: _parseStringKey)
  String? get englishName;
  @JsonKey(name: 'teafno', fromJson: _parseStringKey)
  String? get teacherNo;
  @JsonKey(name: 'teafnam', fromJson: _parseStringKey)
  String? get teacherName;
  @JsonKey(name: 'seqno', fromJson: _parseStringKey)
  String? get seqno;
  @JsonKey(name: 'classRoom', fromJson: _parseStringKey)
  String? get classRoom;
  @JsonKey(fromJson: _parseStringKey)
  String? get startTime;
  @JsonKey(fromJson: _parseStringKey)
  String? get endTime;
  @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
  List<IrsRealtimeTeacher> get teacherList;

  /// Create a copy of IrsStudentClass
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsStudentClassCopyWith<IrsStudentClass> get copyWith =>
      _$IrsStudentClassCopyWithImpl<IrsStudentClass>(
          this as IrsStudentClass, _$identity);

  /// Serializes this IrsStudentClass to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsStudentClass;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsStudentClass &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.englishName, _this.englishName) ||
                other.englishName == _this.englishName) &&
            (identical(other.teacherNo, _this.teacherNo) ||
                other.teacherNo == _this.teacherNo) &&
            (identical(other.teacherName, _this.teacherName) ||
                other.teacherName == _this.teacherName) &&
            (identical(other.seqno, _this.seqno) ||
                other.seqno == _this.seqno) &&
            (identical(other.classRoom, _this.classRoom) ||
                other.classRoom == _this.classRoom) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            const DeepCollectionEquality()
                .equals(other.teacherList, _this.teacherList));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsStudentClass;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.englishName,
        _this.teacherNo,
        _this.teacherName,
        _this.seqno,
        _this.classRoom,
        _this.startTime,
        _this.endTime,
        const DeepCollectionEquality().hash(_this.teacherList));
  }

  @override
  String toString() {
    final _this = this as IrsStudentClass;
    return 'IrsStudentClass(id: ${_this.id}, name: ${_this.name}, englishName: ${_this.englishName}, teacherNo: ${_this.teacherNo}, teacherName: ${_this.teacherName}, seqno: ${_this.seqno}, classRoom: ${_this.classRoom}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, teacherList: ${_this.teacherList})';
  }
}

/// @nodoc
abstract mixin class $IrsStudentClassCopyWith<$Res> {
  factory $IrsStudentClassCopyWith(
          IrsStudentClass value, $Res Function(IrsStudentClass) _then) =
      _$IrsStudentClassCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(
          name: 'classId',
          readValue: _readClassId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'className',
          readValue: _readClassName,
          fromJson: _parseStringKeyOrEmpty)
      String name,
      @JsonKey(name: 'englishco', fromJson: _parseStringKey)
      String? englishName,
      @JsonKey(name: 'teafno', fromJson: _parseStringKey) String? teacherNo,
      @JsonKey(name: 'teafnam', fromJson: _parseStringKey) String? teacherName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
      @JsonKey(name: 'classRoom', fromJson: _parseStringKey) String? classRoom,
      @JsonKey(fromJson: _parseStringKey) String? startTime,
      @JsonKey(fromJson: _parseStringKey) String? endTime,
      @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
      List<IrsRealtimeTeacher> teacherList});
}

/// @nodoc
class _$IrsStudentClassCopyWithImpl<$Res>
    implements $IrsStudentClassCopyWith<$Res> {
  _$IrsStudentClassCopyWithImpl(this._self, this._then);

  final IrsStudentClass _self;
  final $Res Function(IrsStudentClass) _then;

  /// Create a copy of IrsStudentClass
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? englishName = freezed,
    Object? teacherNo = freezed,
    Object? teacherName = freezed,
    Object? seqno = freezed,
    Object? classRoom = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? teacherList = null,
  }) {
    return _then(IrsStudentClass(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      englishName: freezed == englishName
          ? _self.englishName
          : englishName // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherNo: freezed == teacherNo
          ? _self.teacherNo
          : teacherNo // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherName: freezed == teacherName
          ? _self.teacherName
          : teacherName // ignore: cast_nullable_to_non_nullable
              as String?,
      seqno: freezed == seqno
          ? _self.seqno
          : seqno // ignore: cast_nullable_to_non_nullable
              as String?,
      classRoom: freezed == classRoom
          ? _self.classRoom
          : classRoom // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherList: null == teacherList
          ? _self.teacherList
          : teacherList // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsStudentClass].
extension IrsStudentClassPatterns on IrsStudentClass {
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
    TResult Function(_IrsStudentClass value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass() when $default != null:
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
    TResult Function(_IrsStudentClass value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass():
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
    TResult? Function(_IrsStudentClass value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass() when $default != null:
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
            @JsonKey(
                name: 'classId',
                readValue: _readClassId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'className',
                readValue: _readClassName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'englishco', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'teafno', fromJson: _parseStringKey)
            String? teacherNo,
            @JsonKey(name: 'teafnam', fromJson: _parseStringKey)
            String? teacherName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
            @JsonKey(name: 'classRoom', fromJson: _parseStringKey)
            String? classRoom,
            @JsonKey(fromJson: _parseStringKey) String? startTime,
            @JsonKey(fromJson: _parseStringKey) String? endTime,
            @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
            List<IrsRealtimeTeacher> teacherList)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.englishName,
            _that.teacherNo,
            _that.teacherName,
            _that.seqno,
            _that.classRoom,
            _that.startTime,
            _that.endTime,
            _that.teacherList);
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
            @JsonKey(
                name: 'classId',
                readValue: _readClassId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'className',
                readValue: _readClassName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'englishco', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'teafno', fromJson: _parseStringKey)
            String? teacherNo,
            @JsonKey(name: 'teafnam', fromJson: _parseStringKey)
            String? teacherName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
            @JsonKey(name: 'classRoom', fromJson: _parseStringKey)
            String? classRoom,
            @JsonKey(fromJson: _parseStringKey) String? startTime,
            @JsonKey(fromJson: _parseStringKey) String? endTime,
            @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
            List<IrsRealtimeTeacher> teacherList)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass():
        return $default(
            _that.id,
            _that.name,
            _that.englishName,
            _that.teacherNo,
            _that.teacherName,
            _that.seqno,
            _that.classRoom,
            _that.startTime,
            _that.endTime,
            _that.teacherList);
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
            @JsonKey(
                name: 'classId',
                readValue: _readClassId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'className',
                readValue: _readClassName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'englishco', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'teafno', fromJson: _parseStringKey)
            String? teacherNo,
            @JsonKey(name: 'teafnam', fromJson: _parseStringKey)
            String? teacherName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
            @JsonKey(name: 'classRoom', fromJson: _parseStringKey)
            String? classRoom,
            @JsonKey(fromJson: _parseStringKey) String? startTime,
            @JsonKey(fromJson: _parseStringKey) String? endTime,
            @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
            List<IrsRealtimeTeacher> teacherList)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsStudentClass() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.englishName,
            _that.teacherNo,
            _that.teacherName,
            _that.seqno,
            _that.classRoom,
            _that.startTime,
            _that.endTime,
            _that.teacherList);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsStudentClass extends IrsStudentClass {
  const _IrsStudentClass(
      {@JsonKey(
          name: 'classId',
          readValue: _readClassId,
          fromJson: _parseStringKeyOrEmpty)
      this.id = '',
      @JsonKey(
          name: 'className',
          readValue: _readClassName,
          fromJson: _parseStringKeyOrEmpty)
      this.name = '',
      @JsonKey(name: 'englishco', fromJson: _parseStringKey) this.englishName,
      @JsonKey(name: 'teafno', fromJson: _parseStringKey) this.teacherNo,
      @JsonKey(name: 'teafnam', fromJson: _parseStringKey) this.teacherName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) this.seqno,
      @JsonKey(name: 'classRoom', fromJson: _parseStringKey) this.classRoom,
      @JsonKey(fromJson: _parseStringKey) this.startTime,
      @JsonKey(fromJson: _parseStringKey) this.endTime,
      @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
      List<IrsRealtimeTeacher> teacherList = const []})
      : _teacherList = teacherList,
        super._();
  factory _IrsStudentClass.fromJson(Map<String, dynamic> json) =>
      _$IrsStudentClassFromJson(json);

  @override
  @JsonKey(
      name: 'classId',
      readValue: _readClassId,
      fromJson: _parseStringKeyOrEmpty)
  final String id;
  @override
  @JsonKey(
      name: 'className',
      readValue: _readClassName,
      fromJson: _parseStringKeyOrEmpty)
  final String name;
  @override
  @JsonKey(name: 'englishco', fromJson: _parseStringKey)
  final String? englishName;
  @override
  @JsonKey(name: 'teafno', fromJson: _parseStringKey)
  final String? teacherNo;
  @override
  @JsonKey(name: 'teafnam', fromJson: _parseStringKey)
  final String? teacherName;
  @override
  @JsonKey(name: 'seqno', fromJson: _parseStringKey)
  final String? seqno;
  @override
  @JsonKey(name: 'classRoom', fromJson: _parseStringKey)
  final String? classRoom;
  @override
  @JsonKey(fromJson: _parseStringKey)
  final String? startTime;
  @override
  @JsonKey(fromJson: _parseStringKey)
  final String? endTime;
  final List<IrsRealtimeTeacher> _teacherList;
  @override
  @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
  List<IrsRealtimeTeacher> get teacherList {
    if (_teacherList is EqualUnmodifiableListView) return _teacherList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_teacherList);
  }

  /// Create a copy of IrsStudentClass
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsStudentClassCopyWith<_IrsStudentClass> get copyWith =>
      __$IrsStudentClassCopyWithImpl<_IrsStudentClass>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsStudentClassToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsStudentClass &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.englishName, englishName) ||
                other.englishName == englishName) &&
            (identical(other.teacherNo, teacherNo) ||
                other.teacherNo == teacherNo) &&
            (identical(other.teacherName, teacherName) ||
                other.teacherName == teacherName) &&
            (identical(other.seqno, seqno) || other.seqno == seqno) &&
            (identical(other.classRoom, classRoom) ||
                other.classRoom == classRoom) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            const DeepCollectionEquality()
                .equals(other.teacherList, _teacherList));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        name,
        englishName,
        teacherNo,
        teacherName,
        seqno,
        classRoom,
        startTime,
        endTime,
        const DeepCollectionEquality().hash(_teacherList));
  }

  @override
  String toString() {
    return 'IrsStudentClass(id: $id, name: $name, englishName: $englishName, teacherNo: $teacherNo, teacherName: $teacherName, seqno: $seqno, classRoom: $classRoom, startTime: $startTime, endTime: $endTime, teacherList: $teacherList)';
  }
}

/// @nodoc
abstract mixin class _$IrsStudentClassCopyWith<$Res>
    implements $IrsStudentClassCopyWith<$Res> {
  factory _$IrsStudentClassCopyWith(
          _IrsStudentClass value, $Res Function(_IrsStudentClass) _then) =
      __$IrsStudentClassCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(
          name: 'classId',
          readValue: _readClassId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'className',
          readValue: _readClassName,
          fromJson: _parseStringKeyOrEmpty)
      String name,
      @JsonKey(name: 'englishco', fromJson: _parseStringKey)
      String? englishName,
      @JsonKey(name: 'teafno', fromJson: _parseStringKey) String? teacherNo,
      @JsonKey(name: 'teafnam', fromJson: _parseStringKey) String? teacherName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
      @JsonKey(name: 'classRoom', fromJson: _parseStringKey) String? classRoom,
      @JsonKey(fromJson: _parseStringKey) String? startTime,
      @JsonKey(fromJson: _parseStringKey) String? endTime,
      @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
      List<IrsRealtimeTeacher> teacherList});
}

/// @nodoc
class __$IrsStudentClassCopyWithImpl<$Res>
    implements _$IrsStudentClassCopyWith<$Res> {
  __$IrsStudentClassCopyWithImpl(this._self, this._then);

  final _IrsStudentClass _self;
  final $Res Function(_IrsStudentClass) _then;

  /// Create a copy of IrsStudentClass
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? englishName = freezed,
    Object? teacherNo = freezed,
    Object? teacherName = freezed,
    Object? seqno = freezed,
    Object? classRoom = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? teacherList = null,
  }) {
    return _then(_IrsStudentClass(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      englishName: freezed == englishName
          ? _self.englishName
          : englishName // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherNo: freezed == teacherNo
          ? _self.teacherNo
          : teacherNo // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherName: freezed == teacherName
          ? _self.teacherName
          : teacherName // ignore: cast_nullable_to_non_nullable
              as String?,
      seqno: freezed == seqno
          ? _self.seqno
          : seqno // ignore: cast_nullable_to_non_nullable
              as String?,
      classRoom: freezed == classRoom
          ? _self.classRoom
          : classRoom // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      teacherList: null == teacherList
          ? _self._teacherList
          : teacherList // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
    ));
  }
}

/// @nodoc
mixin _$IrsAnswerRecord {
  @JsonKey(name: 'myScore', fromJson: _parseIntKey)
  int get myScore;
  @JsonKey(name: 'totalScore', fromJson: _parseIntKey)
  int get totalScore;
  @JsonKey(name: 'questionId', fromJson: _parseStringKey)
  String? get questionId;
  @JsonKey(name: 'cono', fromJson: _parseStringKey)
  String? get cono;
  @JsonKey(name: 'courseName', fromJson: _parseStringKey)
  String? get courseName;
  @JsonKey(name: 'questionType', fromJson: _parseStringKey)
  String? get questionType;
  @JsonKey(name: 'description', fromJson: _parseStringKey)
  String? get description;
  @JsonKey(name: 'ansTime', fromJson: _parseStringKey)
  String? get ansTime;
  @JsonKey(name: 'teafNam', fromJson: _parseStringKey)
  String? get teafNam;
  @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
  String? get teafEnam;
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  String? get imgPath;
  @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
  String? get stdAnswer;
  @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
  String? get myAnswer;
  @JsonKey(name: 'correct', fromJson: _parseBoolKey)
  bool? get correct;
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKey)
  bool? get hideAns;
  @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
  String? get scoreDesc;
  @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
  List<IrsSubOption>? get optionList;
  @JsonKey(name: 'pid', fromJson: _parseStringKey)
  String? get pid;
  @JsonKey(name: 'askTime', fromJson: _parseStringKey)
  String? get askTime;
  @JsonKey(name: 'askDesc', fromJson: _parseStringKey)
  String? get askDesc;
  @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
  String? get replyContent;
  @JsonKey(name: 'replied', fromJson: _parseBoolKey)
  bool? get replied;

  /// Create a copy of IrsAnswerRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsAnswerRecordCopyWith<IrsAnswerRecord> get copyWith =>
      _$IrsAnswerRecordCopyWithImpl<IrsAnswerRecord>(
          this as IrsAnswerRecord, _$identity);

  /// Serializes this IrsAnswerRecord to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsAnswerRecord;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsAnswerRecord &&
            (identical(other.myScore, _this.myScore) ||
                other.myScore == _this.myScore) &&
            (identical(other.totalScore, _this.totalScore) ||
                other.totalScore == _this.totalScore) &&
            (identical(other.questionId, _this.questionId) ||
                other.questionId == _this.questionId) &&
            (identical(other.cono, _this.cono) || other.cono == _this.cono) &&
            (identical(other.courseName, _this.courseName) ||
                other.courseName == _this.courseName) &&
            (identical(other.questionType, _this.questionType) ||
                other.questionType == _this.questionType) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.ansTime, _this.ansTime) ||
                other.ansTime == _this.ansTime) &&
            (identical(other.teafNam, _this.teafNam) ||
                other.teafNam == _this.teafNam) &&
            (identical(other.teafEnam, _this.teafEnam) ||
                other.teafEnam == _this.teafEnam) &&
            (identical(other.imgPath, _this.imgPath) ||
                other.imgPath == _this.imgPath) &&
            (identical(other.stdAnswer, _this.stdAnswer) ||
                other.stdAnswer == _this.stdAnswer) &&
            (identical(other.myAnswer, _this.myAnswer) ||
                other.myAnswer == _this.myAnswer) &&
            (identical(other.correct, _this.correct) ||
                other.correct == _this.correct) &&
            (identical(other.hideAns, _this.hideAns) ||
                other.hideAns == _this.hideAns) &&
            (identical(other.scoreDesc, _this.scoreDesc) ||
                other.scoreDesc == _this.scoreDesc) &&
            const DeepCollectionEquality()
                .equals(other.optionList, _this.optionList) &&
            (identical(other.pid, _this.pid) || other.pid == _this.pid) &&
            (identical(other.askTime, _this.askTime) ||
                other.askTime == _this.askTime) &&
            (identical(other.askDesc, _this.askDesc) ||
                other.askDesc == _this.askDesc) &&
            (identical(other.replyContent, _this.replyContent) ||
                other.replyContent == _this.replyContent) &&
            (identical(other.replied, _this.replied) ||
                other.replied == _this.replied));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsAnswerRecord;
    return Object.hashAll([
      runtimeType,
      _this.myScore,
      _this.totalScore,
      _this.questionId,
      _this.cono,
      _this.courseName,
      _this.questionType,
      _this.description,
      _this.ansTime,
      _this.teafNam,
      _this.teafEnam,
      _this.imgPath,
      _this.stdAnswer,
      _this.myAnswer,
      _this.correct,
      _this.hideAns,
      _this.scoreDesc,
      const DeepCollectionEquality().hash(_this.optionList),
      _this.pid,
      _this.askTime,
      _this.askDesc,
      _this.replyContent,
      _this.replied
    ]);
  }

  @override
  String toString() {
    final _this = this as IrsAnswerRecord;
    return 'IrsAnswerRecord(myScore: ${_this.myScore}, totalScore: ${_this.totalScore}, questionId: ${_this.questionId}, cono: ${_this.cono}, courseName: ${_this.courseName}, questionType: ${_this.questionType}, description: ${_this.description}, ansTime: ${_this.ansTime}, teafNam: ${_this.teafNam}, teafEnam: ${_this.teafEnam}, imgPath: ${_this.imgPath}, stdAnswer: ${_this.stdAnswer}, myAnswer: ${_this.myAnswer}, correct: ${_this.correct}, hideAns: ${_this.hideAns}, scoreDesc: ${_this.scoreDesc}, optionList: ${_this.optionList}, pid: ${_this.pid}, askTime: ${_this.askTime}, askDesc: ${_this.askDesc}, replyContent: ${_this.replyContent}, replied: ${_this.replied})';
  }
}

/// @nodoc
abstract mixin class $IrsAnswerRecordCopyWith<$Res> {
  factory $IrsAnswerRecordCopyWith(
          IrsAnswerRecord value, $Res Function(IrsAnswerRecord) _then) =
      _$IrsAnswerRecordCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
      @JsonKey(name: 'questionId', fromJson: _parseStringKey)
      String? questionId,
      @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
      @JsonKey(name: 'courseName', fromJson: _parseStringKey)
      String? courseName,
      @JsonKey(name: 'questionType', fromJson: _parseStringKey)
      String? questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKey)
      String? description,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKey) String? ansTime,
      @JsonKey(name: 'teafNam', fromJson: _parseStringKey) String? teafNam,
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
      @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
      @JsonKey(name: 'askTime', fromJson: _parseStringKey) String? askTime,
      @JsonKey(name: 'askDesc', fromJson: _parseStringKey) String? askDesc,
      @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
      String? replyContent,
      @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied});
}

/// @nodoc
class _$IrsAnswerRecordCopyWithImpl<$Res>
    implements $IrsAnswerRecordCopyWith<$Res> {
  _$IrsAnswerRecordCopyWithImpl(this._self, this._then);

  final IrsAnswerRecord _self;
  final $Res Function(IrsAnswerRecord) _then;

  /// Create a copy of IrsAnswerRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? myScore = null,
    Object? totalScore = null,
    Object? questionId = freezed,
    Object? cono = freezed,
    Object? courseName = freezed,
    Object? questionType = freezed,
    Object? description = freezed,
    Object? ansTime = freezed,
    Object? teafNam = freezed,
    Object? teafEnam = freezed,
    Object? imgPath = freezed,
    Object? stdAnswer = freezed,
    Object? myAnswer = freezed,
    Object? correct = freezed,
    Object? hideAns = freezed,
    Object? scoreDesc = freezed,
    Object? optionList = freezed,
    Object? pid = freezed,
    Object? askTime = freezed,
    Object? askDesc = freezed,
    Object? replyContent = freezed,
    Object? replied = freezed,
  }) {
    return _then(IrsAnswerRecord(
      myScore: null == myScore
          ? _self.myScore
          : myScore // ignore: cast_nullable_to_non_nullable
              as int,
      totalScore: null == totalScore
          ? _self.totalScore
          : totalScore // ignore: cast_nullable_to_non_nullable
              as int,
      questionId: freezed == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String?,
      cono: freezed == cono
          ? _self.cono
          : cono // ignore: cast_nullable_to_non_nullable
              as String?,
      courseName: freezed == courseName
          ? _self.courseName
          : courseName // ignore: cast_nullable_to_non_nullable
              as String?,
      questionType: freezed == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      ansTime: freezed == ansTime
          ? _self.ansTime
          : ansTime // ignore: cast_nullable_to_non_nullable
              as String?,
      teafNam: freezed == teafNam
          ? _self.teafNam
          : teafNam // ignore: cast_nullable_to_non_nullable
              as String?,
      teafEnam: freezed == teafEnam
          ? _self.teafEnam
          : teafEnam // ignore: cast_nullable_to_non_nullable
              as String?,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
      stdAnswer: freezed == stdAnswer
          ? _self.stdAnswer
          : stdAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      myAnswer: freezed == myAnswer
          ? _self.myAnswer
          : myAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      correct: freezed == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool?,
      hideAns: freezed == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool?,
      scoreDesc: freezed == scoreDesc
          ? _self.scoreDesc
          : scoreDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      optionList: freezed == optionList
          ? _self.optionList
          : optionList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubOption>?,
      pid: freezed == pid
          ? _self.pid
          : pid // ignore: cast_nullable_to_non_nullable
              as String?,
      askTime: freezed == askTime
          ? _self.askTime
          : askTime // ignore: cast_nullable_to_non_nullable
              as String?,
      askDesc: freezed == askDesc
          ? _self.askDesc
          : askDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      replyContent: freezed == replyContent
          ? _self.replyContent
          : replyContent // ignore: cast_nullable_to_non_nullable
              as String?,
      replied: freezed == replied
          ? _self.replied
          : replied // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsAnswerRecord].
extension IrsAnswerRecordPatterns on IrsAnswerRecord {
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
    TResult Function(_IrsAnswerRecord value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord() when $default != null:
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
    TResult Function(_IrsAnswerRecord value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord():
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
    TResult? Function(_IrsAnswerRecord value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord() when $default != null:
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
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
            @JsonKey(name: 'courseName', fromJson: _parseStringKey)
            String? courseName,
            @JsonKey(name: 'questionType', fromJson: _parseStringKey)
            String? questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKey)
            String? description,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKey)
            String? ansTime,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKey)
            String? teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
            @JsonKey(name: 'askTime', fromJson: _parseStringKey)
            String? askTime,
            @JsonKey(name: 'askDesc', fromJson: _parseStringKey)
            String? askDesc,
            @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
            String? replyContent,
            @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord() when $default != null:
        return $default(
            _that.myScore,
            _that.totalScore,
            _that.questionId,
            _that.cono,
            _that.courseName,
            _that.questionType,
            _that.description,
            _that.ansTime,
            _that.teafNam,
            _that.teafEnam,
            _that.imgPath,
            _that.stdAnswer,
            _that.myAnswer,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.optionList,
            _that.pid,
            _that.askTime,
            _that.askDesc,
            _that.replyContent,
            _that.replied);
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
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
            @JsonKey(name: 'courseName', fromJson: _parseStringKey)
            String? courseName,
            @JsonKey(name: 'questionType', fromJson: _parseStringKey)
            String? questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKey)
            String? description,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKey)
            String? ansTime,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKey)
            String? teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
            @JsonKey(name: 'askTime', fromJson: _parseStringKey)
            String? askTime,
            @JsonKey(name: 'askDesc', fromJson: _parseStringKey)
            String? askDesc,
            @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
            String? replyContent,
            @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord():
        return $default(
            _that.myScore,
            _that.totalScore,
            _that.questionId,
            _that.cono,
            _that.courseName,
            _that.questionType,
            _that.description,
            _that.ansTime,
            _that.teafNam,
            _that.teafEnam,
            _that.imgPath,
            _that.stdAnswer,
            _that.myAnswer,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.optionList,
            _that.pid,
            _that.askTime,
            _that.askDesc,
            _that.replyContent,
            _that.replied);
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
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
            @JsonKey(name: 'courseName', fromJson: _parseStringKey)
            String? courseName,
            @JsonKey(name: 'questionType', fromJson: _parseStringKey)
            String? questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKey)
            String? description,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKey)
            String? ansTime,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKey)
            String? teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
            @JsonKey(name: 'askTime', fromJson: _parseStringKey)
            String? askTime,
            @JsonKey(name: 'askDesc', fromJson: _parseStringKey)
            String? askDesc,
            @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
            String? replyContent,
            @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsAnswerRecord() when $default != null:
        return $default(
            _that.myScore,
            _that.totalScore,
            _that.questionId,
            _that.cono,
            _that.courseName,
            _that.questionType,
            _that.description,
            _that.ansTime,
            _that.teafNam,
            _that.teafEnam,
            _that.imgPath,
            _that.stdAnswer,
            _that.myAnswer,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.optionList,
            _that.pid,
            _that.askTime,
            _that.askDesc,
            _that.replyContent,
            _that.replied);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsAnswerRecord extends IrsAnswerRecord {
  const _IrsAnswerRecord(
      {@JsonKey(name: 'myScore', fromJson: _parseIntKey) this.myScore = 0,
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) this.totalScore = 0,
      @JsonKey(name: 'questionId', fromJson: _parseStringKey) this.questionId,
      @JsonKey(name: 'cono', fromJson: _parseStringKey) this.cono,
      @JsonKey(name: 'courseName', fromJson: _parseStringKey) this.courseName,
      @JsonKey(name: 'questionType', fromJson: _parseStringKey)
      this.questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKey) this.description,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKey) this.ansTime,
      @JsonKey(name: 'teafNam', fromJson: _parseStringKey) this.teafNam,
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) this.teafEnam,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) this.imgPath,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) this.stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) this.myAnswer,
      @JsonKey(name: 'correct', fromJson: _parseBoolKey) this.correct,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) this.hideAns,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) this.scoreDesc,
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'pid', fromJson: _parseStringKey) this.pid,
      @JsonKey(name: 'askTime', fromJson: _parseStringKey) this.askTime,
      @JsonKey(name: 'askDesc', fromJson: _parseStringKey) this.askDesc,
      @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
      this.replyContent,
      @JsonKey(name: 'replied', fromJson: _parseBoolKey) this.replied})
      : _optionList = optionList,
        super._();
  factory _IrsAnswerRecord.fromJson(Map<String, dynamic> json) =>
      _$IrsAnswerRecordFromJson(json);

  @override
  @JsonKey(name: 'myScore', fromJson: _parseIntKey)
  final int myScore;
  @override
  @JsonKey(name: 'totalScore', fromJson: _parseIntKey)
  final int totalScore;
  @override
  @JsonKey(name: 'questionId', fromJson: _parseStringKey)
  final String? questionId;
  @override
  @JsonKey(name: 'cono', fromJson: _parseStringKey)
  final String? cono;
  @override
  @JsonKey(name: 'courseName', fromJson: _parseStringKey)
  final String? courseName;
  @override
  @JsonKey(name: 'questionType', fromJson: _parseStringKey)
  final String? questionType;
  @override
  @JsonKey(name: 'description', fromJson: _parseStringKey)
  final String? description;
  @override
  @JsonKey(name: 'ansTime', fromJson: _parseStringKey)
  final String? ansTime;
  @override
  @JsonKey(name: 'teafNam', fromJson: _parseStringKey)
  final String? teafNam;
  @override
  @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
  final String? teafEnam;
  @override
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  final String? imgPath;
  @override
  @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
  final String? stdAnswer;
  @override
  @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
  final String? myAnswer;
  @override
  @JsonKey(name: 'correct', fromJson: _parseBoolKey)
  final bool? correct;
  @override
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKey)
  final bool? hideAns;
  @override
  @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
  final String? scoreDesc;
  final List<IrsSubOption>? _optionList;
  @override
  @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
  List<IrsSubOption>? get optionList {
    final value = _optionList;
    if (value == null) return null;
    if (_optionList is EqualUnmodifiableListView) return _optionList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey(name: 'pid', fromJson: _parseStringKey)
  final String? pid;
  @override
  @JsonKey(name: 'askTime', fromJson: _parseStringKey)
  final String? askTime;
  @override
  @JsonKey(name: 'askDesc', fromJson: _parseStringKey)
  final String? askDesc;
  @override
  @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
  final String? replyContent;
  @override
  @JsonKey(name: 'replied', fromJson: _parseBoolKey)
  final bool? replied;

  /// Create a copy of IrsAnswerRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsAnswerRecordCopyWith<_IrsAnswerRecord> get copyWith =>
      __$IrsAnswerRecordCopyWithImpl<_IrsAnswerRecord>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsAnswerRecordToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsAnswerRecord &&
            (identical(other.myScore, myScore) || other.myScore == myScore) &&
            (identical(other.totalScore, totalScore) ||
                other.totalScore == totalScore) &&
            (identical(other.questionId, questionId) ||
                other.questionId == questionId) &&
            (identical(other.cono, cono) || other.cono == cono) &&
            (identical(other.courseName, courseName) ||
                other.courseName == courseName) &&
            (identical(other.questionType, questionType) ||
                other.questionType == questionType) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.ansTime, ansTime) || other.ansTime == ansTime) &&
            (identical(other.teafNam, teafNam) || other.teafNam == teafNam) &&
            (identical(other.teafEnam, teafEnam) ||
                other.teafEnam == teafEnam) &&
            (identical(other.imgPath, imgPath) || other.imgPath == imgPath) &&
            (identical(other.stdAnswer, stdAnswer) ||
                other.stdAnswer == stdAnswer) &&
            (identical(other.myAnswer, myAnswer) ||
                other.myAnswer == myAnswer) &&
            (identical(other.correct, correct) || other.correct == correct) &&
            (identical(other.hideAns, hideAns) || other.hideAns == hideAns) &&
            (identical(other.scoreDesc, scoreDesc) ||
                other.scoreDesc == scoreDesc) &&
            const DeepCollectionEquality()
                .equals(other.optionList, _optionList) &&
            (identical(other.pid, pid) || other.pid == pid) &&
            (identical(other.askTime, askTime) || other.askTime == askTime) &&
            (identical(other.askDesc, askDesc) || other.askDesc == askDesc) &&
            (identical(other.replyContent, replyContent) ||
                other.replyContent == replyContent) &&
            (identical(other.replied, replied) || other.replied == replied));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      myScore,
      totalScore,
      questionId,
      cono,
      courseName,
      questionType,
      description,
      ansTime,
      teafNam,
      teafEnam,
      imgPath,
      stdAnswer,
      myAnswer,
      correct,
      hideAns,
      scoreDesc,
      const DeepCollectionEquality().hash(_optionList),
      pid,
      askTime,
      askDesc,
      replyContent,
      replied
    ]);
  }

  @override
  String toString() {
    return 'IrsAnswerRecord(myScore: $myScore, totalScore: $totalScore, questionId: $questionId, cono: $cono, courseName: $courseName, questionType: $questionType, description: $description, ansTime: $ansTime, teafNam: $teafNam, teafEnam: $teafEnam, imgPath: $imgPath, stdAnswer: $stdAnswer, myAnswer: $myAnswer, correct: $correct, hideAns: $hideAns, scoreDesc: $scoreDesc, optionList: $optionList, pid: $pid, askTime: $askTime, askDesc: $askDesc, replyContent: $replyContent, replied: $replied)';
  }
}

/// @nodoc
abstract mixin class _$IrsAnswerRecordCopyWith<$Res>
    implements $IrsAnswerRecordCopyWith<$Res> {
  factory _$IrsAnswerRecordCopyWith(
          _IrsAnswerRecord value, $Res Function(_IrsAnswerRecord) _then) =
      __$IrsAnswerRecordCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
      @JsonKey(name: 'questionId', fromJson: _parseStringKey)
      String? questionId,
      @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
      @JsonKey(name: 'courseName', fromJson: _parseStringKey)
      String? courseName,
      @JsonKey(name: 'questionType', fromJson: _parseStringKey)
      String? questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKey)
      String? description,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKey) String? ansTime,
      @JsonKey(name: 'teafNam', fromJson: _parseStringKey) String? teafNam,
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
      @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
      @JsonKey(name: 'askTime', fromJson: _parseStringKey) String? askTime,
      @JsonKey(name: 'askDesc', fromJson: _parseStringKey) String? askDesc,
      @JsonKey(name: 'replyContent', fromJson: _parseStringKey)
      String? replyContent,
      @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied});
}

/// @nodoc
class __$IrsAnswerRecordCopyWithImpl<$Res>
    implements _$IrsAnswerRecordCopyWith<$Res> {
  __$IrsAnswerRecordCopyWithImpl(this._self, this._then);

  final _IrsAnswerRecord _self;
  final $Res Function(_IrsAnswerRecord) _then;

  /// Create a copy of IrsAnswerRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? myScore = null,
    Object? totalScore = null,
    Object? questionId = freezed,
    Object? cono = freezed,
    Object? courseName = freezed,
    Object? questionType = freezed,
    Object? description = freezed,
    Object? ansTime = freezed,
    Object? teafNam = freezed,
    Object? teafEnam = freezed,
    Object? imgPath = freezed,
    Object? stdAnswer = freezed,
    Object? myAnswer = freezed,
    Object? correct = freezed,
    Object? hideAns = freezed,
    Object? scoreDesc = freezed,
    Object? optionList = freezed,
    Object? pid = freezed,
    Object? askTime = freezed,
    Object? askDesc = freezed,
    Object? replyContent = freezed,
    Object? replied = freezed,
  }) {
    return _then(_IrsAnswerRecord(
      myScore: null == myScore
          ? _self.myScore
          : myScore // ignore: cast_nullable_to_non_nullable
              as int,
      totalScore: null == totalScore
          ? _self.totalScore
          : totalScore // ignore: cast_nullable_to_non_nullable
              as int,
      questionId: freezed == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String?,
      cono: freezed == cono
          ? _self.cono
          : cono // ignore: cast_nullable_to_non_nullable
              as String?,
      courseName: freezed == courseName
          ? _self.courseName
          : courseName // ignore: cast_nullable_to_non_nullable
              as String?,
      questionType: freezed == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      ansTime: freezed == ansTime
          ? _self.ansTime
          : ansTime // ignore: cast_nullable_to_non_nullable
              as String?,
      teafNam: freezed == teafNam
          ? _self.teafNam
          : teafNam // ignore: cast_nullable_to_non_nullable
              as String?,
      teafEnam: freezed == teafEnam
          ? _self.teafEnam
          : teafEnam // ignore: cast_nullable_to_non_nullable
              as String?,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
      stdAnswer: freezed == stdAnswer
          ? _self.stdAnswer
          : stdAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      myAnswer: freezed == myAnswer
          ? _self.myAnswer
          : myAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      correct: freezed == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool?,
      hideAns: freezed == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool?,
      scoreDesc: freezed == scoreDesc
          ? _self.scoreDesc
          : scoreDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      optionList: freezed == optionList
          ? _self._optionList
          : optionList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubOption>?,
      pid: freezed == pid
          ? _self.pid
          : pid // ignore: cast_nullable_to_non_nullable
              as String?,
      askTime: freezed == askTime
          ? _self.askTime
          : askTime // ignore: cast_nullable_to_non_nullable
              as String?,
      askDesc: freezed == askDesc
          ? _self.askDesc
          : askDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      replyContent: freezed == replyContent
          ? _self.replyContent
          : replyContent // ignore: cast_nullable_to_non_nullable
              as String?,
      replied: freezed == replied
          ? _self.replied
          : replied // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
mixin _$IrsExamDetail {
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  String get description;
  @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
  String get teacherno;
  @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
  String get teafNam;
  @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
  String? get teafEnam;
  @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
  String get ansTime;
  @JsonKey(name: 'totalScore', fromJson: _parseIntKey)
  int get totalScore;
  @JsonKey(name: 'myScore', fromJson: _parseIntKey)
  int get myScore;
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
  bool get hideAns;
  @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
  List<IrsSubQuestion> get subquList;

  /// Create a copy of IrsExamDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsExamDetailCopyWith<IrsExamDetail> get copyWith =>
      _$IrsExamDetailCopyWithImpl<IrsExamDetail>(
          this as IrsExamDetail, _$identity);

  /// Serializes this IrsExamDetail to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsExamDetail;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsExamDetail &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.teacherno, _this.teacherno) ||
                other.teacherno == _this.teacherno) &&
            (identical(other.teafNam, _this.teafNam) ||
                other.teafNam == _this.teafNam) &&
            (identical(other.teafEnam, _this.teafEnam) ||
                other.teafEnam == _this.teafEnam) &&
            (identical(other.ansTime, _this.ansTime) ||
                other.ansTime == _this.ansTime) &&
            (identical(other.totalScore, _this.totalScore) ||
                other.totalScore == _this.totalScore) &&
            (identical(other.myScore, _this.myScore) ||
                other.myScore == _this.myScore) &&
            (identical(other.hideAns, _this.hideAns) ||
                other.hideAns == _this.hideAns) &&
            const DeepCollectionEquality()
                .equals(other.subquList, _this.subquList));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsExamDetail;
    return Object.hash(
        runtimeType,
        _this.description,
        _this.teacherno,
        _this.teafNam,
        _this.teafEnam,
        _this.ansTime,
        _this.totalScore,
        _this.myScore,
        _this.hideAns,
        const DeepCollectionEquality().hash(_this.subquList));
  }

  @override
  String toString() {
    final _this = this as IrsExamDetail;
    return 'IrsExamDetail(description: ${_this.description}, teacherno: ${_this.teacherno}, teafNam: ${_this.teafNam}, teafEnam: ${_this.teafEnam}, ansTime: ${_this.ansTime}, totalScore: ${_this.totalScore}, myScore: ${_this.myScore}, hideAns: ${_this.hideAns}, subquList: ${_this.subquList})';
  }
}

/// @nodoc
abstract mixin class $IrsExamDetailCopyWith<$Res> {
  factory $IrsExamDetailCopyWith(
          IrsExamDetail value, $Res Function(IrsExamDetail) _then) =
      _$IrsExamDetailCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
      String teacherno,
      @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
      String teafNam,
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
      String ansTime,
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
      @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse) bool hideAns,
      @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
      List<IrsSubQuestion> subquList});
}

/// @nodoc
class _$IrsExamDetailCopyWithImpl<$Res>
    implements $IrsExamDetailCopyWith<$Res> {
  _$IrsExamDetailCopyWithImpl(this._self, this._then);

  final IrsExamDetail _self;
  final $Res Function(IrsExamDetail) _then;

  /// Create a copy of IrsExamDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? description = null,
    Object? teacherno = null,
    Object? teafNam = null,
    Object? teafEnam = freezed,
    Object? ansTime = null,
    Object? totalScore = null,
    Object? myScore = null,
    Object? hideAns = null,
    Object? subquList = null,
  }) {
    return _then(IrsExamDetail(
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      teacherno: null == teacherno
          ? _self.teacherno
          : teacherno // ignore: cast_nullable_to_non_nullable
              as String,
      teafNam: null == teafNam
          ? _self.teafNam
          : teafNam // ignore: cast_nullable_to_non_nullable
              as String,
      teafEnam: freezed == teafEnam
          ? _self.teafEnam
          : teafEnam // ignore: cast_nullable_to_non_nullable
              as String?,
      ansTime: null == ansTime
          ? _self.ansTime
          : ansTime // ignore: cast_nullable_to_non_nullable
              as String,
      totalScore: null == totalScore
          ? _self.totalScore
          : totalScore // ignore: cast_nullable_to_non_nullable
              as int,
      myScore: null == myScore
          ? _self.myScore
          : myScore // ignore: cast_nullable_to_non_nullable
              as int,
      hideAns: null == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool,
      subquList: null == subquList
          ? _self.subquList
          : subquList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubQuestion>,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsExamDetail].
extension IrsExamDetailPatterns on IrsExamDetail {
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
    TResult Function(_IrsExamDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail() when $default != null:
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
    TResult Function(_IrsExamDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail():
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
    TResult? Function(_IrsExamDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail() when $default != null:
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
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
            String teacherno,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
            String teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
            String ansTime,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
            List<IrsSubQuestion> subquList)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail() when $default != null:
        return $default(
            _that.description,
            _that.teacherno,
            _that.teafNam,
            _that.teafEnam,
            _that.ansTime,
            _that.totalScore,
            _that.myScore,
            _that.hideAns,
            _that.subquList);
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
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
            String teacherno,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
            String teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
            String ansTime,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
            List<IrsSubQuestion> subquList)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail():
        return $default(
            _that.description,
            _that.teacherno,
            _that.teafNam,
            _that.teafEnam,
            _that.ansTime,
            _that.totalScore,
            _that.myScore,
            _that.hideAns,
            _that.subquList);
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
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
            String teacherno,
            @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
            String teafNam,
            @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
            String? teafEnam,
            @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
            String ansTime,
            @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
            @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
            List<IrsSubQuestion> subquList)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsExamDetail() when $default != null:
        return $default(
            _that.description,
            _that.teacherno,
            _that.teafNam,
            _that.teafEnam,
            _that.ansTime,
            _that.totalScore,
            _that.myScore,
            _that.hideAns,
            _that.subquList);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsExamDetail extends IrsExamDetail {
  const _IrsExamDetail(
      {@JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      this.description = '',
      @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
      this.teacherno = '',
      @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
      this.teafNam = '',
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) this.teafEnam,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
      this.ansTime = '',
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) this.totalScore = 0,
      @JsonKey(name: 'myScore', fromJson: _parseIntKey) this.myScore = 0,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
      this.hideAns = false,
      @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
      List<IrsSubQuestion> subquList = const []})
      : _subquList = subquList,
        super._();
  factory _IrsExamDetail.fromJson(Map<String, dynamic> json) =>
      _$IrsExamDetailFromJson(json);

  @override
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  final String description;
  @override
  @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
  final String teacherno;
  @override
  @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
  final String teafNam;
  @override
  @JsonKey(name: 'teafEnam', fromJson: _parseStringKey)
  final String? teafEnam;
  @override
  @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
  final String ansTime;
  @override
  @JsonKey(name: 'totalScore', fromJson: _parseIntKey)
  final int totalScore;
  @override
  @JsonKey(name: 'myScore', fromJson: _parseIntKey)
  final int myScore;
  @override
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
  final bool hideAns;
  final List<IrsSubQuestion> _subquList;
  @override
  @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
  List<IrsSubQuestion> get subquList {
    if (_subquList is EqualUnmodifiableListView) return _subquList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_subquList);
  }

  /// Create a copy of IrsExamDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsExamDetailCopyWith<_IrsExamDetail> get copyWith =>
      __$IrsExamDetailCopyWithImpl<_IrsExamDetail>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsExamDetailToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsExamDetail &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.teacherno, teacherno) ||
                other.teacherno == teacherno) &&
            (identical(other.teafNam, teafNam) || other.teafNam == teafNam) &&
            (identical(other.teafEnam, teafEnam) ||
                other.teafEnam == teafEnam) &&
            (identical(other.ansTime, ansTime) || other.ansTime == ansTime) &&
            (identical(other.totalScore, totalScore) ||
                other.totalScore == totalScore) &&
            (identical(other.myScore, myScore) || other.myScore == myScore) &&
            (identical(other.hideAns, hideAns) || other.hideAns == hideAns) &&
            const DeepCollectionEquality().equals(other.subquList, _subquList));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        description,
        teacherno,
        teafNam,
        teafEnam,
        ansTime,
        totalScore,
        myScore,
        hideAns,
        const DeepCollectionEquality().hash(_subquList));
  }

  @override
  String toString() {
    return 'IrsExamDetail(description: $description, teacherno: $teacherno, teafNam: $teafNam, teafEnam: $teafEnam, ansTime: $ansTime, totalScore: $totalScore, myScore: $myScore, hideAns: $hideAns, subquList: $subquList)';
  }
}

/// @nodoc
abstract mixin class _$IrsExamDetailCopyWith<$Res>
    implements $IrsExamDetailCopyWith<$Res> {
  factory _$IrsExamDetailCopyWith(
          _IrsExamDetail value, $Res Function(_IrsExamDetail) _then) =
      __$IrsExamDetailCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
      String teacherno,
      @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
      String teafNam,
      @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
      @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
      String ansTime,
      @JsonKey(name: 'totalScore', fromJson: _parseIntKey) int totalScore,
      @JsonKey(name: 'myScore', fromJson: _parseIntKey) int myScore,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse) bool hideAns,
      @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
      List<IrsSubQuestion> subquList});
}

/// @nodoc
class __$IrsExamDetailCopyWithImpl<$Res>
    implements _$IrsExamDetailCopyWith<$Res> {
  __$IrsExamDetailCopyWithImpl(this._self, this._then);

  final _IrsExamDetail _self;
  final $Res Function(_IrsExamDetail) _then;

  /// Create a copy of IrsExamDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? description = null,
    Object? teacherno = null,
    Object? teafNam = null,
    Object? teafEnam = freezed,
    Object? ansTime = null,
    Object? totalScore = null,
    Object? myScore = null,
    Object? hideAns = null,
    Object? subquList = null,
  }) {
    return _then(_IrsExamDetail(
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      teacherno: null == teacherno
          ? _self.teacherno
          : teacherno // ignore: cast_nullable_to_non_nullable
              as String,
      teafNam: null == teafNam
          ? _self.teafNam
          : teafNam // ignore: cast_nullable_to_non_nullable
              as String,
      teafEnam: freezed == teafEnam
          ? _self.teafEnam
          : teafEnam // ignore: cast_nullable_to_non_nullable
              as String?,
      ansTime: null == ansTime
          ? _self.ansTime
          : ansTime // ignore: cast_nullable_to_non_nullable
              as String,
      totalScore: null == totalScore
          ? _self.totalScore
          : totalScore // ignore: cast_nullable_to_non_nullable
              as int,
      myScore: null == myScore
          ? _self.myScore
          : myScore // ignore: cast_nullable_to_non_nullable
              as int,
      hideAns: null == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool,
      subquList: null == subquList
          ? _self._subquList
          : subquList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubQuestion>,
    ));
  }
}

/// @nodoc
mixin _$IrsSubQuestion {
  @JsonKey(name: 'questionId', fromJson: _parseStringKey)
  String? get questionId;
  @JsonKey(name: 'questionType', fromJson: _parseIntKey)
  int get questionType;
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  String get description;
  @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
  List<IrsSubOption>? get optionList;
  @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
  String? get stdAnswer;
  @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
  String? get myAnswer;
  @JsonKey(name: 'score', fromJson: _parseNullableIntKey)
  int? get score;
  @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
  bool get correct;
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
  bool get hideAns;
  @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
  String? get scoreDesc;
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  String? get imgPath;

  /// Create a copy of IrsSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsSubQuestionCopyWith<IrsSubQuestion> get copyWith =>
      _$IrsSubQuestionCopyWithImpl<IrsSubQuestion>(
          this as IrsSubQuestion, _$identity);

  /// Serializes this IrsSubQuestion to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsSubQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsSubQuestion &&
            (identical(other.questionId, _this.questionId) ||
                other.questionId == _this.questionId) &&
            (identical(other.questionType, _this.questionType) ||
                other.questionType == _this.questionType) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            const DeepCollectionEquality()
                .equals(other.optionList, _this.optionList) &&
            (identical(other.stdAnswer, _this.stdAnswer) ||
                other.stdAnswer == _this.stdAnswer) &&
            (identical(other.myAnswer, _this.myAnswer) ||
                other.myAnswer == _this.myAnswer) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            (identical(other.correct, _this.correct) ||
                other.correct == _this.correct) &&
            (identical(other.hideAns, _this.hideAns) ||
                other.hideAns == _this.hideAns) &&
            (identical(other.scoreDesc, _this.scoreDesc) ||
                other.scoreDesc == _this.scoreDesc) &&
            (identical(other.imgPath, _this.imgPath) ||
                other.imgPath == _this.imgPath));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsSubQuestion;
    return Object.hash(
        runtimeType,
        _this.questionId,
        _this.questionType,
        _this.description,
        const DeepCollectionEquality().hash(_this.optionList),
        _this.stdAnswer,
        _this.myAnswer,
        _this.score,
        _this.correct,
        _this.hideAns,
        _this.scoreDesc,
        _this.imgPath);
  }

  @override
  String toString() {
    final _this = this as IrsSubQuestion;
    return 'IrsSubQuestion(questionId: ${_this.questionId}, questionType: ${_this.questionType}, description: ${_this.description}, optionList: ${_this.optionList}, stdAnswer: ${_this.stdAnswer}, myAnswer: ${_this.myAnswer}, score: ${_this.score}, correct: ${_this.correct}, hideAns: ${_this.hideAns}, scoreDesc: ${_this.scoreDesc}, imgPath: ${_this.imgPath})';
  }
}

/// @nodoc
abstract mixin class $IrsSubQuestionCopyWith<$Res> {
  factory $IrsSubQuestionCopyWith(
          IrsSubQuestion value, $Res Function(IrsSubQuestion) _then) =
      _$IrsSubQuestionCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'questionId', fromJson: _parseStringKey)
      String? questionId,
      @JsonKey(name: 'questionType', fromJson: _parseIntKey) int questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
      @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse) bool correct,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse) bool hideAns,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath});
}

/// @nodoc
class _$IrsSubQuestionCopyWithImpl<$Res>
    implements $IrsSubQuestionCopyWith<$Res> {
  _$IrsSubQuestionCopyWithImpl(this._self, this._then);

  final IrsSubQuestion _self;
  final $Res Function(IrsSubQuestion) _then;

  /// Create a copy of IrsSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionId = freezed,
    Object? questionType = null,
    Object? description = null,
    Object? optionList = freezed,
    Object? stdAnswer = freezed,
    Object? myAnswer = freezed,
    Object? score = freezed,
    Object? correct = null,
    Object? hideAns = null,
    Object? scoreDesc = freezed,
    Object? imgPath = freezed,
  }) {
    return _then(IrsSubQuestion(
      questionId: freezed == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String?,
      questionType: null == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as int,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      optionList: freezed == optionList
          ? _self.optionList
          : optionList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubOption>?,
      stdAnswer: freezed == stdAnswer
          ? _self.stdAnswer
          : stdAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      myAnswer: freezed == myAnswer
          ? _self.myAnswer
          : myAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      score: freezed == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int?,
      correct: null == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool,
      hideAns: null == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool,
      scoreDesc: freezed == scoreDesc
          ? _self.scoreDesc
          : scoreDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsSubQuestion].
extension IrsSubQuestionPatterns on IrsSubQuestion {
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
    TResult Function(_IrsSubQuestion value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion() when $default != null:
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
    TResult Function(_IrsSubQuestion value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion():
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
    TResult? Function(_IrsSubQuestion value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion() when $default != null:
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
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey)
            int questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion() when $default != null:
        return $default(
            _that.questionId,
            _that.questionType,
            _that.description,
            _that.optionList,
            _that.stdAnswer,
            _that.myAnswer,
            _that.score,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.imgPath);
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
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey)
            int questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion():
        return $default(
            _that.questionId,
            _that.questionType,
            _that.description,
            _that.optionList,
            _that.stdAnswer,
            _that.myAnswer,
            _that.score,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.imgPath);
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
            @JsonKey(name: 'questionId', fromJson: _parseStringKey)
            String? questionId,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey)
            int questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
            List<IrsSubOption>? optionList,
            @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
            String? stdAnswer,
            @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
            String? myAnswer,
            @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct,
            @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
            bool hideAns,
            @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
            String? scoreDesc,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubQuestion() when $default != null:
        return $default(
            _that.questionId,
            _that.questionType,
            _that.description,
            _that.optionList,
            _that.stdAnswer,
            _that.myAnswer,
            _that.score,
            _that.correct,
            _that.hideAns,
            _that.scoreDesc,
            _that.imgPath);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsSubQuestion extends IrsSubQuestion {
  const _IrsSubQuestion(
      {@JsonKey(name: 'questionId', fromJson: _parseStringKey) this.questionId,
      @JsonKey(name: 'questionType', fromJson: _parseIntKey)
      this.questionType = 2,
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      this.description = '',
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) this.stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) this.myAnswer,
      @JsonKey(name: 'score', fromJson: _parseNullableIntKey) this.score,
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
      this.correct = false,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
      this.hideAns = false,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) this.scoreDesc,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) this.imgPath})
      : _optionList = optionList,
        super._();
  factory _IrsSubQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsSubQuestionFromJson(json);

  @override
  @JsonKey(name: 'questionId', fromJson: _parseStringKey)
  final String? questionId;
  @override
  @JsonKey(name: 'questionType', fromJson: _parseIntKey)
  final int questionType;
  @override
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  final String description;
  final List<IrsSubOption>? _optionList;
  @override
  @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
  List<IrsSubOption>? get optionList {
    final value = _optionList;
    if (value == null) return null;
    if (_optionList is EqualUnmodifiableListView) return _optionList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey)
  final String? stdAnswer;
  @override
  @JsonKey(name: 'myAnswer', fromJson: _parseStringKey)
  final String? myAnswer;
  @override
  @JsonKey(name: 'score', fromJson: _parseNullableIntKey)
  final int? score;
  @override
  @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
  final bool correct;
  @override
  @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
  final bool hideAns;
  @override
  @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey)
  final String? scoreDesc;
  @override
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  final String? imgPath;

  /// Create a copy of IrsSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsSubQuestionCopyWith<_IrsSubQuestion> get copyWith =>
      __$IrsSubQuestionCopyWithImpl<_IrsSubQuestion>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsSubQuestionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsSubQuestion &&
            (identical(other.questionId, questionId) ||
                other.questionId == questionId) &&
            (identical(other.questionType, questionType) ||
                other.questionType == questionType) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other.optionList, _optionList) &&
            (identical(other.stdAnswer, stdAnswer) ||
                other.stdAnswer == stdAnswer) &&
            (identical(other.myAnswer, myAnswer) ||
                other.myAnswer == myAnswer) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.correct, correct) || other.correct == correct) &&
            (identical(other.hideAns, hideAns) || other.hideAns == hideAns) &&
            (identical(other.scoreDesc, scoreDesc) ||
                other.scoreDesc == scoreDesc) &&
            (identical(other.imgPath, imgPath) || other.imgPath == imgPath));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        questionId,
        questionType,
        description,
        const DeepCollectionEquality().hash(_optionList),
        stdAnswer,
        myAnswer,
        score,
        correct,
        hideAns,
        scoreDesc,
        imgPath);
  }

  @override
  String toString() {
    return 'IrsSubQuestion(questionId: $questionId, questionType: $questionType, description: $description, optionList: $optionList, stdAnswer: $stdAnswer, myAnswer: $myAnswer, score: $score, correct: $correct, hideAns: $hideAns, scoreDesc: $scoreDesc, imgPath: $imgPath)';
  }
}

/// @nodoc
abstract mixin class _$IrsSubQuestionCopyWith<$Res>
    implements $IrsSubQuestionCopyWith<$Res> {
  factory _$IrsSubQuestionCopyWith(
          _IrsSubQuestion value, $Res Function(_IrsSubQuestion) _then) =
      __$IrsSubQuestionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'questionId', fromJson: _parseStringKey)
      String? questionId,
      @JsonKey(name: 'questionType', fromJson: _parseIntKey) int questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
      List<IrsSubOption>? optionList,
      @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
      @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
      @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse) bool correct,
      @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse) bool hideAns,
      @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath});
}

/// @nodoc
class __$IrsSubQuestionCopyWithImpl<$Res>
    implements _$IrsSubQuestionCopyWith<$Res> {
  __$IrsSubQuestionCopyWithImpl(this._self, this._then);

  final _IrsSubQuestion _self;
  final $Res Function(_IrsSubQuestion) _then;

  /// Create a copy of IrsSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionId = freezed,
    Object? questionType = null,
    Object? description = null,
    Object? optionList = freezed,
    Object? stdAnswer = freezed,
    Object? myAnswer = freezed,
    Object? score = freezed,
    Object? correct = null,
    Object? hideAns = null,
    Object? scoreDesc = freezed,
    Object? imgPath = freezed,
  }) {
    return _then(_IrsSubQuestion(
      questionId: freezed == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String?,
      questionType: null == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as int,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      optionList: freezed == optionList
          ? _self._optionList
          : optionList // ignore: cast_nullable_to_non_nullable
              as List<IrsSubOption>?,
      stdAnswer: freezed == stdAnswer
          ? _self.stdAnswer
          : stdAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      myAnswer: freezed == myAnswer
          ? _self.myAnswer
          : myAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
      score: freezed == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as int?,
      correct: null == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool,
      hideAns: null == hideAns
          ? _self.hideAns
          : hideAns // ignore: cast_nullable_to_non_nullable
              as bool,
      scoreDesc: freezed == scoreDesc
          ? _self.scoreDesc
          : scoreDesc // ignore: cast_nullable_to_non_nullable
              as String?,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$IrsSubOption {
  @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
  String get optKey;
  @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
  String get optVal;
  @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
  bool get correct;

  /// Create a copy of IrsSubOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsSubOptionCopyWith<IrsSubOption> get copyWith =>
      _$IrsSubOptionCopyWithImpl<IrsSubOption>(
          this as IrsSubOption, _$identity);

  /// Serializes this IrsSubOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsSubOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsSubOption &&
            (identical(other.optKey, _this.optKey) ||
                other.optKey == _this.optKey) &&
            (identical(other.optVal, _this.optVal) ||
                other.optVal == _this.optVal) &&
            (identical(other.correct, _this.correct) ||
                other.correct == _this.correct));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsSubOption;
    return Object.hash(runtimeType, _this.optKey, _this.optVal, _this.correct);
  }

  @override
  String toString() {
    final _this = this as IrsSubOption;
    return 'IrsSubOption(optKey: ${_this.optKey}, optVal: ${_this.optVal}, correct: ${_this.correct})';
  }
}

/// @nodoc
abstract mixin class $IrsSubOptionCopyWith<$Res> {
  factory $IrsSubOptionCopyWith(
          IrsSubOption value, $Res Function(IrsSubOption) _then) =
      _$IrsSubOptionCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty) String optKey,
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty) String optVal,
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse) bool correct});
}

/// @nodoc
class _$IrsSubOptionCopyWithImpl<$Res> implements $IrsSubOptionCopyWith<$Res> {
  _$IrsSubOptionCopyWithImpl(this._self, this._then);

  final IrsSubOption _self;
  final $Res Function(IrsSubOption) _then;

  /// Create a copy of IrsSubOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? optKey = null,
    Object? optVal = null,
    Object? correct = null,
  }) {
    return _then(IrsSubOption(
      optKey: null == optKey
          ? _self.optKey
          : optKey // ignore: cast_nullable_to_non_nullable
              as String,
      optVal: null == optVal
          ? _self.optVal
          : optVal // ignore: cast_nullable_to_non_nullable
              as String,
      correct: null == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsSubOption].
extension IrsSubOptionPatterns on IrsSubOption {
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
    TResult Function(_IrsSubOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption() when $default != null:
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
    TResult Function(_IrsSubOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption():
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
    TResult? Function(_IrsSubOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption() when $default != null:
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String optKey,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String optVal,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption() when $default != null:
        return $default(_that.optKey, _that.optVal, _that.correct);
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String optKey,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String optVal,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption():
        return $default(_that.optKey, _that.optVal, _that.correct);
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String optKey,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String optVal,
            @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
            bool correct)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsSubOption() when $default != null:
        return $default(_that.optKey, _that.optVal, _that.correct);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsSubOption extends IrsSubOption {
  const _IrsSubOption(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
      this.optKey = '',
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
      this.optVal = '',
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
      this.correct = false})
      : super._();
  factory _IrsSubOption.fromJson(Map<String, dynamic> json) =>
      _$IrsSubOptionFromJson(json);

  @override
  @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
  final String optKey;
  @override
  @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
  final String optVal;
  @override
  @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
  final bool correct;

  /// Create a copy of IrsSubOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsSubOptionCopyWith<_IrsSubOption> get copyWith =>
      __$IrsSubOptionCopyWithImpl<_IrsSubOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsSubOptionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsSubOption &&
            (identical(other.optKey, optKey) || other.optKey == optKey) &&
            (identical(other.optVal, optVal) || other.optVal == optVal) &&
            (identical(other.correct, correct) || other.correct == correct));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, optKey, optVal, correct);
  }

  @override
  String toString() {
    return 'IrsSubOption(optKey: $optKey, optVal: $optVal, correct: $correct)';
  }
}

/// @nodoc
abstract mixin class _$IrsSubOptionCopyWith<$Res>
    implements $IrsSubOptionCopyWith<$Res> {
  factory _$IrsSubOptionCopyWith(
          _IrsSubOption value, $Res Function(_IrsSubOption) _then) =
      __$IrsSubOptionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty) String optKey,
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty) String optVal,
      @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse) bool correct});
}

/// @nodoc
class __$IrsSubOptionCopyWithImpl<$Res>
    implements _$IrsSubOptionCopyWith<$Res> {
  __$IrsSubOptionCopyWithImpl(this._self, this._then);

  final _IrsSubOption _self;
  final $Res Function(_IrsSubOption) _then;

  /// Create a copy of IrsSubOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? optKey = null,
    Object? optVal = null,
    Object? correct = null,
  }) {
    return _then(_IrsSubOption(
      optKey: null == optKey
          ? _self.optKey
          : optKey // ignore: cast_nullable_to_non_nullable
              as String,
      optVal: null == optVal
          ? _self.optVal
          : optVal // ignore: cast_nullable_to_non_nullable
              as String,
      correct: null == correct
          ? _self.correct
          : correct // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeSubQuestion {
  @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey)
  int get subQuOrder;
  @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
  String get questionType;
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  String get description;
  @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList)
  List<IrsRealtimeOption> get options;
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  String? get imgPath;
  @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
  String? get imgFile;

  /// Create a copy of IrsRealtimeSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeSubQuestionCopyWith<IrsRealtimeSubQuestion> get copyWith =>
      _$IrsRealtimeSubQuestionCopyWithImpl<IrsRealtimeSubQuestion>(
          this as IrsRealtimeSubQuestion, _$identity);

  /// Serializes this IrsRealtimeSubQuestion to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeSubQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeSubQuestion &&
            (identical(other.subQuOrder, _this.subQuOrder) ||
                other.subQuOrder == _this.subQuOrder) &&
            (identical(other.questionType, _this.questionType) ||
                other.questionType == _this.questionType) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            const DeepCollectionEquality()
                .equals(other.options, _this.options) &&
            (identical(other.imgPath, _this.imgPath) ||
                other.imgPath == _this.imgPath) &&
            (identical(other.imgFile, _this.imgFile) ||
                other.imgFile == _this.imgFile));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeSubQuestion;
    return Object.hash(
        runtimeType,
        _this.subQuOrder,
        _this.questionType,
        _this.description,
        const DeepCollectionEquality().hash(_this.options),
        _this.imgPath,
        _this.imgFile);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeSubQuestion;
    return 'IrsRealtimeSubQuestion(subQuOrder: ${_this.subQuOrder}, questionType: ${_this.questionType}, description: ${_this.description}, options: ${_this.options}, imgPath: ${_this.imgPath}, imgFile: ${_this.imgFile})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeSubQuestionCopyWith<$Res> {
  factory $IrsRealtimeSubQuestionCopyWith(IrsRealtimeSubQuestion value,
          $Res Function(IrsRealtimeSubQuestion) _then) =
      _$IrsRealtimeSubQuestionCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) int subQuOrder,
      @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
      String questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile});
}

/// @nodoc
class _$IrsRealtimeSubQuestionCopyWithImpl<$Res>
    implements $IrsRealtimeSubQuestionCopyWith<$Res> {
  _$IrsRealtimeSubQuestionCopyWithImpl(this._self, this._then);

  final IrsRealtimeSubQuestion _self;
  final $Res Function(IrsRealtimeSubQuestion) _then;

  /// Create a copy of IrsRealtimeSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? subQuOrder = null,
    Object? questionType = null,
    Object? description = null,
    Object? options = null,
    Object? imgPath = freezed,
    Object? imgFile = freezed,
  }) {
    return _then(IrsRealtimeSubQuestion(
      subQuOrder: null == subQuOrder
          ? _self.subQuOrder
          : subQuOrder // ignore: cast_nullable_to_non_nullable
              as int,
      questionType: null == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self.options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeOption>,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
      imgFile: freezed == imgFile
          ? _self.imgFile
          : imgFile // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeSubQuestion].
extension IrsRealtimeSubQuestionPatterns on IrsRealtimeSubQuestion {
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
    TResult Function(_IrsRealtimeSubQuestion value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion() when $default != null:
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
    TResult Function(_IrsRealtimeSubQuestion value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion():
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
    TResult? Function(_IrsRealtimeSubQuestion value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion() when $default != null:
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
            @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) int subQuOrder,
            @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
            String questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion() when $default != null:
        return $default(_that.subQuOrder, _that.questionType, _that.description,
            _that.options, _that.imgPath, _that.imgFile);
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
            @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) int subQuOrder,
            @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
            String questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion():
        return $default(_that.subQuOrder, _that.questionType, _that.description,
            _that.options, _that.imgPath, _that.imgFile);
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
            @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) int subQuOrder,
            @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
            String questionType,
            @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
            String description,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
            String? imgPath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubQuestion() when $default != null:
        return $default(_that.subQuOrder, _that.questionType, _that.description,
            _that.options, _that.imgPath, _that.imgFile);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeSubQuestion extends IrsRealtimeSubQuestion {
  const _IrsRealtimeSubQuestion(
      {@JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) this.subQuOrder = 0,
      @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
      this.questionType = '2',
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      this.description = '',
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options = const [],
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) this.imgPath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) this.imgFile})
      : _options = options,
        super._();
  factory _IrsRealtimeSubQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeSubQuestionFromJson(json);

  @override
  @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey)
  final int subQuOrder;
  @override
  @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
  final String questionType;
  @override
  @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
  final String description;
  final List<IrsRealtimeOption> _options;
  @override
  @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList)
  List<IrsRealtimeOption> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  @override
  @JsonKey(name: 'imgPath', fromJson: _parseStringKey)
  final String? imgPath;
  @override
  @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
  final String? imgFile;

  /// Create a copy of IrsRealtimeSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeSubQuestionCopyWith<_IrsRealtimeSubQuestion> get copyWith =>
      __$IrsRealtimeSubQuestionCopyWithImpl<_IrsRealtimeSubQuestion>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeSubQuestionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeSubQuestion &&
            (identical(other.subQuOrder, subQuOrder) ||
                other.subQuOrder == subQuOrder) &&
            (identical(other.questionType, questionType) ||
                other.questionType == questionType) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(other.options, _options) &&
            (identical(other.imgPath, imgPath) || other.imgPath == imgPath) &&
            (identical(other.imgFile, imgFile) || other.imgFile == imgFile));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, subQuOrder, questionType, description,
        const DeepCollectionEquality().hash(_options), imgPath, imgFile);
  }

  @override
  String toString() {
    return 'IrsRealtimeSubQuestion(subQuOrder: $subQuOrder, questionType: $questionType, description: $description, options: $options, imgPath: $imgPath, imgFile: $imgFile)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeSubQuestionCopyWith<$Res>
    implements $IrsRealtimeSubQuestionCopyWith<$Res> {
  factory _$IrsRealtimeSubQuestionCopyWith(_IrsRealtimeSubQuestion value,
          $Res Function(_IrsRealtimeSubQuestion) _then) =
      __$IrsRealtimeSubQuestionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'subQuOrder', fromJson: _parseIntKey) int subQuOrder,
      @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
      String questionType,
      @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
      String description,
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options,
      @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile});
}

/// @nodoc
class __$IrsRealtimeSubQuestionCopyWithImpl<$Res>
    implements _$IrsRealtimeSubQuestionCopyWith<$Res> {
  __$IrsRealtimeSubQuestionCopyWithImpl(this._self, this._then);

  final _IrsRealtimeSubQuestion _self;
  final $Res Function(_IrsRealtimeSubQuestion) _then;

  /// Create a copy of IrsRealtimeSubQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? subQuOrder = null,
    Object? questionType = null,
    Object? description = null,
    Object? options = null,
    Object? imgPath = freezed,
    Object? imgFile = freezed,
  }) {
    return _then(_IrsRealtimeSubQuestion(
      subQuOrder: null == subQuOrder
          ? _self.subQuOrder
          : subQuOrder // ignore: cast_nullable_to_non_nullable
              as int,
      questionType: null == questionType
          ? _self.questionType
          : questionType // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeOption>,
      imgPath: freezed == imgPath
          ? _self.imgPath
          : imgPath // ignore: cast_nullable_to_non_nullable
              as String?,
      imgFile: freezed == imgFile
          ? _self.imgFile
          : imgFile // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeQuestion {
  @JsonKey(
      name: 'questionId',
      readValue: _readRealtimeQuestionId,
      fromJson: _parseStringKeyOrEmpty)
  String get id;
  @JsonKey(
      name: 'description',
      readValue: _readRealtimeContent,
      fromJson: _parseStringKeyOrEmpty)
  String get content;
  @JsonKey(name: 'questionType', fromJson: _parseIntKey)
  int get type;
  @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList)
  List<IrsRealtimeOption> get options;
  @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
  String get secno;
  @JsonKey(
      name: 'endTime',
      readValue: _readRealtimeAnswerTime,
      fromJson: _parseStringKeyOrEmpty)
  String get answerTime;
  @JsonKey(
      name: 'imgPath',
      readValue: _readRealtimeImagePath,
      fromJson: _parseStringKey)
  String? get imagePath;
  @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
  String? get imgFile;
  @JsonKey(
      name: 'subQuList',
      readValue: _readRealtimeSubQuestions,
      fromJson: _parseRealtimeSubQuestionList)
  List<IrsRealtimeSubQuestion> get subQuestions;
  @JsonKey(name: 'seqList', fromJson: _parseStringKey)
  String? get seqList;
  @JsonKey(name: 'period', fromJson: _parseIntKey)
  int get period;

  /// Create a copy of IrsRealtimeQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeQuestionCopyWith<IrsRealtimeQuestion> get copyWith =>
      _$IrsRealtimeQuestionCopyWithImpl<IrsRealtimeQuestion>(
          this as IrsRealtimeQuestion, _$identity);

  /// Serializes this IrsRealtimeQuestion to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeQuestion &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.content, _this.content) ||
                other.content == _this.content) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            const DeepCollectionEquality()
                .equals(other.options, _this.options) &&
            (identical(other.secno, _this.secno) ||
                other.secno == _this.secno) &&
            (identical(other.answerTime, _this.answerTime) ||
                other.answerTime == _this.answerTime) &&
            (identical(other.imagePath, _this.imagePath) ||
                other.imagePath == _this.imagePath) &&
            (identical(other.imgFile, _this.imgFile) ||
                other.imgFile == _this.imgFile) &&
            const DeepCollectionEquality()
                .equals(other.subQuestions, _this.subQuestions) &&
            (identical(other.seqList, _this.seqList) ||
                other.seqList == _this.seqList) &&
            (identical(other.period, _this.period) ||
                other.period == _this.period));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeQuestion;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.content,
        _this.type,
        const DeepCollectionEquality().hash(_this.options),
        _this.secno,
        _this.answerTime,
        _this.imagePath,
        _this.imgFile,
        const DeepCollectionEquality().hash(_this.subQuestions),
        _this.seqList,
        _this.period);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeQuestion;
    return 'IrsRealtimeQuestion(id: ${_this.id}, content: ${_this.content}, type: ${_this.type}, options: ${_this.options}, secno: ${_this.secno}, answerTime: ${_this.answerTime}, imagePath: ${_this.imagePath}, imgFile: ${_this.imgFile}, subQuestions: ${_this.subQuestions}, seqList: ${_this.seqList}, period: ${_this.period})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeQuestionCopyWith<$Res> {
  factory $IrsRealtimeQuestionCopyWith(
          IrsRealtimeQuestion value, $Res Function(IrsRealtimeQuestion) _then) =
      _$IrsRealtimeQuestionCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(
          name: 'questionId',
          readValue: _readRealtimeQuestionId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'description',
          readValue: _readRealtimeContent,
          fromJson: _parseStringKeyOrEmpty)
      String content,
      @JsonKey(name: 'questionType', fromJson: _parseIntKey) int type,
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options,
      @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty) String secno,
      @JsonKey(
          name: 'endTime',
          readValue: _readRealtimeAnswerTime,
          fromJson: _parseStringKeyOrEmpty)
      String answerTime,
      @JsonKey(
          name: 'imgPath',
          readValue: _readRealtimeImagePath,
          fromJson: _parseStringKey)
      String? imagePath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile,
      @JsonKey(
          name: 'subQuList',
          readValue: _readRealtimeSubQuestions,
          fromJson: _parseRealtimeSubQuestionList)
      List<IrsRealtimeSubQuestion> subQuestions,
      @JsonKey(name: 'seqList', fromJson: _parseStringKey) String? seqList,
      @JsonKey(name: 'period', fromJson: _parseIntKey) int period});
}

/// @nodoc
class _$IrsRealtimeQuestionCopyWithImpl<$Res>
    implements $IrsRealtimeQuestionCopyWith<$Res> {
  _$IrsRealtimeQuestionCopyWithImpl(this._self, this._then);

  final IrsRealtimeQuestion _self;
  final $Res Function(IrsRealtimeQuestion) _then;

  /// Create a copy of IrsRealtimeQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? type = null,
    Object? options = null,
    Object? secno = null,
    Object? answerTime = null,
    Object? imagePath = freezed,
    Object? imgFile = freezed,
    Object? subQuestions = null,
    Object? seqList = freezed,
    Object? period = null,
  }) {
    return _then(IrsRealtimeQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as int,
      options: null == options
          ? _self.options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeOption>,
      secno: null == secno
          ? _self.secno
          : secno // ignore: cast_nullable_to_non_nullable
              as String,
      answerTime: null == answerTime
          ? _self.answerTime
          : answerTime // ignore: cast_nullable_to_non_nullable
              as String,
      imagePath: freezed == imagePath
          ? _self.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      imgFile: freezed == imgFile
          ? _self.imgFile
          : imgFile // ignore: cast_nullable_to_non_nullable
              as String?,
      subQuestions: null == subQuestions
          ? _self.subQuestions
          : subQuestions // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeSubQuestion>,
      seqList: freezed == seqList
          ? _self.seqList
          : seqList // ignore: cast_nullable_to_non_nullable
              as String?,
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeQuestion].
extension IrsRealtimeQuestionPatterns on IrsRealtimeQuestion {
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
    TResult Function(_IrsRealtimeQuestion value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion() when $default != null:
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
    TResult Function(_IrsRealtimeQuestion value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion():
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
    TResult? Function(_IrsRealtimeQuestion value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion() when $default != null:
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
            @JsonKey(
                name: 'questionId',
                readValue: _readRealtimeQuestionId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'description',
                readValue: _readRealtimeContent,
                fromJson: _parseStringKeyOrEmpty)
            String content,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey) int type,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
            String secno,
            @JsonKey(
                name: 'endTime',
                readValue: _readRealtimeAnswerTime,
                fromJson: _parseStringKeyOrEmpty)
            String answerTime,
            @JsonKey(
                name: 'imgPath',
                readValue: _readRealtimeImagePath,
                fromJson: _parseStringKey)
            String? imagePath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile,
            @JsonKey(
                name: 'subQuList',
                readValue: _readRealtimeSubQuestions,
                fromJson: _parseRealtimeSubQuestionList)
            List<IrsRealtimeSubQuestion> subQuestions,
            @JsonKey(name: 'seqList', fromJson: _parseStringKey)
            String? seqList,
            @JsonKey(name: 'period', fromJson: _parseIntKey) int period)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion() when $default != null:
        return $default(
            _that.id,
            _that.content,
            _that.type,
            _that.options,
            _that.secno,
            _that.answerTime,
            _that.imagePath,
            _that.imgFile,
            _that.subQuestions,
            _that.seqList,
            _that.period);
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
            @JsonKey(
                name: 'questionId',
                readValue: _readRealtimeQuestionId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'description',
                readValue: _readRealtimeContent,
                fromJson: _parseStringKeyOrEmpty)
            String content,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey) int type,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
            String secno,
            @JsonKey(
                name: 'endTime',
                readValue: _readRealtimeAnswerTime,
                fromJson: _parseStringKeyOrEmpty)
            String answerTime,
            @JsonKey(
                name: 'imgPath',
                readValue: _readRealtimeImagePath,
                fromJson: _parseStringKey)
            String? imagePath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile,
            @JsonKey(
                name: 'subQuList',
                readValue: _readRealtimeSubQuestions,
                fromJson: _parseRealtimeSubQuestionList)
            List<IrsRealtimeSubQuestion> subQuestions,
            @JsonKey(name: 'seqList', fromJson: _parseStringKey)
            String? seqList,
            @JsonKey(name: 'period', fromJson: _parseIntKey) int period)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion():
        return $default(
            _that.id,
            _that.content,
            _that.type,
            _that.options,
            _that.secno,
            _that.answerTime,
            _that.imagePath,
            _that.imgFile,
            _that.subQuestions,
            _that.seqList,
            _that.period);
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
            @JsonKey(
                name: 'questionId',
                readValue: _readRealtimeQuestionId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'description',
                readValue: _readRealtimeContent,
                fromJson: _parseStringKeyOrEmpty)
            String content,
            @JsonKey(name: 'questionType', fromJson: _parseIntKey) int type,
            @JsonKey(
                name: 'optionList',
                readValue: _readRealtimeOptions,
                fromJson: _parseRealtimeOptionList)
            List<IrsRealtimeOption> options,
            @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
            String secno,
            @JsonKey(
                name: 'endTime',
                readValue: _readRealtimeAnswerTime,
                fromJson: _parseStringKeyOrEmpty)
            String answerTime,
            @JsonKey(
                name: 'imgPath',
                readValue: _readRealtimeImagePath,
                fromJson: _parseStringKey)
            String? imagePath,
            @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
            String? imgFile,
            @JsonKey(
                name: 'subQuList',
                readValue: _readRealtimeSubQuestions,
                fromJson: _parseRealtimeSubQuestionList)
            List<IrsRealtimeSubQuestion> subQuestions,
            @JsonKey(name: 'seqList', fromJson: _parseStringKey)
            String? seqList,
            @JsonKey(name: 'period', fromJson: _parseIntKey) int period)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeQuestion() when $default != null:
        return $default(
            _that.id,
            _that.content,
            _that.type,
            _that.options,
            _that.secno,
            _that.answerTime,
            _that.imagePath,
            _that.imgFile,
            _that.subQuestions,
            _that.seqList,
            _that.period);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeQuestion extends IrsRealtimeQuestion {
  const _IrsRealtimeQuestion(
      {@JsonKey(
          name: 'questionId',
          readValue: _readRealtimeQuestionId,
          fromJson: _parseStringKeyOrEmpty)
      this.id = '',
      @JsonKey(
          name: 'description',
          readValue: _readRealtimeContent,
          fromJson: _parseStringKeyOrEmpty)
      this.content = '',
      @JsonKey(name: 'questionType', fromJson: _parseIntKey) this.type = 2,
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options = const [],
      @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty) this.secno = '',
      @JsonKey(
          name: 'endTime',
          readValue: _readRealtimeAnswerTime,
          fromJson: _parseStringKeyOrEmpty)
      this.answerTime = '',
      @JsonKey(
          name: 'imgPath',
          readValue: _readRealtimeImagePath,
          fromJson: _parseStringKey)
      this.imagePath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) this.imgFile,
      @JsonKey(
          name: 'subQuList',
          readValue: _readRealtimeSubQuestions,
          fromJson: _parseRealtimeSubQuestionList)
      List<IrsRealtimeSubQuestion> subQuestions = const [],
      @JsonKey(name: 'seqList', fromJson: _parseStringKey) this.seqList,
      @JsonKey(name: 'period', fromJson: _parseIntKey) this.period = 0})
      : _options = options,
        _subQuestions = subQuestions,
        super._();
  factory _IrsRealtimeQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeQuestionFromJson(json);

  @override
  @JsonKey(
      name: 'questionId',
      readValue: _readRealtimeQuestionId,
      fromJson: _parseStringKeyOrEmpty)
  final String id;
  @override
  @JsonKey(
      name: 'description',
      readValue: _readRealtimeContent,
      fromJson: _parseStringKeyOrEmpty)
  final String content;
  @override
  @JsonKey(name: 'questionType', fromJson: _parseIntKey)
  final int type;
  final List<IrsRealtimeOption> _options;
  @override
  @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList)
  List<IrsRealtimeOption> get options {
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_options);
  }

  @override
  @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
  final String secno;
  @override
  @JsonKey(
      name: 'endTime',
      readValue: _readRealtimeAnswerTime,
      fromJson: _parseStringKeyOrEmpty)
  final String answerTime;
  @override
  @JsonKey(
      name: 'imgPath',
      readValue: _readRealtimeImagePath,
      fromJson: _parseStringKey)
  final String? imagePath;
  @override
  @JsonKey(name: 'imgFile', fromJson: _parseStringKey)
  final String? imgFile;
  final List<IrsRealtimeSubQuestion> _subQuestions;
  @override
  @JsonKey(
      name: 'subQuList',
      readValue: _readRealtimeSubQuestions,
      fromJson: _parseRealtimeSubQuestionList)
  List<IrsRealtimeSubQuestion> get subQuestions {
    if (_subQuestions is EqualUnmodifiableListView) return _subQuestions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_subQuestions);
  }

  @override
  @JsonKey(name: 'seqList', fromJson: _parseStringKey)
  final String? seqList;
  @override
  @JsonKey(name: 'period', fromJson: _parseIntKey)
  final int period;

  /// Create a copy of IrsRealtimeQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeQuestionCopyWith<_IrsRealtimeQuestion> get copyWith =>
      __$IrsRealtimeQuestionCopyWithImpl<_IrsRealtimeQuestion>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeQuestionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeQuestion &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other.options, _options) &&
            (identical(other.secno, secno) || other.secno == secno) &&
            (identical(other.answerTime, answerTime) ||
                other.answerTime == answerTime) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.imgFile, imgFile) || other.imgFile == imgFile) &&
            const DeepCollectionEquality()
                .equals(other.subQuestions, _subQuestions) &&
            (identical(other.seqList, seqList) || other.seqList == seqList) &&
            (identical(other.period, period) || other.period == period));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        content,
        type,
        const DeepCollectionEquality().hash(_options),
        secno,
        answerTime,
        imagePath,
        imgFile,
        const DeepCollectionEquality().hash(_subQuestions),
        seqList,
        period);
  }

  @override
  String toString() {
    return 'IrsRealtimeQuestion(id: $id, content: $content, type: $type, options: $options, secno: $secno, answerTime: $answerTime, imagePath: $imagePath, imgFile: $imgFile, subQuestions: $subQuestions, seqList: $seqList, period: $period)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeQuestionCopyWith<$Res>
    implements $IrsRealtimeQuestionCopyWith<$Res> {
  factory _$IrsRealtimeQuestionCopyWith(_IrsRealtimeQuestion value,
          $Res Function(_IrsRealtimeQuestion) _then) =
      __$IrsRealtimeQuestionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(
          name: 'questionId',
          readValue: _readRealtimeQuestionId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'description',
          readValue: _readRealtimeContent,
          fromJson: _parseStringKeyOrEmpty)
      String content,
      @JsonKey(name: 'questionType', fromJson: _parseIntKey) int type,
      @JsonKey(
          name: 'optionList',
          readValue: _readRealtimeOptions,
          fromJson: _parseRealtimeOptionList)
      List<IrsRealtimeOption> options,
      @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty) String secno,
      @JsonKey(
          name: 'endTime',
          readValue: _readRealtimeAnswerTime,
          fromJson: _parseStringKeyOrEmpty)
      String answerTime,
      @JsonKey(
          name: 'imgPath',
          readValue: _readRealtimeImagePath,
          fromJson: _parseStringKey)
      String? imagePath,
      @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile,
      @JsonKey(
          name: 'subQuList',
          readValue: _readRealtimeSubQuestions,
          fromJson: _parseRealtimeSubQuestionList)
      List<IrsRealtimeSubQuestion> subQuestions,
      @JsonKey(name: 'seqList', fromJson: _parseStringKey) String? seqList,
      @JsonKey(name: 'period', fromJson: _parseIntKey) int period});
}

/// @nodoc
class __$IrsRealtimeQuestionCopyWithImpl<$Res>
    implements _$IrsRealtimeQuestionCopyWith<$Res> {
  __$IrsRealtimeQuestionCopyWithImpl(this._self, this._then);

  final _IrsRealtimeQuestion _self;
  final $Res Function(_IrsRealtimeQuestion) _then;

  /// Create a copy of IrsRealtimeQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? type = null,
    Object? options = null,
    Object? secno = null,
    Object? answerTime = null,
    Object? imagePath = freezed,
    Object? imgFile = freezed,
    Object? subQuestions = null,
    Object? seqList = freezed,
    Object? period = null,
  }) {
    return _then(_IrsRealtimeQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as int,
      options: null == options
          ? _self._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeOption>,
      secno: null == secno
          ? _self.secno
          : secno // ignore: cast_nullable_to_non_nullable
              as String,
      answerTime: null == answerTime
          ? _self.answerTime
          : answerTime // ignore: cast_nullable_to_non_nullable
              as String,
      imagePath: freezed == imagePath
          ? _self.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      imgFile: freezed == imgFile
          ? _self.imgFile
          : imgFile // ignore: cast_nullable_to_non_nullable
              as String?,
      subQuestions: null == subQuestions
          ? _self._subQuestions
          : subQuestions // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeSubQuestion>,
      seqList: freezed == seqList
          ? _self.seqList
          : seqList // ignore: cast_nullable_to_non_nullable
              as String?,
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeOption {
  @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
  String get key;
  @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
  String get value;

  /// Create a copy of IrsRealtimeOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeOptionCopyWith<IrsRealtimeOption> get copyWith =>
      _$IrsRealtimeOptionCopyWithImpl<IrsRealtimeOption>(
          this as IrsRealtimeOption, _$identity);

  /// Serializes this IrsRealtimeOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeOption &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeOption;
    return Object.hash(runtimeType, _this.key, _this.value);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeOption;
    return 'IrsRealtimeOption(key: ${_this.key}, value: ${_this.value})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeOptionCopyWith<$Res> {
  factory $IrsRealtimeOptionCopyWith(
          IrsRealtimeOption value, $Res Function(IrsRealtimeOption) _then) =
      _$IrsRealtimeOptionCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty) String key,
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty) String value});
}

/// @nodoc
class _$IrsRealtimeOptionCopyWithImpl<$Res>
    implements $IrsRealtimeOptionCopyWith<$Res> {
  _$IrsRealtimeOptionCopyWithImpl(this._self, this._then);

  final IrsRealtimeOption _self;
  final $Res Function(IrsRealtimeOption) _then;

  /// Create a copy of IrsRealtimeOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? value = null,
  }) {
    return _then(IrsRealtimeOption(
      key: null == key
          ? _self.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeOption].
extension IrsRealtimeOptionPatterns on IrsRealtimeOption {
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
    TResult Function(_IrsRealtimeOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption() when $default != null:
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
    TResult Function(_IrsRealtimeOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption():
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
    TResult? Function(_IrsRealtimeOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption() when $default != null:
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String key,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String value)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption() when $default != null:
        return $default(_that.key, _that.value);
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String key,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String value)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption():
        return $default(_that.key, _that.value);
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
            @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
            String key,
            @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
            String value)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeOption() when $default != null:
        return $default(_that.key, _that.value);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeOption extends IrsRealtimeOption {
  const _IrsRealtimeOption(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty) this.key = '',
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
      this.value = ''})
      : super._();
  factory _IrsRealtimeOption.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeOptionFromJson(json);

  @override
  @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
  final String key;
  @override
  @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
  final String value;

  /// Create a copy of IrsRealtimeOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeOptionCopyWith<_IrsRealtimeOption> get copyWith =>
      __$IrsRealtimeOptionCopyWithImpl<_IrsRealtimeOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeOptionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeOption &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, key, value);
  }

  @override
  String toString() {
    return 'IrsRealtimeOption(key: $key, value: $value)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeOptionCopyWith<$Res>
    implements $IrsRealtimeOptionCopyWith<$Res> {
  factory _$IrsRealtimeOptionCopyWith(
          _IrsRealtimeOption value, $Res Function(_IrsRealtimeOption) _then) =
      __$IrsRealtimeOptionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty) String key,
      @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty) String value});
}

/// @nodoc
class __$IrsRealtimeOptionCopyWithImpl<$Res>
    implements _$IrsRealtimeOptionCopyWith<$Res> {
  __$IrsRealtimeOptionCopyWithImpl(this._self, this._then);

  final _IrsRealtimeOption _self;
  final $Res Function(_IrsRealtimeOption) _then;

  /// Create a copy of IrsRealtimeOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? key = null,
    Object? value = null,
  }) {
    return _then(_IrsRealtimeOption(
      key: null == key
          ? _self.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeState {
  List<IrsStudentClass> get availableClasses;
  List<IrsRealtimeTeacher> get availableTeachers;
  IrsStudentClass? get selectedClass;
  IrsRealtimeTeacher? get selectedTeacher;
  IrsRealtimeQuestion? get currentQuestion;
  bool get isLoading;
  bool get isSubmitting;
  String? get error;

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeStateCopyWith<IrsRealtimeState> get copyWith =>
      _$IrsRealtimeStateCopyWithImpl<IrsRealtimeState>(
          this as IrsRealtimeState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeState &&
            const DeepCollectionEquality()
                .equals(other.availableClasses, _this.availableClasses) &&
            const DeepCollectionEquality()
                .equals(other.availableTeachers, _this.availableTeachers) &&
            (identical(other.selectedClass, _this.selectedClass) ||
                other.selectedClass == _this.selectedClass) &&
            (identical(other.selectedTeacher, _this.selectedTeacher) ||
                other.selectedTeacher == _this.selectedTeacher) &&
            (identical(other.currentQuestion, _this.currentQuestion) ||
                other.currentQuestion == _this.currentQuestion) &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            (identical(other.isSubmitting, _this.isSubmitting) ||
                other.isSubmitting == _this.isSubmitting) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error));
  }

  @override
  int get hashCode {
    final _this = this as IrsRealtimeState;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.availableClasses),
        const DeepCollectionEquality().hash(_this.availableTeachers),
        _this.selectedClass,
        _this.selectedTeacher,
        _this.currentQuestion,
        _this.isLoading,
        _this.isSubmitting,
        _this.error);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeState;
    return 'IrsRealtimeState(availableClasses: ${_this.availableClasses}, availableTeachers: ${_this.availableTeachers}, selectedClass: ${_this.selectedClass}, selectedTeacher: ${_this.selectedTeacher}, currentQuestion: ${_this.currentQuestion}, isLoading: ${_this.isLoading}, isSubmitting: ${_this.isSubmitting}, error: ${_this.error})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeStateCopyWith<$Res> {
  factory $IrsRealtimeStateCopyWith(
          IrsRealtimeState value, $Res Function(IrsRealtimeState) _then) =
      _$IrsRealtimeStateCopyWithImpl;
  @useResult
  $Res call(
      {List<IrsStudentClass> availableClasses,
      List<IrsRealtimeTeacher> availableTeachers,
      IrsStudentClass? selectedClass,
      IrsRealtimeTeacher? selectedTeacher,
      IrsRealtimeQuestion? currentQuestion,
      bool isLoading,
      bool isSubmitting,
      String? error});

  $IrsStudentClassCopyWith<$Res>? get selectedClass;
  $IrsRealtimeTeacherCopyWith<$Res>? get selectedTeacher;
  $IrsRealtimeQuestionCopyWith<$Res>? get currentQuestion;
}

/// @nodoc
class _$IrsRealtimeStateCopyWithImpl<$Res>
    implements $IrsRealtimeStateCopyWith<$Res> {
  _$IrsRealtimeStateCopyWithImpl(this._self, this._then);

  final IrsRealtimeState _self;
  final $Res Function(IrsRealtimeState) _then;

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? availableClasses = null,
    Object? availableTeachers = null,
    Object? selectedClass = freezed,
    Object? selectedTeacher = freezed,
    Object? currentQuestion = freezed,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? error = freezed,
  }) {
    return _then(IrsRealtimeState(
      availableClasses: null == availableClasses
          ? _self.availableClasses
          : availableClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      availableTeachers: null == availableTeachers
          ? _self.availableTeachers
          : availableTeachers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
      selectedClass: freezed == selectedClass
          ? _self.selectedClass
          : selectedClass // ignore: cast_nullable_to_non_nullable
              as IrsStudentClass?,
      selectedTeacher: freezed == selectedTeacher
          ? _self.selectedTeacher
          : selectedTeacher // ignore: cast_nullable_to_non_nullable
              as IrsRealtimeTeacher?,
      currentQuestion: freezed == currentQuestion
          ? _self.currentQuestion
          : currentQuestion // ignore: cast_nullable_to_non_nullable
              as IrsRealtimeQuestion?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsStudentClassCopyWith<$Res>? get selectedClass {
    if (_self.selectedClass == null) {
      return null;
    }

    return $IrsStudentClassCopyWith<$Res>(_self.selectedClass!, (value) {
      return _then(_self.copyWith(selectedClass: value));
    });
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsRealtimeTeacherCopyWith<$Res>? get selectedTeacher {
    if (_self.selectedTeacher == null) {
      return null;
    }

    return $IrsRealtimeTeacherCopyWith<$Res>(_self.selectedTeacher!, (value) {
      return _then(_self.copyWith(selectedTeacher: value));
    });
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsRealtimeQuestionCopyWith<$Res>? get currentQuestion {
    if (_self.currentQuestion == null) {
      return null;
    }

    return $IrsRealtimeQuestionCopyWith<$Res>(_self.currentQuestion!, (value) {
      return _then(_self.copyWith(currentQuestion: value));
    });
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeState].
extension IrsRealtimeStatePatterns on IrsRealtimeState {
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
    TResult Function(_IrsRealtimeState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState() when $default != null:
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
    TResult Function(_IrsRealtimeState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState():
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
    TResult? Function(_IrsRealtimeState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState() when $default != null:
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
            List<IrsStudentClass> availableClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsStudentClass? selectedClass,
            IrsRealtimeTeacher? selectedTeacher,
            IrsRealtimeQuestion? currentQuestion,
            bool isLoading,
            bool isSubmitting,
            String? error)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState() when $default != null:
        return $default(
            _that.availableClasses,
            _that.availableTeachers,
            _that.selectedClass,
            _that.selectedTeacher,
            _that.currentQuestion,
            _that.isLoading,
            _that.isSubmitting,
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
            List<IrsStudentClass> availableClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsStudentClass? selectedClass,
            IrsRealtimeTeacher? selectedTeacher,
            IrsRealtimeQuestion? currentQuestion,
            bool isLoading,
            bool isSubmitting,
            String? error)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState():
        return $default(
            _that.availableClasses,
            _that.availableTeachers,
            _that.selectedClass,
            _that.selectedTeacher,
            _that.currentQuestion,
            _that.isLoading,
            _that.isSubmitting,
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
            List<IrsStudentClass> availableClasses,
            List<IrsRealtimeTeacher> availableTeachers,
            IrsStudentClass? selectedClass,
            IrsRealtimeTeacher? selectedTeacher,
            IrsRealtimeQuestion? currentQuestion,
            bool isLoading,
            bool isSubmitting,
            String? error)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeState() when $default != null:
        return $default(
            _that.availableClasses,
            _that.availableTeachers,
            _that.selectedClass,
            _that.selectedTeacher,
            _that.currentQuestion,
            _that.isLoading,
            _that.isSubmitting,
            _that.error);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _IrsRealtimeState implements IrsRealtimeState {
  const _IrsRealtimeState(
      {List<IrsStudentClass> availableClasses = const [],
      List<IrsRealtimeTeacher> availableTeachers = const [],
      this.selectedClass,
      this.selectedTeacher,
      this.currentQuestion,
      this.isLoading = false,
      this.isSubmitting = false,
      this.error})
      : _availableClasses = availableClasses,
        _availableTeachers = availableTeachers;

  final List<IrsStudentClass> _availableClasses;
  @override
  @JsonKey()
  List<IrsStudentClass> get availableClasses {
    if (_availableClasses is EqualUnmodifiableListView)
      return _availableClasses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableClasses);
  }

  final List<IrsRealtimeTeacher> _availableTeachers;
  @override
  @JsonKey()
  List<IrsRealtimeTeacher> get availableTeachers {
    if (_availableTeachers is EqualUnmodifiableListView)
      return _availableTeachers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableTeachers);
  }

  @override
  final IrsStudentClass? selectedClass;
  @override
  final IrsRealtimeTeacher? selectedTeacher;
  @override
  final IrsRealtimeQuestion? currentQuestion;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSubmitting;
  @override
  final String? error;

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeStateCopyWith<_IrsRealtimeState> get copyWith =>
      __$IrsRealtimeStateCopyWithImpl<_IrsRealtimeState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeState &&
            const DeepCollectionEquality()
                .equals(other.availableClasses, _availableClasses) &&
            const DeepCollectionEquality()
                .equals(other.availableTeachers, _availableTeachers) &&
            (identical(other.selectedClass, selectedClass) ||
                other.selectedClass == selectedClass) &&
            (identical(other.selectedTeacher, selectedTeacher) ||
                other.selectedTeacher == selectedTeacher) &&
            (identical(other.currentQuestion, currentQuestion) ||
                other.currentQuestion == currentQuestion) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_availableClasses),
        const DeepCollectionEquality().hash(_availableTeachers),
        selectedClass,
        selectedTeacher,
        currentQuestion,
        isLoading,
        isSubmitting,
        error);
  }

  @override
  String toString() {
    return 'IrsRealtimeState(availableClasses: $availableClasses, availableTeachers: $availableTeachers, selectedClass: $selectedClass, selectedTeacher: $selectedTeacher, currentQuestion: $currentQuestion, isLoading: $isLoading, isSubmitting: $isSubmitting, error: $error)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeStateCopyWith<$Res>
    implements $IrsRealtimeStateCopyWith<$Res> {
  factory _$IrsRealtimeStateCopyWith(
          _IrsRealtimeState value, $Res Function(_IrsRealtimeState) _then) =
      __$IrsRealtimeStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<IrsStudentClass> availableClasses,
      List<IrsRealtimeTeacher> availableTeachers,
      IrsStudentClass? selectedClass,
      IrsRealtimeTeacher? selectedTeacher,
      IrsRealtimeQuestion? currentQuestion,
      bool isLoading,
      bool isSubmitting,
      String? error});

  @override
  $IrsStudentClassCopyWith<$Res>? get selectedClass;
  @override
  $IrsRealtimeTeacherCopyWith<$Res>? get selectedTeacher;
  @override
  $IrsRealtimeQuestionCopyWith<$Res>? get currentQuestion;
}

/// @nodoc
class __$IrsRealtimeStateCopyWithImpl<$Res>
    implements _$IrsRealtimeStateCopyWith<$Res> {
  __$IrsRealtimeStateCopyWithImpl(this._self, this._then);

  final _IrsRealtimeState _self;
  final $Res Function(_IrsRealtimeState) _then;

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? availableClasses = null,
    Object? availableTeachers = null,
    Object? selectedClass = freezed,
    Object? selectedTeacher = freezed,
    Object? currentQuestion = freezed,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? error = freezed,
  }) {
    return _then(_IrsRealtimeState(
      availableClasses: null == availableClasses
          ? _self._availableClasses
          : availableClasses // ignore: cast_nullable_to_non_nullable
              as List<IrsStudentClass>,
      availableTeachers: null == availableTeachers
          ? _self._availableTeachers
          : availableTeachers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeTeacher>,
      selectedClass: freezed == selectedClass
          ? _self.selectedClass
          : selectedClass // ignore: cast_nullable_to_non_nullable
              as IrsStudentClass?,
      selectedTeacher: freezed == selectedTeacher
          ? _self.selectedTeacher
          : selectedTeacher // ignore: cast_nullable_to_non_nullable
              as IrsRealtimeTeacher?,
      currentQuestion: freezed == currentQuestion
          ? _self.currentQuestion
          : currentQuestion // ignore: cast_nullable_to_non_nullable
              as IrsRealtimeQuestion?,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsStudentClassCopyWith<$Res>? get selectedClass {
    if (_self.selectedClass == null) {
      return null;
    }

    return $IrsStudentClassCopyWith<$Res>(_self.selectedClass!, (value) {
      return _then(_self.copyWith(selectedClass: value));
    });
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsRealtimeTeacherCopyWith<$Res>? get selectedTeacher {
    if (_self.selectedTeacher == null) {
      return null;
    }

    return $IrsRealtimeTeacherCopyWith<$Res>(_self.selectedTeacher!, (value) {
      return _then(_self.copyWith(selectedTeacher: value));
    });
  }

  /// Create a copy of IrsRealtimeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IrsRealtimeQuestionCopyWith<$Res>? get currentQuestion {
    if (_self.currentQuestion == null) {
      return null;
    }

    return $IrsRealtimeQuestionCopyWith<$Res>(_self.currentQuestion!, (value) {
      return _then(_self.copyWith(currentQuestion: value));
    });
  }
}

/// @nodoc
mixin _$IrsRealtimeTeacher {
  @JsonKey(
      name: 'teacherNo',
      readValue: _readTeacherId,
      fromJson: _parseStringKeyOrEmpty)
  String get id;
  @JsonKey(
      name: 'teacherName',
      readValue: _readTeacherName,
      fromJson: _parseStringKeyOrEmpty)
  String get name;
  @JsonKey(name: 'teafenam', fromJson: _parseStringKey)
  String? get englishName;
  @JsonKey(name: 'seqno', fromJson: _parseStringKey)
  String? get seqno;

  /// Create a copy of IrsRealtimeTeacher
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeTeacherCopyWith<IrsRealtimeTeacher> get copyWith =>
      _$IrsRealtimeTeacherCopyWithImpl<IrsRealtimeTeacher>(
          this as IrsRealtimeTeacher, _$identity);

  /// Serializes this IrsRealtimeTeacher to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeTeacher;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeTeacher &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.englishName, _this.englishName) ||
                other.englishName == _this.englishName) &&
            (identical(other.seqno, _this.seqno) ||
                other.seqno == _this.seqno));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeTeacher;
    return Object.hash(
        runtimeType, _this.id, _this.name, _this.englishName, _this.seqno);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeTeacher;
    return 'IrsRealtimeTeacher(id: ${_this.id}, name: ${_this.name}, englishName: ${_this.englishName}, seqno: ${_this.seqno})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeTeacherCopyWith<$Res> {
  factory $IrsRealtimeTeacherCopyWith(
          IrsRealtimeTeacher value, $Res Function(IrsRealtimeTeacher) _then) =
      _$IrsRealtimeTeacherCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(
          name: 'teacherNo',
          readValue: _readTeacherId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'teacherName',
          readValue: _readTeacherName,
          fromJson: _parseStringKeyOrEmpty)
      String name,
      @JsonKey(name: 'teafenam', fromJson: _parseStringKey) String? englishName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno});
}

/// @nodoc
class _$IrsRealtimeTeacherCopyWithImpl<$Res>
    implements $IrsRealtimeTeacherCopyWith<$Res> {
  _$IrsRealtimeTeacherCopyWithImpl(this._self, this._then);

  final IrsRealtimeTeacher _self;
  final $Res Function(IrsRealtimeTeacher) _then;

  /// Create a copy of IrsRealtimeTeacher
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? englishName = freezed,
    Object? seqno = freezed,
  }) {
    return _then(IrsRealtimeTeacher(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      englishName: freezed == englishName
          ? _self.englishName
          : englishName // ignore: cast_nullable_to_non_nullable
              as String?,
      seqno: freezed == seqno
          ? _self.seqno
          : seqno // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeTeacher].
extension IrsRealtimeTeacherPatterns on IrsRealtimeTeacher {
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
    TResult Function(_IrsRealtimeTeacher value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher() when $default != null:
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
    TResult Function(_IrsRealtimeTeacher value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher():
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
    TResult? Function(_IrsRealtimeTeacher value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher() when $default != null:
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
            @JsonKey(
                name: 'teacherNo',
                readValue: _readTeacherId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'teacherName',
                readValue: _readTeacherName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'teafenam', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher() when $default != null:
        return $default(_that.id, _that.name, _that.englishName, _that.seqno);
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
            @JsonKey(
                name: 'teacherNo',
                readValue: _readTeacherId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'teacherName',
                readValue: _readTeacherName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'teafenam', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher():
        return $default(_that.id, _that.name, _that.englishName, _that.seqno);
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
            @JsonKey(
                name: 'teacherNo',
                readValue: _readTeacherId,
                fromJson: _parseStringKeyOrEmpty)
            String id,
            @JsonKey(
                name: 'teacherName',
                readValue: _readTeacherName,
                fromJson: _parseStringKeyOrEmpty)
            String name,
            @JsonKey(name: 'teafenam', fromJson: _parseStringKey)
            String? englishName,
            @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeTeacher() when $default != null:
        return $default(_that.id, _that.name, _that.englishName, _that.seqno);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeTeacher extends IrsRealtimeTeacher {
  const _IrsRealtimeTeacher(
      {@JsonKey(
          name: 'teacherNo',
          readValue: _readTeacherId,
          fromJson: _parseStringKeyOrEmpty)
      this.id = '',
      @JsonKey(
          name: 'teacherName',
          readValue: _readTeacherName,
          fromJson: _parseStringKeyOrEmpty)
      this.name = '',
      @JsonKey(name: 'teafenam', fromJson: _parseStringKey) this.englishName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) this.seqno})
      : super._();
  factory _IrsRealtimeTeacher.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeTeacherFromJson(json);

  @override
  @JsonKey(
      name: 'teacherNo',
      readValue: _readTeacherId,
      fromJson: _parseStringKeyOrEmpty)
  final String id;
  @override
  @JsonKey(
      name: 'teacherName',
      readValue: _readTeacherName,
      fromJson: _parseStringKeyOrEmpty)
  final String name;
  @override
  @JsonKey(name: 'teafenam', fromJson: _parseStringKey)
  final String? englishName;
  @override
  @JsonKey(name: 'seqno', fromJson: _parseStringKey)
  final String? seqno;

  /// Create a copy of IrsRealtimeTeacher
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeTeacherCopyWith<_IrsRealtimeTeacher> get copyWith =>
      __$IrsRealtimeTeacherCopyWithImpl<_IrsRealtimeTeacher>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeTeacherToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeTeacher &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.englishName, englishName) ||
                other.englishName == englishName) &&
            (identical(other.seqno, seqno) || other.seqno == seqno));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, englishName, seqno);
  }

  @override
  String toString() {
    return 'IrsRealtimeTeacher(id: $id, name: $name, englishName: $englishName, seqno: $seqno)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeTeacherCopyWith<$Res>
    implements $IrsRealtimeTeacherCopyWith<$Res> {
  factory _$IrsRealtimeTeacherCopyWith(
          _IrsRealtimeTeacher value, $Res Function(_IrsRealtimeTeacher) _then) =
      __$IrsRealtimeTeacherCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(
          name: 'teacherNo',
          readValue: _readTeacherId,
          fromJson: _parseStringKeyOrEmpty)
      String id,
      @JsonKey(
          name: 'teacherName',
          readValue: _readTeacherName,
          fromJson: _parseStringKeyOrEmpty)
      String name,
      @JsonKey(name: 'teafenam', fromJson: _parseStringKey) String? englishName,
      @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno});
}

/// @nodoc
class __$IrsRealtimeTeacherCopyWithImpl<$Res>
    implements _$IrsRealtimeTeacherCopyWith<$Res> {
  __$IrsRealtimeTeacherCopyWithImpl(this._self, this._then);

  final _IrsRealtimeTeacher _self;
  final $Res Function(_IrsRealtimeTeacher) _then;

  /// Create a copy of IrsRealtimeTeacher
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? englishName = freezed,
    Object? seqno = freezed,
  }) {
    return _then(_IrsRealtimeTeacher(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      englishName: freezed == englishName
          ? _self.englishName
          : englishName // ignore: cast_nullable_to_non_nullable
              as String?,
      seqno: freezed == seqno
          ? _self.seqno
          : seqno // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeSubmitRequest {
  String get classId;
  String get studentId;
  String get teacherNo;
  String get secno;
  String get username;
  List<IrsRealtimeAnswer> get answers;

  /// Create a copy of IrsRealtimeSubmitRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeSubmitRequestCopyWith<IrsRealtimeSubmitRequest> get copyWith =>
      _$IrsRealtimeSubmitRequestCopyWithImpl<IrsRealtimeSubmitRequest>(
          this as IrsRealtimeSubmitRequest, _$identity);

  /// Serializes this IrsRealtimeSubmitRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeSubmitRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeSubmitRequest &&
            (identical(other.classId, _this.classId) ||
                other.classId == _this.classId) &&
            (identical(other.studentId, _this.studentId) ||
                other.studentId == _this.studentId) &&
            (identical(other.teacherNo, _this.teacherNo) ||
                other.teacherNo == _this.teacherNo) &&
            (identical(other.secno, _this.secno) ||
                other.secno == _this.secno) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username) &&
            const DeepCollectionEquality()
                .equals(other.answers, _this.answers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeSubmitRequest;
    return Object.hash(
        runtimeType,
        _this.classId,
        _this.studentId,
        _this.teacherNo,
        _this.secno,
        _this.username,
        const DeepCollectionEquality().hash(_this.answers));
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeSubmitRequest;
    return 'IrsRealtimeSubmitRequest(classId: ${_this.classId}, studentId: ${_this.studentId}, teacherNo: ${_this.teacherNo}, secno: ${_this.secno}, username: ${_this.username}, answers: ${_this.answers})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeSubmitRequestCopyWith<$Res> {
  factory $IrsRealtimeSubmitRequestCopyWith(IrsRealtimeSubmitRequest value,
          $Res Function(IrsRealtimeSubmitRequest) _then) =
      _$IrsRealtimeSubmitRequestCopyWithImpl;
  @useResult
  $Res call(
      {String classId,
      String studentId,
      String teacherNo,
      String secno,
      String username,
      List<IrsRealtimeAnswer> answers});
}

/// @nodoc
class _$IrsRealtimeSubmitRequestCopyWithImpl<$Res>
    implements $IrsRealtimeSubmitRequestCopyWith<$Res> {
  _$IrsRealtimeSubmitRequestCopyWithImpl(this._self, this._then);

  final IrsRealtimeSubmitRequest _self;
  final $Res Function(IrsRealtimeSubmitRequest) _then;

  /// Create a copy of IrsRealtimeSubmitRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? classId = null,
    Object? studentId = null,
    Object? teacherNo = null,
    Object? secno = null,
    Object? username = null,
    Object? answers = null,
  }) {
    return _then(IrsRealtimeSubmitRequest(
      classId: null == classId
          ? _self.classId
          : classId // ignore: cast_nullable_to_non_nullable
              as String,
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as String,
      teacherNo: null == teacherNo
          ? _self.teacherNo
          : teacherNo // ignore: cast_nullable_to_non_nullable
              as String,
      secno: null == secno
          ? _self.secno
          : secno // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _self.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      answers: null == answers
          ? _self.answers
          : answers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeAnswer>,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeSubmitRequest].
extension IrsRealtimeSubmitRequestPatterns on IrsRealtimeSubmitRequest {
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
    TResult Function(_IrsRealtimeSubmitRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest() when $default != null:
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
    TResult Function(_IrsRealtimeSubmitRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest():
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
    TResult? Function(_IrsRealtimeSubmitRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest() when $default != null:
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
    TResult Function(String classId, String studentId, String teacherNo,
            String secno, String username, List<IrsRealtimeAnswer> answers)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest() when $default != null:
        return $default(_that.classId, _that.studentId, _that.teacherNo,
            _that.secno, _that.username, _that.answers);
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
    TResult Function(String classId, String studentId, String teacherNo,
            String secno, String username, List<IrsRealtimeAnswer> answers)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest():
        return $default(_that.classId, _that.studentId, _that.teacherNo,
            _that.secno, _that.username, _that.answers);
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
    TResult? Function(String classId, String studentId, String teacherNo,
            String secno, String username, List<IrsRealtimeAnswer> answers)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeSubmitRequest() when $default != null:
        return $default(_that.classId, _that.studentId, _that.teacherNo,
            _that.secno, _that.username, _that.answers);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeSubmitRequest implements IrsRealtimeSubmitRequest {
  const _IrsRealtimeSubmitRequest(
      {required this.classId,
      required this.studentId,
      required this.teacherNo,
      required this.secno,
      required this.username,
      required List<IrsRealtimeAnswer> answers})
      : _answers = answers;
  factory _IrsRealtimeSubmitRequest.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeSubmitRequestFromJson(json);

  @override
  final String classId;
  @override
  final String studentId;
  @override
  final String teacherNo;
  @override
  final String secno;
  @override
  final String username;
  final List<IrsRealtimeAnswer> _answers;
  @override
  List<IrsRealtimeAnswer> get answers {
    if (_answers is EqualUnmodifiableListView) return _answers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answers);
  }

  /// Create a copy of IrsRealtimeSubmitRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeSubmitRequestCopyWith<_IrsRealtimeSubmitRequest> get copyWith =>
      __$IrsRealtimeSubmitRequestCopyWithImpl<_IrsRealtimeSubmitRequest>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeSubmitRequestToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeSubmitRequest &&
            (identical(other.classId, classId) || other.classId == classId) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.teacherNo, teacherNo) ||
                other.teacherNo == teacherNo) &&
            (identical(other.secno, secno) || other.secno == secno) &&
            (identical(other.username, username) ||
                other.username == username) &&
            const DeepCollectionEquality().equals(other.answers, _answers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, classId, studentId, teacherNo, secno,
        username, const DeepCollectionEquality().hash(_answers));
  }

  @override
  String toString() {
    return 'IrsRealtimeSubmitRequest(classId: $classId, studentId: $studentId, teacherNo: $teacherNo, secno: $secno, username: $username, answers: $answers)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeSubmitRequestCopyWith<$Res>
    implements $IrsRealtimeSubmitRequestCopyWith<$Res> {
  factory _$IrsRealtimeSubmitRequestCopyWith(_IrsRealtimeSubmitRequest value,
          $Res Function(_IrsRealtimeSubmitRequest) _then) =
      __$IrsRealtimeSubmitRequestCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String classId,
      String studentId,
      String teacherNo,
      String secno,
      String username,
      List<IrsRealtimeAnswer> answers});
}

/// @nodoc
class __$IrsRealtimeSubmitRequestCopyWithImpl<$Res>
    implements _$IrsRealtimeSubmitRequestCopyWith<$Res> {
  __$IrsRealtimeSubmitRequestCopyWithImpl(this._self, this._then);

  final _IrsRealtimeSubmitRequest _self;
  final $Res Function(_IrsRealtimeSubmitRequest) _then;

  /// Create a copy of IrsRealtimeSubmitRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? classId = null,
    Object? studentId = null,
    Object? teacherNo = null,
    Object? secno = null,
    Object? username = null,
    Object? answers = null,
  }) {
    return _then(_IrsRealtimeSubmitRequest(
      classId: null == classId
          ? _self.classId
          : classId // ignore: cast_nullable_to_non_nullable
              as String,
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as String,
      teacherNo: null == teacherNo
          ? _self.teacherNo
          : teacherNo // ignore: cast_nullable_to_non_nullable
              as String,
      secno: null == secno
          ? _self.secno
          : secno // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _self.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      answers: null == answers
          ? _self._answers
          : answers // ignore: cast_nullable_to_non_nullable
              as List<IrsRealtimeAnswer>,
    ));
  }
}

/// @nodoc
mixin _$IrsRealtimeAnswer {
  String get questionId;
  List<String> get optionIds;
  String? get textAnswer;

  /// Create a copy of IrsRealtimeAnswer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IrsRealtimeAnswerCopyWith<IrsRealtimeAnswer> get copyWith =>
      _$IrsRealtimeAnswerCopyWithImpl<IrsRealtimeAnswer>(
          this as IrsRealtimeAnswer, _$identity);

  /// Serializes this IrsRealtimeAnswer to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as IrsRealtimeAnswer;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IrsRealtimeAnswer &&
            (identical(other.questionId, _this.questionId) ||
                other.questionId == _this.questionId) &&
            const DeepCollectionEquality()
                .equals(other.optionIds, _this.optionIds) &&
            (identical(other.textAnswer, _this.textAnswer) ||
                other.textAnswer == _this.textAnswer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as IrsRealtimeAnswer;
    return Object.hash(runtimeType, _this.questionId,
        const DeepCollectionEquality().hash(_this.optionIds), _this.textAnswer);
  }

  @override
  String toString() {
    final _this = this as IrsRealtimeAnswer;
    return 'IrsRealtimeAnswer(questionId: ${_this.questionId}, optionIds: ${_this.optionIds}, textAnswer: ${_this.textAnswer})';
  }
}

/// @nodoc
abstract mixin class $IrsRealtimeAnswerCopyWith<$Res> {
  factory $IrsRealtimeAnswerCopyWith(
          IrsRealtimeAnswer value, $Res Function(IrsRealtimeAnswer) _then) =
      _$IrsRealtimeAnswerCopyWithImpl;
  @useResult
  $Res call({String questionId, List<String> optionIds, String? textAnswer});
}

/// @nodoc
class _$IrsRealtimeAnswerCopyWithImpl<$Res>
    implements $IrsRealtimeAnswerCopyWith<$Res> {
  _$IrsRealtimeAnswerCopyWithImpl(this._self, this._then);

  final IrsRealtimeAnswer _self;
  final $Res Function(IrsRealtimeAnswer) _then;

  /// Create a copy of IrsRealtimeAnswer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionId = null,
    Object? optionIds = null,
    Object? textAnswer = freezed,
  }) {
    return _then(IrsRealtimeAnswer(
      questionId: null == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String,
      optionIds: null == optionIds
          ? _self.optionIds
          : optionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      textAnswer: freezed == textAnswer
          ? _self.textAnswer
          : textAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [IrsRealtimeAnswer].
extension IrsRealtimeAnswerPatterns on IrsRealtimeAnswer {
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
    TResult Function(_IrsRealtimeAnswer value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer() when $default != null:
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
    TResult Function(_IrsRealtimeAnswer value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer():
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
    TResult? Function(_IrsRealtimeAnswer value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer() when $default != null:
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
            String questionId, List<String> optionIds, String? textAnswer)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer() when $default != null:
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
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
            String questionId, List<String> optionIds, String? textAnswer)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer():
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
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
            String questionId, List<String> optionIds, String? textAnswer)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _IrsRealtimeAnswer() when $default != null:
        return $default(_that.questionId, _that.optionIds, _that.textAnswer);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _IrsRealtimeAnswer implements IrsRealtimeAnswer {
  const _IrsRealtimeAnswer(
      {required this.questionId,
      required List<String> optionIds,
      this.textAnswer})
      : _optionIds = optionIds;
  factory _IrsRealtimeAnswer.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeAnswerFromJson(json);

  @override
  final String questionId;
  final List<String> _optionIds;
  @override
  List<String> get optionIds {
    if (_optionIds is EqualUnmodifiableListView) return _optionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_optionIds);
  }

  @override
  final String? textAnswer;

  /// Create a copy of IrsRealtimeAnswer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IrsRealtimeAnswerCopyWith<_IrsRealtimeAnswer> get copyWith =>
      __$IrsRealtimeAnswerCopyWithImpl<_IrsRealtimeAnswer>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IrsRealtimeAnswerToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IrsRealtimeAnswer &&
            (identical(other.questionId, questionId) ||
                other.questionId == questionId) &&
            const DeepCollectionEquality()
                .equals(other.optionIds, _optionIds) &&
            (identical(other.textAnswer, textAnswer) ||
                other.textAnswer == textAnswer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, questionId,
        const DeepCollectionEquality().hash(_optionIds), textAnswer);
  }

  @override
  String toString() {
    return 'IrsRealtimeAnswer(questionId: $questionId, optionIds: $optionIds, textAnswer: $textAnswer)';
  }
}

/// @nodoc
abstract mixin class _$IrsRealtimeAnswerCopyWith<$Res>
    implements $IrsRealtimeAnswerCopyWith<$Res> {
  factory _$IrsRealtimeAnswerCopyWith(
          _IrsRealtimeAnswer value, $Res Function(_IrsRealtimeAnswer) _then) =
      __$IrsRealtimeAnswerCopyWithImpl;
  @override
  @useResult
  $Res call({String questionId, List<String> optionIds, String? textAnswer});
}

/// @nodoc
class __$IrsRealtimeAnswerCopyWithImpl<$Res>
    implements _$IrsRealtimeAnswerCopyWith<$Res> {
  __$IrsRealtimeAnswerCopyWithImpl(this._self, this._then);

  final _IrsRealtimeAnswer _self;
  final $Res Function(_IrsRealtimeAnswer) _then;

  /// Create a copy of IrsRealtimeAnswer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? questionId = null,
    Object? optionIds = null,
    Object? textAnswer = freezed,
  }) {
    return _then(_IrsRealtimeAnswer(
      questionId: null == questionId
          ? _self.questionId
          : questionId // ignore: cast_nullable_to_non_nullable
              as String,
      optionIds: null == optionIds
          ? _self._optionIds
          : optionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      textAnswer: freezed == textAnswer
          ? _self.textAnswer
          : textAnswer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
