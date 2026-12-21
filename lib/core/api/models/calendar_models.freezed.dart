// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calendar_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CalendarEventType {
  String get code;
  String get name;
  String get color;
  String get icon;

  /// Create a copy of CalendarEventType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CalendarEventTypeCopyWith<CalendarEventType> get copyWith =>
      _$CalendarEventTypeCopyWithImpl<CalendarEventType>(
          this as CalendarEventType, _$identity);

  /// Serializes this CalendarEventType to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CalendarEventType;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CalendarEventType &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.color, _this.color) ||
                other.color == _this.color) &&
            (identical(other.icon, _this.icon) || other.icon == _this.icon));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CalendarEventType;
    return Object.hash(
        runtimeType, _this.code, _this.name, _this.color, _this.icon);
  }

  @override
  String toString() {
    final _this = this as CalendarEventType;
    return 'CalendarEventType(code: ${_this.code}, name: ${_this.name}, color: ${_this.color}, icon: ${_this.icon})';
  }
}

/// @nodoc
abstract mixin class $CalendarEventTypeCopyWith<$Res> {
  factory $CalendarEventTypeCopyWith(
          CalendarEventType value, $Res Function(CalendarEventType) _then) =
      _$CalendarEventTypeCopyWithImpl;
  @useResult
  $Res call({String code, String name, String color, String icon});
}

/// @nodoc
class _$CalendarEventTypeCopyWithImpl<$Res>
    implements $CalendarEventTypeCopyWith<$Res> {
  _$CalendarEventTypeCopyWithImpl(this._self, this._then);

  final CalendarEventType _self;
  final $Res Function(CalendarEventType) _then;

  /// Create a copy of CalendarEventType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? name = null,
    Object? color = null,
    Object? icon = null,
  }) {
    return _then(CalendarEventType(
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _self.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [CalendarEventType].
extension CalendarEventTypePatterns on CalendarEventType {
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
    TResult Function(_CalendarEventType value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType() when $default != null:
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
    TResult Function(_CalendarEventType value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType():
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
    TResult? Function(_CalendarEventType value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType() when $default != null:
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
    TResult Function(String code, String name, String color, String icon)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType() when $default != null:
        return $default(_that.code, _that.name, _that.color, _that.icon);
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
    TResult Function(String code, String name, String color, String icon)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType():
        return $default(_that.code, _that.name, _that.color, _that.icon);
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
    TResult? Function(String code, String name, String color, String icon)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarEventType() when $default != null:
        return $default(_that.code, _that.name, _that.color, _that.icon);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CalendarEventType implements CalendarEventType {
  const _CalendarEventType(
      {required this.code,
      required this.name,
      required this.color,
      this.icon = ''});
  factory _CalendarEventType.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventTypeFromJson(json);

  @override
  final String code;
  @override
  final String name;
  @override
  final String color;
  @override
  @JsonKey()
  final String icon;

  /// Create a copy of CalendarEventType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CalendarEventTypeCopyWith<_CalendarEventType> get copyWith =>
      __$CalendarEventTypeCopyWithImpl<_CalendarEventType>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CalendarEventTypeToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CalendarEventType &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.icon, icon) || other.icon == icon));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, code, name, color, icon);
  }

  @override
  String toString() {
    return 'CalendarEventType(code: $code, name: $name, color: $color, icon: $icon)';
  }
}

/// @nodoc
abstract mixin class _$CalendarEventTypeCopyWith<$Res>
    implements $CalendarEventTypeCopyWith<$Res> {
  factory _$CalendarEventTypeCopyWith(
          _CalendarEventType value, $Res Function(_CalendarEventType) _then) =
      __$CalendarEventTypeCopyWithImpl;
  @override
  @useResult
  $Res call({String code, String name, String color, String icon});
}

/// @nodoc
class __$CalendarEventTypeCopyWithImpl<$Res>
    implements _$CalendarEventTypeCopyWith<$Res> {
  __$CalendarEventTypeCopyWithImpl(this._self, this._then);

  final _CalendarEventType _self;
  final $Res Function(_CalendarEventType) _then;

  /// Create a copy of CalendarEventType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? code = null,
    Object? name = null,
    Object? color = null,
    Object? icon = null,
  }) {
    return _then(_CalendarEventType(
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _self.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$CalendarState {
  CalendarView get currentView;
  DateTime? get currentMonth;
  DateTime? get currentWeekStart;
  DateTime? get currentDay;
  Map<String, List<CalendarEvent>> get eventsCache;
  Map<String, int> get cacheTimestamps;
  bool get isLoading;
  String? get error;
  bool get isOffline;

  /// Create a copy of CalendarState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CalendarStateCopyWith<CalendarState> get copyWith =>
      _$CalendarStateCopyWithImpl<CalendarState>(
          this as CalendarState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CalendarState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CalendarState &&
            (identical(other.currentView, _this.currentView) ||
                other.currentView == _this.currentView) &&
            (identical(other.currentMonth, _this.currentMonth) ||
                other.currentMonth == _this.currentMonth) &&
            (identical(other.currentWeekStart, _this.currentWeekStart) ||
                other.currentWeekStart == _this.currentWeekStart) &&
            (identical(other.currentDay, _this.currentDay) ||
                other.currentDay == _this.currentDay) &&
            const DeepCollectionEquality()
                .equals(other.eventsCache, _this.eventsCache) &&
            const DeepCollectionEquality()
                .equals(other.cacheTimestamps, _this.cacheTimestamps) &&
            (identical(other.isLoading, _this.isLoading) ||
                other.isLoading == _this.isLoading) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            (identical(other.isOffline, _this.isOffline) ||
                other.isOffline == _this.isOffline));
  }

  @override
  int get hashCode {
    final _this = this as CalendarState;
    return Object.hash(
        runtimeType,
        _this.currentView,
        _this.currentMonth,
        _this.currentWeekStart,
        _this.currentDay,
        const DeepCollectionEquality().hash(_this.eventsCache),
        const DeepCollectionEquality().hash(_this.cacheTimestamps),
        _this.isLoading,
        _this.error,
        _this.isOffline);
  }

  @override
  String toString() {
    final _this = this as CalendarState;
    return 'CalendarState(currentView: ${_this.currentView}, currentMonth: ${_this.currentMonth}, currentWeekStart: ${_this.currentWeekStart}, currentDay: ${_this.currentDay}, eventsCache: ${_this.eventsCache}, cacheTimestamps: ${_this.cacheTimestamps}, isLoading: ${_this.isLoading}, error: ${_this.error}, isOffline: ${_this.isOffline})';
  }
}

/// @nodoc
abstract mixin class $CalendarStateCopyWith<$Res> {
  factory $CalendarStateCopyWith(
          CalendarState value, $Res Function(CalendarState) _then) =
      _$CalendarStateCopyWithImpl;
  @useResult
  $Res call(
      {CalendarView currentView,
      DateTime? currentMonth,
      DateTime? currentWeekStart,
      DateTime? currentDay,
      Map<String, List<CalendarEvent>> eventsCache,
      Map<String, int> cacheTimestamps,
      bool isLoading,
      String? error,
      bool isOffline});
}

/// @nodoc
class _$CalendarStateCopyWithImpl<$Res>
    implements $CalendarStateCopyWith<$Res> {
  _$CalendarStateCopyWithImpl(this._self, this._then);

  final CalendarState _self;
  final $Res Function(CalendarState) _then;

  /// Create a copy of CalendarState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentView = null,
    Object? currentMonth = freezed,
    Object? currentWeekStart = freezed,
    Object? currentDay = freezed,
    Object? eventsCache = null,
    Object? cacheTimestamps = null,
    Object? isLoading = null,
    Object? error = freezed,
    Object? isOffline = null,
  }) {
    return _then(CalendarState(
      currentView: null == currentView
          ? _self.currentView
          : currentView // ignore: cast_nullable_to_non_nullable
              as CalendarView,
      currentMonth: freezed == currentMonth
          ? _self.currentMonth
          : currentMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentWeekStart: freezed == currentWeekStart
          ? _self.currentWeekStart
          : currentWeekStart // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentDay: freezed == currentDay
          ? _self.currentDay
          : currentDay // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      eventsCache: null == eventsCache
          ? _self.eventsCache
          : eventsCache // ignore: cast_nullable_to_non_nullable
              as Map<String, List<CalendarEvent>>,
      cacheTimestamps: null == cacheTimestamps
          ? _self.cacheTimestamps
          : cacheTimestamps // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isOffline: null == isOffline
          ? _self.isOffline
          : isOffline // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [CalendarState].
extension CalendarStatePatterns on CalendarState {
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
    TResult Function(_CalendarState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CalendarState() when $default != null:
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
    TResult Function(_CalendarState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarState():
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
    TResult? Function(_CalendarState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarState() when $default != null:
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
            CalendarView currentView,
            DateTime? currentMonth,
            DateTime? currentWeekStart,
            DateTime? currentDay,
            Map<String, List<CalendarEvent>> eventsCache,
            Map<String, int> cacheTimestamps,
            bool isLoading,
            String? error,
            bool isOffline)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CalendarState() when $default != null:
        return $default(
            _that.currentView,
            _that.currentMonth,
            _that.currentWeekStart,
            _that.currentDay,
            _that.eventsCache,
            _that.cacheTimestamps,
            _that.isLoading,
            _that.error,
            _that.isOffline);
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
            CalendarView currentView,
            DateTime? currentMonth,
            DateTime? currentWeekStart,
            DateTime? currentDay,
            Map<String, List<CalendarEvent>> eventsCache,
            Map<String, int> cacheTimestamps,
            bool isLoading,
            String? error,
            bool isOffline)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarState():
        return $default(
            _that.currentView,
            _that.currentMonth,
            _that.currentWeekStart,
            _that.currentDay,
            _that.eventsCache,
            _that.cacheTimestamps,
            _that.isLoading,
            _that.error,
            _that.isOffline);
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
            CalendarView currentView,
            DateTime? currentMonth,
            DateTime? currentWeekStart,
            DateTime? currentDay,
            Map<String, List<CalendarEvent>> eventsCache,
            Map<String, int> cacheTimestamps,
            bool isLoading,
            String? error,
            bool isOffline)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarState() when $default != null:
        return $default(
            _that.currentView,
            _that.currentMonth,
            _that.currentWeekStart,
            _that.currentDay,
            _that.eventsCache,
            _that.cacheTimestamps,
            _that.isLoading,
            _that.error,
            _that.isOffline);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CalendarState implements CalendarState {
  const _CalendarState(
      {this.currentView = CalendarView.month,
      this.currentMonth,
      this.currentWeekStart,
      this.currentDay,
      Map<String, List<CalendarEvent>> eventsCache = const {},
      Map<String, int> cacheTimestamps = const {},
      this.isLoading = false,
      this.error,
      this.isOffline = false})
      : _eventsCache = eventsCache,
        _cacheTimestamps = cacheTimestamps;

  @override
  @JsonKey()
  final CalendarView currentView;
  @override
  final DateTime? currentMonth;
  @override
  final DateTime? currentWeekStart;
  @override
  final DateTime? currentDay;
  final Map<String, List<CalendarEvent>> _eventsCache;
  @override
  @JsonKey()
  Map<String, List<CalendarEvent>> get eventsCache {
    if (_eventsCache is EqualUnmodifiableMapView) return _eventsCache;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_eventsCache);
  }

  final Map<String, int> _cacheTimestamps;
  @override
  @JsonKey()
  Map<String, int> get cacheTimestamps {
    if (_cacheTimestamps is EqualUnmodifiableMapView) return _cacheTimestamps;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_cacheTimestamps);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? error;
  @override
  @JsonKey()
  final bool isOffline;

  /// Create a copy of CalendarState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CalendarStateCopyWith<_CalendarState> get copyWith =>
      __$CalendarStateCopyWithImpl<_CalendarState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CalendarState &&
            (identical(other.currentView, currentView) ||
                other.currentView == currentView) &&
            (identical(other.currentMonth, currentMonth) ||
                other.currentMonth == currentMonth) &&
            (identical(other.currentWeekStart, currentWeekStart) ||
                other.currentWeekStart == currentWeekStart) &&
            (identical(other.currentDay, currentDay) ||
                other.currentDay == currentDay) &&
            const DeepCollectionEquality()
                .equals(other.eventsCache, _eventsCache) &&
            const DeepCollectionEquality()
                .equals(other.cacheTimestamps, _cacheTimestamps) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.isOffline, isOffline) ||
                other.isOffline == isOffline));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        currentView,
        currentMonth,
        currentWeekStart,
        currentDay,
        const DeepCollectionEquality().hash(_eventsCache),
        const DeepCollectionEquality().hash(_cacheTimestamps),
        isLoading,
        error,
        isOffline);
  }

  @override
  String toString() {
    return 'CalendarState(currentView: $currentView, currentMonth: $currentMonth, currentWeekStart: $currentWeekStart, currentDay: $currentDay, eventsCache: $eventsCache, cacheTimestamps: $cacheTimestamps, isLoading: $isLoading, error: $error, isOffline: $isOffline)';
  }
}

/// @nodoc
abstract mixin class _$CalendarStateCopyWith<$Res>
    implements $CalendarStateCopyWith<$Res> {
  factory _$CalendarStateCopyWith(
          _CalendarState value, $Res Function(_CalendarState) _then) =
      __$CalendarStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CalendarView currentView,
      DateTime? currentMonth,
      DateTime? currentWeekStart,
      DateTime? currentDay,
      Map<String, List<CalendarEvent>> eventsCache,
      Map<String, int> cacheTimestamps,
      bool isLoading,
      String? error,
      bool isOffline});
}

/// @nodoc
class __$CalendarStateCopyWithImpl<$Res>
    implements _$CalendarStateCopyWith<$Res> {
  __$CalendarStateCopyWithImpl(this._self, this._then);

  final _CalendarState _self;
  final $Res Function(_CalendarState) _then;

  /// Create a copy of CalendarState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentView = null,
    Object? currentMonth = freezed,
    Object? currentWeekStart = freezed,
    Object? currentDay = freezed,
    Object? eventsCache = null,
    Object? cacheTimestamps = null,
    Object? isLoading = null,
    Object? error = freezed,
    Object? isOffline = null,
  }) {
    return _then(_CalendarState(
      currentView: null == currentView
          ? _self.currentView
          : currentView // ignore: cast_nullable_to_non_nullable
              as CalendarView,
      currentMonth: freezed == currentMonth
          ? _self.currentMonth
          : currentMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentWeekStart: freezed == currentWeekStart
          ? _self.currentWeekStart
          : currentWeekStart // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentDay: freezed == currentDay
          ? _self.currentDay
          : currentDay // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      eventsCache: null == eventsCache
          ? _self._eventsCache
          : eventsCache // ignore: cast_nullable_to_non_nullable
              as Map<String, List<CalendarEvent>>,
      cacheTimestamps: null == cacheTimestamps
          ? _self._cacheTimestamps
          : cacheTimestamps // ignore: cast_nullable_to_non_nullable
              as Map<String, int>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      isOffline: null == isOffline
          ? _self.isOffline
          : isOffline // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$CalendarMonthResponse {
  bool get success;
  String get message;
  Map<String, dynamic>? get data;

  /// Create a copy of CalendarMonthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CalendarMonthResponseCopyWith<CalendarMonthResponse> get copyWith =>
      _$CalendarMonthResponseCopyWithImpl<CalendarMonthResponse>(
          this as CalendarMonthResponse, _$identity);

  /// Serializes this CalendarMonthResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CalendarMonthResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CalendarMonthResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CalendarMonthResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as CalendarMonthResponse;
    return 'CalendarMonthResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $CalendarMonthResponseCopyWith<$Res> {
  factory $CalendarMonthResponseCopyWith(CalendarMonthResponse value,
          $Res Function(CalendarMonthResponse) _then) =
      _$CalendarMonthResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class _$CalendarMonthResponseCopyWithImpl<$Res>
    implements $CalendarMonthResponseCopyWith<$Res> {
  _$CalendarMonthResponseCopyWithImpl(this._self, this._then);

  final CalendarMonthResponse _self;
  final $Res Function(CalendarMonthResponse) _then;

  /// Create a copy of CalendarMonthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(CalendarMonthResponse(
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

/// Adds pattern-matching-related methods to [CalendarMonthResponse].
extension CalendarMonthResponsePatterns on CalendarMonthResponse {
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
    TResult Function(_CalendarMonthResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CalendarMonthResponse() when $default != null:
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
    TResult Function(_CalendarMonthResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarMonthResponse():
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
    TResult? Function(_CalendarMonthResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CalendarMonthResponse() when $default != null:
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
      case _CalendarMonthResponse() when $default != null:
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
      case _CalendarMonthResponse():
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
      case _CalendarMonthResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CalendarMonthResponse implements CalendarMonthResponse {
  const _CalendarMonthResponse(
      {required this.success,
      required this.message,
      Map<String, dynamic>? data})
      : _data = data;
  factory _CalendarMonthResponse.fromJson(Map<String, dynamic> json) =>
      _$CalendarMonthResponseFromJson(json);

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

  /// Create a copy of CalendarMonthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CalendarMonthResponseCopyWith<_CalendarMonthResponse> get copyWith =>
      __$CalendarMonthResponseCopyWithImpl<_CalendarMonthResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CalendarMonthResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CalendarMonthResponse &&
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
    return 'CalendarMonthResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$CalendarMonthResponseCopyWith<$Res>
    implements $CalendarMonthResponseCopyWith<$Res> {
  factory _$CalendarMonthResponseCopyWith(_CalendarMonthResponse value,
          $Res Function(_CalendarMonthResponse) _then) =
      __$CalendarMonthResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, Map<String, dynamic>? data});
}

/// @nodoc
class __$CalendarMonthResponseCopyWithImpl<$Res>
    implements _$CalendarMonthResponseCopyWith<$Res> {
  __$CalendarMonthResponseCopyWithImpl(this._self, this._then);

  final _CalendarMonthResponse _self;
  final $Res Function(_CalendarMonthResponse) _then;

  /// Create a copy of CalendarMonthResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_CalendarMonthResponse(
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
mixin _$EventDetailData {
  CalendarEvent get event;
  String get dateStr;
  List<CalendarEvent> get allDayEvents;

  /// Create a copy of EventDetailData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EventDetailDataCopyWith<EventDetailData> get copyWith =>
      _$EventDetailDataCopyWithImpl<EventDetailData>(
          this as EventDetailData, _$identity);

  /// Serializes this EventDetailData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as EventDetailData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EventDetailData &&
            (identical(other.event, _this.event) ||
                other.event == _this.event) &&
            (identical(other.dateStr, _this.dateStr) ||
                other.dateStr == _this.dateStr) &&
            const DeepCollectionEquality()
                .equals(other.allDayEvents, _this.allDayEvents));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as EventDetailData;
    return Object.hash(runtimeType, _this.event, _this.dateStr,
        const DeepCollectionEquality().hash(_this.allDayEvents));
  }

  @override
  String toString() {
    final _this = this as EventDetailData;
    return 'EventDetailData(event: ${_this.event}, dateStr: ${_this.dateStr}, allDayEvents: ${_this.allDayEvents})';
  }
}

/// @nodoc
abstract mixin class $EventDetailDataCopyWith<$Res> {
  factory $EventDetailDataCopyWith(
          EventDetailData value, $Res Function(EventDetailData) _then) =
      _$EventDetailDataCopyWithImpl;
  @useResult
  $Res call(
      {CalendarEvent event, String dateStr, List<CalendarEvent> allDayEvents});
}

/// @nodoc
class _$EventDetailDataCopyWithImpl<$Res>
    implements $EventDetailDataCopyWith<$Res> {
  _$EventDetailDataCopyWithImpl(this._self, this._then);

  final EventDetailData _self;
  final $Res Function(EventDetailData) _then;

  /// Create a copy of EventDetailData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? event = null,
    Object? dateStr = null,
    Object? allDayEvents = null,
  }) {
    return _then(EventDetailData(
      event: null == event
          ? _self.event
          : event // ignore: cast_nullable_to_non_nullable
              as CalendarEvent,
      dateStr: null == dateStr
          ? _self.dateStr
          : dateStr // ignore: cast_nullable_to_non_nullable
              as String,
      allDayEvents: null == allDayEvents
          ? _self.allDayEvents
          : allDayEvents // ignore: cast_nullable_to_non_nullable
              as List<CalendarEvent>,
    ));
  }
}

/// Adds pattern-matching-related methods to [EventDetailData].
extension EventDetailDataPatterns on EventDetailData {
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
    TResult Function(_EventDetailData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EventDetailData() when $default != null:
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
    TResult Function(_EventDetailData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EventDetailData():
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
    TResult? Function(_EventDetailData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EventDetailData() when $default != null:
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
    TResult Function(CalendarEvent event, String dateStr,
            List<CalendarEvent> allDayEvents)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EventDetailData() when $default != null:
        return $default(_that.event, _that.dateStr, _that.allDayEvents);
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
    TResult Function(CalendarEvent event, String dateStr,
            List<CalendarEvent> allDayEvents)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EventDetailData():
        return $default(_that.event, _that.dateStr, _that.allDayEvents);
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
    TResult? Function(CalendarEvent event, String dateStr,
            List<CalendarEvent> allDayEvents)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EventDetailData() when $default != null:
        return $default(_that.event, _that.dateStr, _that.allDayEvents);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _EventDetailData implements EventDetailData {
  const _EventDetailData(
      {required this.event,
      required this.dateStr,
      required List<CalendarEvent> allDayEvents})
      : _allDayEvents = allDayEvents;
  factory _EventDetailData.fromJson(Map<String, dynamic> json) =>
      _$EventDetailDataFromJson(json);

  @override
  final CalendarEvent event;
  @override
  final String dateStr;
  final List<CalendarEvent> _allDayEvents;
  @override
  List<CalendarEvent> get allDayEvents {
    if (_allDayEvents is EqualUnmodifiableListView) return _allDayEvents;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allDayEvents);
  }

  /// Create a copy of EventDetailData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EventDetailDataCopyWith<_EventDetailData> get copyWith =>
      __$EventDetailDataCopyWithImpl<_EventDetailData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$EventDetailDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EventDetailData &&
            (identical(other.event, event) || other.event == event) &&
            (identical(other.dateStr, dateStr) || other.dateStr == dateStr) &&
            const DeepCollectionEquality()
                .equals(other.allDayEvents, _allDayEvents));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, event, dateStr,
        const DeepCollectionEquality().hash(_allDayEvents));
  }

  @override
  String toString() {
    return 'EventDetailData(event: $event, dateStr: $dateStr, allDayEvents: $allDayEvents)';
  }
}

/// @nodoc
abstract mixin class _$EventDetailDataCopyWith<$Res>
    implements $EventDetailDataCopyWith<$Res> {
  factory _$EventDetailDataCopyWith(
          _EventDetailData value, $Res Function(_EventDetailData) _then) =
      __$EventDetailDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CalendarEvent event, String dateStr, List<CalendarEvent> allDayEvents});
}

/// @nodoc
class __$EventDetailDataCopyWithImpl<$Res>
    implements _$EventDetailDataCopyWith<$Res> {
  __$EventDetailDataCopyWithImpl(this._self, this._then);

  final _EventDetailData _self;
  final $Res Function(_EventDetailData) _then;

  /// Create a copy of EventDetailData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? event = null,
    Object? dateStr = null,
    Object? allDayEvents = null,
  }) {
    return _then(_EventDetailData(
      event: null == event
          ? _self.event
          : event // ignore: cast_nullable_to_non_nullable
              as CalendarEvent,
      dateStr: null == dateStr
          ? _self.dateStr
          : dateStr // ignore: cast_nullable_to_non_nullable
              as String,
      allDayEvents: null == allDayEvents
          ? _self._allDayEvents
          : allDayEvents // ignore: cast_nullable_to_non_nullable
              as List<CalendarEvent>,
    ));
  }
}

// dart format on
