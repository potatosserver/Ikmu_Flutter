// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transport_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BusRoute {
  String get id;
  String get name;
  String? get shortName;
  String? get color;
  String? get direction;
  List<BusStop> get stops;
  String? get firstBus;
  String? get lastBus;
  int? get interval;

  /// Create a copy of BusRoute
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusRouteCopyWith<BusRoute> get copyWith =>
      _$BusRouteCopyWithImpl<BusRoute>(this as BusRoute, _$identity);

  /// Serializes this BusRoute to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusRoute;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusRoute &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.shortName, _this.shortName) ||
                other.shortName == _this.shortName) &&
            (identical(other.color, _this.color) ||
                other.color == _this.color) &&
            (identical(other.direction, _this.direction) ||
                other.direction == _this.direction) &&
            const DeepCollectionEquality().equals(other.stops, _this.stops) &&
            (identical(other.firstBus, _this.firstBus) ||
                other.firstBus == _this.firstBus) &&
            (identical(other.lastBus, _this.lastBus) ||
                other.lastBus == _this.lastBus) &&
            (identical(other.interval, _this.interval) ||
                other.interval == _this.interval));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusRoute;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.shortName,
        _this.color,
        _this.direction,
        const DeepCollectionEquality().hash(_this.stops),
        _this.firstBus,
        _this.lastBus,
        _this.interval);
  }

  @override
  String toString() {
    final _this = this as BusRoute;
    return 'BusRoute(id: ${_this.id}, name: ${_this.name}, shortName: ${_this.shortName}, color: ${_this.color}, direction: ${_this.direction}, stops: ${_this.stops}, firstBus: ${_this.firstBus}, lastBus: ${_this.lastBus}, interval: ${_this.interval})';
  }
}

/// @nodoc
abstract mixin class $BusRouteCopyWith<$Res> {
  factory $BusRouteCopyWith(BusRoute value, $Res Function(BusRoute) _then) =
      _$BusRouteCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String? shortName,
      String? color,
      String? direction,
      List<BusStop> stops,
      String? firstBus,
      String? lastBus,
      int? interval});
}

/// @nodoc
class _$BusRouteCopyWithImpl<$Res> implements $BusRouteCopyWith<$Res> {
  _$BusRouteCopyWithImpl(this._self, this._then);

  final BusRoute _self;
  final $Res Function(BusRoute) _then;

  /// Create a copy of BusRoute
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? shortName = freezed,
    Object? color = freezed,
    Object? direction = freezed,
    Object? stops = null,
    Object? firstBus = freezed,
    Object? lastBus = freezed,
    Object? interval = freezed,
  }) {
    return _then(BusRoute(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      shortName: freezed == shortName
          ? _self.shortName
          : shortName // ignore: cast_nullable_to_non_nullable
              as String?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: freezed == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String?,
      stops: null == stops
          ? _self.stops
          : stops // ignore: cast_nullable_to_non_nullable
              as List<BusStop>,
      firstBus: freezed == firstBus
          ? _self.firstBus
          : firstBus // ignore: cast_nullable_to_non_nullable
              as String?,
      lastBus: freezed == lastBus
          ? _self.lastBus
          : lastBus // ignore: cast_nullable_to_non_nullable
              as String?,
      interval: freezed == interval
          ? _self.interval
          : interval // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [BusRoute].
extension BusRoutePatterns on BusRoute {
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
    TResult Function(_BusRoute value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRoute() when $default != null:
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
    TResult Function(_BusRoute value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRoute():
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
    TResult? Function(_BusRoute value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRoute() when $default != null:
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
            String? shortName,
            String? color,
            String? direction,
            List<BusStop> stops,
            String? firstBus,
            String? lastBus,
            int? interval)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRoute() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.shortName,
            _that.color,
            _that.direction,
            _that.stops,
            _that.firstBus,
            _that.lastBus,
            _that.interval);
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
            String? shortName,
            String? color,
            String? direction,
            List<BusStop> stops,
            String? firstBus,
            String? lastBus,
            int? interval)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRoute():
        return $default(
            _that.id,
            _that.name,
            _that.shortName,
            _that.color,
            _that.direction,
            _that.stops,
            _that.firstBus,
            _that.lastBus,
            _that.interval);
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
            String? shortName,
            String? color,
            String? direction,
            List<BusStop> stops,
            String? firstBus,
            String? lastBus,
            int? interval)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRoute() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.shortName,
            _that.color,
            _that.direction,
            _that.stops,
            _that.firstBus,
            _that.lastBus,
            _that.interval);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusRoute implements BusRoute {
  const _BusRoute(
      {required this.id,
      required this.name,
      this.shortName,
      this.color,
      this.direction,
      List<BusStop> stops = const [],
      this.firstBus,
      this.lastBus,
      this.interval})
      : _stops = stops;
  factory _BusRoute.fromJson(Map<String, dynamic> json) =>
      _$BusRouteFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? shortName;
  @override
  final String? color;
  @override
  final String? direction;
  final List<BusStop> _stops;
  @override
  @JsonKey()
  List<BusStop> get stops {
    if (_stops is EqualUnmodifiableListView) return _stops;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_stops);
  }

  @override
  final String? firstBus;
  @override
  final String? lastBus;
  @override
  final int? interval;

  /// Create a copy of BusRoute
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusRouteCopyWith<_BusRoute> get copyWith =>
      __$BusRouteCopyWithImpl<_BusRoute>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusRouteToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusRoute &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.shortName, shortName) ||
                other.shortName == shortName) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            const DeepCollectionEquality().equals(other.stops, _stops) &&
            (identical(other.firstBus, firstBus) ||
                other.firstBus == firstBus) &&
            (identical(other.lastBus, lastBus) || other.lastBus == lastBus) &&
            (identical(other.interval, interval) ||
                other.interval == interval));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        name,
        shortName,
        color,
        direction,
        const DeepCollectionEquality().hash(_stops),
        firstBus,
        lastBus,
        interval);
  }

  @override
  String toString() {
    return 'BusRoute(id: $id, name: $name, shortName: $shortName, color: $color, direction: $direction, stops: $stops, firstBus: $firstBus, lastBus: $lastBus, interval: $interval)';
  }
}

/// @nodoc
abstract mixin class _$BusRouteCopyWith<$Res>
    implements $BusRouteCopyWith<$Res> {
  factory _$BusRouteCopyWith(_BusRoute value, $Res Function(_BusRoute) _then) =
      __$BusRouteCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String? shortName,
      String? color,
      String? direction,
      List<BusStop> stops,
      String? firstBus,
      String? lastBus,
      int? interval});
}

/// @nodoc
class __$BusRouteCopyWithImpl<$Res> implements _$BusRouteCopyWith<$Res> {
  __$BusRouteCopyWithImpl(this._self, this._then);

  final _BusRoute _self;
  final $Res Function(_BusRoute) _then;

  /// Create a copy of BusRoute
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? shortName = freezed,
    Object? color = freezed,
    Object? direction = freezed,
    Object? stops = null,
    Object? firstBus = freezed,
    Object? lastBus = freezed,
    Object? interval = freezed,
  }) {
    return _then(_BusRoute(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      shortName: freezed == shortName
          ? _self.shortName
          : shortName // ignore: cast_nullable_to_non_nullable
              as String?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: freezed == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String?,
      stops: null == stops
          ? _self._stops
          : stops // ignore: cast_nullable_to_non_nullable
              as List<BusStop>,
      firstBus: freezed == firstBus
          ? _self.firstBus
          : firstBus // ignore: cast_nullable_to_non_nullable
              as String?,
      lastBus: freezed == lastBus
          ? _self.lastBus
          : lastBus // ignore: cast_nullable_to_non_nullable
              as String?,
      interval: freezed == interval
          ? _self.interval
          : interval // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
mixin _$BusStop {
  String get id;
  String get name;
  int get sequence;
  double? get latitude;
  double? get longitude;
  bool get isMain;
  String? get address;

  /// Create a copy of BusStop
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusStopCopyWith<BusStop> get copyWith =>
      _$BusStopCopyWithImpl<BusStop>(this as BusStop, _$identity);

  /// Serializes this BusStop to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusStop;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusStop &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.isMain, _this.isMain) ||
                other.isMain == _this.isMain) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusStop;
    return Object.hash(runtimeType, _this.id, _this.name, _this.sequence,
        _this.latitude, _this.longitude, _this.isMain, _this.address);
  }

  @override
  String toString() {
    final _this = this as BusStop;
    return 'BusStop(id: ${_this.id}, name: ${_this.name}, sequence: ${_this.sequence}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, isMain: ${_this.isMain}, address: ${_this.address})';
  }
}

/// @nodoc
abstract mixin class $BusStopCopyWith<$Res> {
  factory $BusStopCopyWith(BusStop value, $Res Function(BusStop) _then) =
      _$BusStopCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      int sequence,
      double? latitude,
      double? longitude,
      bool isMain,
      String? address});
}

/// @nodoc
class _$BusStopCopyWithImpl<$Res> implements $BusStopCopyWith<$Res> {
  _$BusStopCopyWithImpl(this._self, this._then);

  final BusStop _self;
  final $Res Function(BusStop) _then;

  /// Create a copy of BusStop
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? sequence = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? isMain = null,
    Object? address = freezed,
  }) {
    return _then(BusStop(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      isMain: null == isMain
          ? _self.isMain
          : isMain // ignore: cast_nullable_to_non_nullable
              as bool,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [BusStop].
extension BusStopPatterns on BusStop {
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
    TResult Function(_BusStop value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusStop() when $default != null:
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
    TResult Function(_BusStop value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStop():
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
    TResult? Function(_BusStop value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStop() when $default != null:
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
    TResult Function(String id, String name, int sequence, double? latitude,
            double? longitude, bool isMain, String? address)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusStop() when $default != null:
        return $default(_that.id, _that.name, _that.sequence, _that.latitude,
            _that.longitude, _that.isMain, _that.address);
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
    TResult Function(String id, String name, int sequence, double? latitude,
            double? longitude, bool isMain, String? address)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStop():
        return $default(_that.id, _that.name, _that.sequence, _that.latitude,
            _that.longitude, _that.isMain, _that.address);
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
    TResult? Function(String id, String name, int sequence, double? latitude,
            double? longitude, bool isMain, String? address)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStop() when $default != null:
        return $default(_that.id, _that.name, _that.sequence, _that.latitude,
            _that.longitude, _that.isMain, _that.address);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusStop implements BusStop {
  const _BusStop(
      {required this.id,
      required this.name,
      required this.sequence,
      this.latitude,
      this.longitude,
      this.isMain = false,
      this.address});
  factory _BusStop.fromJson(Map<String, dynamic> json) =>
      _$BusStopFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final int sequence;
  @override
  final double? latitude;
  @override
  final double? longitude;
  @override
  @JsonKey()
  final bool isMain;
  @override
  final String? address;

  /// Create a copy of BusStop
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusStopCopyWith<_BusStop> get copyWith =>
      __$BusStopCopyWithImpl<_BusStop>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusStopToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusStop &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.isMain, isMain) || other.isMain == isMain) &&
            (identical(other.address, address) || other.address == address));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, name, sequence, latitude, longitude, isMain, address);
  }

  @override
  String toString() {
    return 'BusStop(id: $id, name: $name, sequence: $sequence, latitude: $latitude, longitude: $longitude, isMain: $isMain, address: $address)';
  }
}

/// @nodoc
abstract mixin class _$BusStopCopyWith<$Res> implements $BusStopCopyWith<$Res> {
  factory _$BusStopCopyWith(_BusStop value, $Res Function(_BusStop) _then) =
      __$BusStopCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      int sequence,
      double? latitude,
      double? longitude,
      bool isMain,
      String? address});
}

/// @nodoc
class __$BusStopCopyWithImpl<$Res> implements _$BusStopCopyWith<$Res> {
  __$BusStopCopyWithImpl(this._self, this._then);

  final _BusStop _self;
  final $Res Function(_BusStop) _then;

  /// Create a copy of BusStop
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? sequence = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? isMain = null,
    Object? address = freezed,
  }) {
    return _then(_BusStop(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      isMain: null == isMain
          ? _self.isMain
          : isMain // ignore: cast_nullable_to_non_nullable
              as bool,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$BusRealtime {
  String get routeId;
  String get stopId;
  String get stopName;
  int? get estimateTime;
  int? get distance;
  String? get busPlate;
  String? get direction;
  String? get updatedAt;
  bool get isArriving;

  /// Create a copy of BusRealtime
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusRealtimeCopyWith<BusRealtime> get copyWith =>
      _$BusRealtimeCopyWithImpl<BusRealtime>(this as BusRealtime, _$identity);

  /// Serializes this BusRealtime to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusRealtime;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusRealtime &&
            (identical(other.routeId, _this.routeId) ||
                other.routeId == _this.routeId) &&
            (identical(other.stopId, _this.stopId) ||
                other.stopId == _this.stopId) &&
            (identical(other.stopName, _this.stopName) ||
                other.stopName == _this.stopName) &&
            (identical(other.estimateTime, _this.estimateTime) ||
                other.estimateTime == _this.estimateTime) &&
            (identical(other.distance, _this.distance) ||
                other.distance == _this.distance) &&
            (identical(other.busPlate, _this.busPlate) ||
                other.busPlate == _this.busPlate) &&
            (identical(other.direction, _this.direction) ||
                other.direction == _this.direction) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.isArriving, _this.isArriving) ||
                other.isArriving == _this.isArriving));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusRealtime;
    return Object.hash(
        runtimeType,
        _this.routeId,
        _this.stopId,
        _this.stopName,
        _this.estimateTime,
        _this.distance,
        _this.busPlate,
        _this.direction,
        _this.updatedAt,
        _this.isArriving);
  }

  @override
  String toString() {
    final _this = this as BusRealtime;
    return 'BusRealtime(routeId: ${_this.routeId}, stopId: ${_this.stopId}, stopName: ${_this.stopName}, estimateTime: ${_this.estimateTime}, distance: ${_this.distance}, busPlate: ${_this.busPlate}, direction: ${_this.direction}, updatedAt: ${_this.updatedAt}, isArriving: ${_this.isArriving})';
  }
}

/// @nodoc
abstract mixin class $BusRealtimeCopyWith<$Res> {
  factory $BusRealtimeCopyWith(
          BusRealtime value, $Res Function(BusRealtime) _then) =
      _$BusRealtimeCopyWithImpl;
  @useResult
  $Res call(
      {String routeId,
      String stopId,
      String stopName,
      int? estimateTime,
      int? distance,
      String? busPlate,
      String? direction,
      String? updatedAt,
      bool isArriving});
}

/// @nodoc
class _$BusRealtimeCopyWithImpl<$Res> implements $BusRealtimeCopyWith<$Res> {
  _$BusRealtimeCopyWithImpl(this._self, this._then);

  final BusRealtime _self;
  final $Res Function(BusRealtime) _then;

  /// Create a copy of BusRealtime
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? routeId = null,
    Object? stopId = null,
    Object? stopName = null,
    Object? estimateTime = freezed,
    Object? distance = freezed,
    Object? busPlate = freezed,
    Object? direction = freezed,
    Object? updatedAt = freezed,
    Object? isArriving = null,
  }) {
    return _then(BusRealtime(
      routeId: null == routeId
          ? _self.routeId
          : routeId // ignore: cast_nullable_to_non_nullable
              as String,
      stopId: null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as String,
      stopName: null == stopName
          ? _self.stopName
          : stopName // ignore: cast_nullable_to_non_nullable
              as String,
      estimateTime: freezed == estimateTime
          ? _self.estimateTime
          : estimateTime // ignore: cast_nullable_to_non_nullable
              as int?,
      distance: freezed == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as int?,
      busPlate: freezed == busPlate
          ? _self.busPlate
          : busPlate // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: freezed == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      isArriving: null == isArriving
          ? _self.isArriving
          : isArriving // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [BusRealtime].
extension BusRealtimePatterns on BusRealtime {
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
    TResult Function(_BusRealtime value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRealtime() when $default != null:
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
    TResult Function(_BusRealtime value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtime():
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
    TResult? Function(_BusRealtime value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtime() when $default != null:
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
            String routeId,
            String stopId,
            String stopName,
            int? estimateTime,
            int? distance,
            String? busPlate,
            String? direction,
            String? updatedAt,
            bool isArriving)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRealtime() when $default != null:
        return $default(
            _that.routeId,
            _that.stopId,
            _that.stopName,
            _that.estimateTime,
            _that.distance,
            _that.busPlate,
            _that.direction,
            _that.updatedAt,
            _that.isArriving);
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
            String routeId,
            String stopId,
            String stopName,
            int? estimateTime,
            int? distance,
            String? busPlate,
            String? direction,
            String? updatedAt,
            bool isArriving)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtime():
        return $default(
            _that.routeId,
            _that.stopId,
            _that.stopName,
            _that.estimateTime,
            _that.distance,
            _that.busPlate,
            _that.direction,
            _that.updatedAt,
            _that.isArriving);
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
            String routeId,
            String stopId,
            String stopName,
            int? estimateTime,
            int? distance,
            String? busPlate,
            String? direction,
            String? updatedAt,
            bool isArriving)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtime() when $default != null:
        return $default(
            _that.routeId,
            _that.stopId,
            _that.stopName,
            _that.estimateTime,
            _that.distance,
            _that.busPlate,
            _that.direction,
            _that.updatedAt,
            _that.isArriving);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusRealtime implements BusRealtime {
  const _BusRealtime(
      {required this.routeId,
      required this.stopId,
      required this.stopName,
      this.estimateTime,
      this.distance,
      this.busPlate,
      this.direction,
      this.updatedAt,
      this.isArriving = false});
  factory _BusRealtime.fromJson(Map<String, dynamic> json) =>
      _$BusRealtimeFromJson(json);

  @override
  final String routeId;
  @override
  final String stopId;
  @override
  final String stopName;
  @override
  final int? estimateTime;
  @override
  final int? distance;
  @override
  final String? busPlate;
  @override
  final String? direction;
  @override
  final String? updatedAt;
  @override
  @JsonKey()
  final bool isArriving;

  /// Create a copy of BusRealtime
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusRealtimeCopyWith<_BusRealtime> get copyWith =>
      __$BusRealtimeCopyWithImpl<_BusRealtime>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusRealtimeToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusRealtime &&
            (identical(other.routeId, routeId) || other.routeId == routeId) &&
            (identical(other.stopId, stopId) || other.stopId == stopId) &&
            (identical(other.stopName, stopName) ||
                other.stopName == stopName) &&
            (identical(other.estimateTime, estimateTime) ||
                other.estimateTime == estimateTime) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.busPlate, busPlate) ||
                other.busPlate == busPlate) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isArriving, isArriving) ||
                other.isArriving == isArriving));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, routeId, stopId, stopName, estimateTime,
        distance, busPlate, direction, updatedAt, isArriving);
  }

  @override
  String toString() {
    return 'BusRealtime(routeId: $routeId, stopId: $stopId, stopName: $stopName, estimateTime: $estimateTime, distance: $distance, busPlate: $busPlate, direction: $direction, updatedAt: $updatedAt, isArriving: $isArriving)';
  }
}

/// @nodoc
abstract mixin class _$BusRealtimeCopyWith<$Res>
    implements $BusRealtimeCopyWith<$Res> {
  factory _$BusRealtimeCopyWith(
          _BusRealtime value, $Res Function(_BusRealtime) _then) =
      __$BusRealtimeCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String routeId,
      String stopId,
      String stopName,
      int? estimateTime,
      int? distance,
      String? busPlate,
      String? direction,
      String? updatedAt,
      bool isArriving});
}

/// @nodoc
class __$BusRealtimeCopyWithImpl<$Res> implements _$BusRealtimeCopyWith<$Res> {
  __$BusRealtimeCopyWithImpl(this._self, this._then);

  final _BusRealtime _self;
  final $Res Function(_BusRealtime) _then;

  /// Create a copy of BusRealtime
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? routeId = null,
    Object? stopId = null,
    Object? stopName = null,
    Object? estimateTime = freezed,
    Object? distance = freezed,
    Object? busPlate = freezed,
    Object? direction = freezed,
    Object? updatedAt = freezed,
    Object? isArriving = null,
  }) {
    return _then(_BusRealtime(
      routeId: null == routeId
          ? _self.routeId
          : routeId // ignore: cast_nullable_to_non_nullable
              as String,
      stopId: null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as String,
      stopName: null == stopName
          ? _self.stopName
          : stopName // ignore: cast_nullable_to_non_nullable
              as String,
      estimateTime: freezed == estimateTime
          ? _self.estimateTime
          : estimateTime // ignore: cast_nullable_to_non_nullable
              as int?,
      distance: freezed == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as int?,
      busPlate: freezed == busPlate
          ? _self.busPlate
          : busPlate // ignore: cast_nullable_to_non_nullable
              as String?,
      direction: freezed == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      isArriving: null == isArriving
          ? _self.isArriving
          : isArriving // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$BusRouteResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of BusRouteResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusRouteResponseCopyWith<BusRouteResponse> get copyWith =>
      _$BusRouteResponseCopyWithImpl<BusRouteResponse>(
          this as BusRouteResponse, _$identity);

  /// Serializes this BusRouteResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusRouteResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusRouteResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusRouteResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as BusRouteResponse;
    return 'BusRouteResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $BusRouteResponseCopyWith<$Res> {
  factory $BusRouteResponseCopyWith(
          BusRouteResponse value, $Res Function(BusRouteResponse) _then) =
      _$BusRouteResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$BusRouteResponseCopyWithImpl<$Res>
    implements $BusRouteResponseCopyWith<$Res> {
  _$BusRouteResponseCopyWithImpl(this._self, this._then);

  final BusRouteResponse _self;
  final $Res Function(BusRouteResponse) _then;

  /// Create a copy of BusRouteResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(BusRouteResponse(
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

/// Adds pattern-matching-related methods to [BusRouteResponse].
extension BusRouteResponsePatterns on BusRouteResponse {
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
    TResult Function(_BusRouteResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRouteResponse() when $default != null:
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
    TResult Function(_BusRouteResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRouteResponse():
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
    TResult? Function(_BusRouteResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRouteResponse() when $default != null:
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
      case _BusRouteResponse() when $default != null:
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
      case _BusRouteResponse():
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
      case _BusRouteResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusRouteResponse implements BusRouteResponse {
  const _BusRouteResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _BusRouteResponse.fromJson(Map<String, dynamic> json) =>
      _$BusRouteResponseFromJson(json);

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

  /// Create a copy of BusRouteResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusRouteResponseCopyWith<_BusRouteResponse> get copyWith =>
      __$BusRouteResponseCopyWithImpl<_BusRouteResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusRouteResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusRouteResponse &&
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
    return 'BusRouteResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$BusRouteResponseCopyWith<$Res>
    implements $BusRouteResponseCopyWith<$Res> {
  factory _$BusRouteResponseCopyWith(
          _BusRouteResponse value, $Res Function(_BusRouteResponse) _then) =
      __$BusRouteResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$BusRouteResponseCopyWithImpl<$Res>
    implements _$BusRouteResponseCopyWith<$Res> {
  __$BusRouteResponseCopyWithImpl(this._self, this._then);

  final _BusRouteResponse _self;
  final $Res Function(_BusRouteResponse) _then;

  /// Create a copy of BusRouteResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_BusRouteResponse(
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
mixin _$BusRealtimeResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of BusRealtimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusRealtimeResponseCopyWith<BusRealtimeResponse> get copyWith =>
      _$BusRealtimeResponseCopyWithImpl<BusRealtimeResponse>(
          this as BusRealtimeResponse, _$identity);

  /// Serializes this BusRealtimeResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusRealtimeResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusRealtimeResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusRealtimeResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as BusRealtimeResponse;
    return 'BusRealtimeResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $BusRealtimeResponseCopyWith<$Res> {
  factory $BusRealtimeResponseCopyWith(
          BusRealtimeResponse value, $Res Function(BusRealtimeResponse) _then) =
      _$BusRealtimeResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$BusRealtimeResponseCopyWithImpl<$Res>
    implements $BusRealtimeResponseCopyWith<$Res> {
  _$BusRealtimeResponseCopyWithImpl(this._self, this._then);

  final BusRealtimeResponse _self;
  final $Res Function(BusRealtimeResponse) _then;

  /// Create a copy of BusRealtimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(BusRealtimeResponse(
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

/// Adds pattern-matching-related methods to [BusRealtimeResponse].
extension BusRealtimeResponsePatterns on BusRealtimeResponse {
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
    TResult Function(_BusRealtimeResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusRealtimeResponse() when $default != null:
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
    TResult Function(_BusRealtimeResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtimeResponse():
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
    TResult? Function(_BusRealtimeResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusRealtimeResponse() when $default != null:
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
      case _BusRealtimeResponse() when $default != null:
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
      case _BusRealtimeResponse():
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
      case _BusRealtimeResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusRealtimeResponse implements BusRealtimeResponse {
  const _BusRealtimeResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _BusRealtimeResponse.fromJson(Map<String, dynamic> json) =>
      _$BusRealtimeResponseFromJson(json);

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

  /// Create a copy of BusRealtimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusRealtimeResponseCopyWith<_BusRealtimeResponse> get copyWith =>
      __$BusRealtimeResponseCopyWithImpl<_BusRealtimeResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusRealtimeResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusRealtimeResponse &&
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
    return 'BusRealtimeResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$BusRealtimeResponseCopyWith<$Res>
    implements $BusRealtimeResponseCopyWith<$Res> {
  factory _$BusRealtimeResponseCopyWith(_BusRealtimeResponse value,
          $Res Function(_BusRealtimeResponse) _then) =
      __$BusRealtimeResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$BusRealtimeResponseCopyWithImpl<$Res>
    implements _$BusRealtimeResponseCopyWith<$Res> {
  __$BusRealtimeResponseCopyWithImpl(this._self, this._then);

  final _BusRealtimeResponse _self;
  final $Res Function(_BusRealtimeResponse) _then;

  /// Create a copy of BusRealtimeResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_BusRealtimeResponse(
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
mixin _$BusStopResponse {
  bool get success;
  String get message;
  List<BusStop> get stops;

  /// Create a copy of BusStopResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusStopResponseCopyWith<BusStopResponse> get copyWith =>
      _$BusStopResponseCopyWithImpl<BusStopResponse>(
          this as BusStopResponse, _$identity);

  /// Serializes this BusStopResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BusStopResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusStopResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.stops, _this.stops));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BusStopResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.stops));
  }

  @override
  String toString() {
    final _this = this as BusStopResponse;
    return 'BusStopResponse(success: ${_this.success}, message: ${_this.message}, stops: ${_this.stops})';
  }
}

/// @nodoc
abstract mixin class $BusStopResponseCopyWith<$Res> {
  factory $BusStopResponseCopyWith(
          BusStopResponse value, $Res Function(BusStopResponse) _then) =
      _$BusStopResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<BusStop> stops});
}

/// @nodoc
class _$BusStopResponseCopyWithImpl<$Res>
    implements $BusStopResponseCopyWith<$Res> {
  _$BusStopResponseCopyWithImpl(this._self, this._then);

  final BusStopResponse _self;
  final $Res Function(BusStopResponse) _then;

  /// Create a copy of BusStopResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? stops = null,
  }) {
    return _then(BusStopResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      stops: null == stops
          ? _self.stops
          : stops // ignore: cast_nullable_to_non_nullable
              as List<BusStop>,
    ));
  }
}

/// Adds pattern-matching-related methods to [BusStopResponse].
extension BusStopResponsePatterns on BusStopResponse {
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
    TResult Function(_BusStopResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse() when $default != null:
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
    TResult Function(_BusStopResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse():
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
    TResult? Function(_BusStopResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse() when $default != null:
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
    TResult Function(bool success, String message, List<BusStop> stops)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse() when $default != null:
        return $default(_that.success, _that.message, _that.stops);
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
    TResult Function(bool success, String message, List<BusStop> stops)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse():
        return $default(_that.success, _that.message, _that.stops);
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
    TResult? Function(bool success, String message, List<BusStop> stops)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusStopResponse() when $default != null:
        return $default(_that.success, _that.message, _that.stops);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusStopResponse implements BusStopResponse {
  const _BusStopResponse(
      {required this.success,
      required this.message,
      List<BusStop> stops = const []})
      : _stops = stops;
  factory _BusStopResponse.fromJson(Map<String, dynamic> json) =>
      _$BusStopResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  final List<BusStop> _stops;
  @override
  @JsonKey()
  List<BusStop> get stops {
    if (_stops is EqualUnmodifiableListView) return _stops;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_stops);
  }

  /// Create a copy of BusStopResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusStopResponseCopyWith<_BusStopResponse> get copyWith =>
      __$BusStopResponseCopyWithImpl<_BusStopResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusStopResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusStopResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.stops, _stops));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, success, message,
        const DeepCollectionEquality().hash(_stops));
  }

  @override
  String toString() {
    return 'BusStopResponse(success: $success, message: $message, stops: $stops)';
  }
}

/// @nodoc
abstract mixin class _$BusStopResponseCopyWith<$Res>
    implements $BusStopResponseCopyWith<$Res> {
  factory _$BusStopResponseCopyWith(
          _BusStopResponse value, $Res Function(_BusStopResponse) _then) =
      __$BusStopResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<BusStop> stops});
}

/// @nodoc
class __$BusStopResponseCopyWithImpl<$Res>
    implements _$BusStopResponseCopyWith<$Res> {
  __$BusStopResponseCopyWithImpl(this._self, this._then);

  final _BusStopResponse _self;
  final $Res Function(_BusStopResponse) _then;

  /// Create a copy of BusStopResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? stops = null,
  }) {
    return _then(_BusStopResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      stops: null == stops
          ? _self._stops
          : stops // ignore: cast_nullable_to_non_nullable
              as List<BusStop>,
    ));
  }
}

/// @nodoc
mixin _$BikeStation {
  String get id;
  String get name;
  double get latitude;
  double get longitude;
  int get totalDocks;
  int get availableBikes;
  int get availableDocks;
  String? get address;
  String? get status;
  String? get updatedAt;
  String? get area;
  String? get stationNo;
  String? get sna;
  String? get ar;
  String? get act;
  String? get mday;
  String? get sarea;
  int? get tot;
  int? get sbi;
  int? get bemp;
  int? get yb2;
  int? get eyb;

  /// Create a copy of BikeStation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BikeStationCopyWith<BikeStation> get copyWith =>
      _$BikeStationCopyWithImpl<BikeStation>(this as BikeStation, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as BikeStation;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BikeStation &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.totalDocks, _this.totalDocks) ||
                other.totalDocks == _this.totalDocks) &&
            (identical(other.availableBikes, _this.availableBikes) ||
                other.availableBikes == _this.availableBikes) &&
            (identical(other.availableDocks, _this.availableDocks) ||
                other.availableDocks == _this.availableDocks) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.area, _this.area) || other.area == _this.area) &&
            (identical(other.stationNo, _this.stationNo) ||
                other.stationNo == _this.stationNo) &&
            (identical(other.sna, _this.sna) || other.sna == _this.sna) &&
            (identical(other.ar, _this.ar) || other.ar == _this.ar) &&
            (identical(other.act, _this.act) || other.act == _this.act) &&
            (identical(other.mday, _this.mday) || other.mday == _this.mday) &&
            (identical(other.sarea, _this.sarea) ||
                other.sarea == _this.sarea) &&
            (identical(other.tot, _this.tot) || other.tot == _this.tot) &&
            (identical(other.sbi, _this.sbi) || other.sbi == _this.sbi) &&
            (identical(other.bemp, _this.bemp) || other.bemp == _this.bemp) &&
            (identical(other.yb2, _this.yb2) || other.yb2 == _this.yb2) &&
            (identical(other.eyb, _this.eyb) || other.eyb == _this.eyb));
  }

  @override
  int get hashCode {
    final _this = this as BikeStation;
    return Object.hashAll([
      runtimeType,
      _this.id,
      _this.name,
      _this.latitude,
      _this.longitude,
      _this.totalDocks,
      _this.availableBikes,
      _this.availableDocks,
      _this.address,
      _this.status,
      _this.updatedAt,
      _this.area,
      _this.stationNo,
      _this.sna,
      _this.ar,
      _this.act,
      _this.mday,
      _this.sarea,
      _this.tot,
      _this.sbi,
      _this.bemp,
      _this.yb2,
      _this.eyb
    ]);
  }

  @override
  String toString() {
    final _this = this as BikeStation;
    return 'BikeStation(id: ${_this.id}, name: ${_this.name}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, totalDocks: ${_this.totalDocks}, availableBikes: ${_this.availableBikes}, availableDocks: ${_this.availableDocks}, address: ${_this.address}, status: ${_this.status}, updatedAt: ${_this.updatedAt}, area: ${_this.area}, stationNo: ${_this.stationNo}, sna: ${_this.sna}, ar: ${_this.ar}, act: ${_this.act}, mday: ${_this.mday}, sarea: ${_this.sarea}, tot: ${_this.tot}, sbi: ${_this.sbi}, bemp: ${_this.bemp}, yb2: ${_this.yb2}, eyb: ${_this.eyb})';
  }
}

/// @nodoc
abstract mixin class $BikeStationCopyWith<$Res> {
  factory $BikeStationCopyWith(
          BikeStation value, $Res Function(BikeStation) _then) =
      _$BikeStationCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      double latitude,
      double longitude,
      int totalDocks,
      int availableBikes,
      int availableDocks,
      String? address,
      String? status,
      String? updatedAt,
      String? area,
      String? stationNo,
      String? sna,
      String? ar,
      String? act,
      String? mday,
      String? sarea,
      int? tot,
      int? sbi,
      int? bemp,
      int? yb2,
      int? eyb});
}

/// @nodoc
class _$BikeStationCopyWithImpl<$Res> implements $BikeStationCopyWith<$Res> {
  _$BikeStationCopyWithImpl(this._self, this._then);

  final BikeStation _self;
  final $Res Function(BikeStation) _then;

  /// Create a copy of BikeStation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? totalDocks = null,
    Object? availableBikes = null,
    Object? availableDocks = null,
    Object? address = freezed,
    Object? status = freezed,
    Object? updatedAt = freezed,
    Object? area = freezed,
    Object? stationNo = freezed,
    Object? sna = freezed,
    Object? ar = freezed,
    Object? act = freezed,
    Object? mday = freezed,
    Object? sarea = freezed,
    Object? tot = freezed,
    Object? sbi = freezed,
    Object? bemp = freezed,
    Object? yb2 = freezed,
    Object? eyb = freezed,
  }) {
    return _then(BikeStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      totalDocks: null == totalDocks
          ? _self.totalDocks
          : totalDocks // ignore: cast_nullable_to_non_nullable
              as int,
      availableBikes: null == availableBikes
          ? _self.availableBikes
          : availableBikes // ignore: cast_nullable_to_non_nullable
              as int,
      availableDocks: null == availableDocks
          ? _self.availableDocks
          : availableDocks // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      area: freezed == area
          ? _self.area
          : area // ignore: cast_nullable_to_non_nullable
              as String?,
      stationNo: freezed == stationNo
          ? _self.stationNo
          : stationNo // ignore: cast_nullable_to_non_nullable
              as String?,
      sna: freezed == sna
          ? _self.sna
          : sna // ignore: cast_nullable_to_non_nullable
              as String?,
      ar: freezed == ar
          ? _self.ar
          : ar // ignore: cast_nullable_to_non_nullable
              as String?,
      act: freezed == act
          ? _self.act
          : act // ignore: cast_nullable_to_non_nullable
              as String?,
      mday: freezed == mday
          ? _self.mday
          : mday // ignore: cast_nullable_to_non_nullable
              as String?,
      sarea: freezed == sarea
          ? _self.sarea
          : sarea // ignore: cast_nullable_to_non_nullable
              as String?,
      tot: freezed == tot
          ? _self.tot
          : tot // ignore: cast_nullable_to_non_nullable
              as int?,
      sbi: freezed == sbi
          ? _self.sbi
          : sbi // ignore: cast_nullable_to_non_nullable
              as int?,
      bemp: freezed == bemp
          ? _self.bemp
          : bemp // ignore: cast_nullable_to_non_nullable
              as int?,
      yb2: freezed == yb2
          ? _self.yb2
          : yb2 // ignore: cast_nullable_to_non_nullable
              as int?,
      eyb: freezed == eyb
          ? _self.eyb
          : eyb // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [BikeStation].
extension BikeStationPatterns on BikeStation {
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
    TResult Function(_BikeStation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BikeStation() when $default != null:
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
    TResult Function(_BikeStation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStation():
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
    TResult? Function(_BikeStation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStation() when $default != null:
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
            double latitude,
            double longitude,
            int totalDocks,
            int availableBikes,
            int availableDocks,
            String? address,
            String? status,
            String? updatedAt,
            String? area,
            String? stationNo,
            String? sna,
            String? ar,
            String? act,
            String? mday,
            String? sarea,
            int? tot,
            int? sbi,
            int? bemp,
            int? yb2,
            int? eyb)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BikeStation() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.latitude,
            _that.longitude,
            _that.totalDocks,
            _that.availableBikes,
            _that.availableDocks,
            _that.address,
            _that.status,
            _that.updatedAt,
            _that.area,
            _that.stationNo,
            _that.sna,
            _that.ar,
            _that.act,
            _that.mday,
            _that.sarea,
            _that.tot,
            _that.sbi,
            _that.bemp,
            _that.yb2,
            _that.eyb);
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
            double latitude,
            double longitude,
            int totalDocks,
            int availableBikes,
            int availableDocks,
            String? address,
            String? status,
            String? updatedAt,
            String? area,
            String? stationNo,
            String? sna,
            String? ar,
            String? act,
            String? mday,
            String? sarea,
            int? tot,
            int? sbi,
            int? bemp,
            int? yb2,
            int? eyb)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStation():
        return $default(
            _that.id,
            _that.name,
            _that.latitude,
            _that.longitude,
            _that.totalDocks,
            _that.availableBikes,
            _that.availableDocks,
            _that.address,
            _that.status,
            _that.updatedAt,
            _that.area,
            _that.stationNo,
            _that.sna,
            _that.ar,
            _that.act,
            _that.mday,
            _that.sarea,
            _that.tot,
            _that.sbi,
            _that.bemp,
            _that.yb2,
            _that.eyb);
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
            double latitude,
            double longitude,
            int totalDocks,
            int availableBikes,
            int availableDocks,
            String? address,
            String? status,
            String? updatedAt,
            String? area,
            String? stationNo,
            String? sna,
            String? ar,
            String? act,
            String? mday,
            String? sarea,
            int? tot,
            int? sbi,
            int? bemp,
            int? yb2,
            int? eyb)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStation() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.latitude,
            _that.longitude,
            _that.totalDocks,
            _that.availableBikes,
            _that.availableDocks,
            _that.address,
            _that.status,
            _that.updatedAt,
            _that.area,
            _that.stationNo,
            _that.sna,
            _that.ar,
            _that.act,
            _that.mday,
            _that.sarea,
            _that.tot,
            _that.sbi,
            _that.bemp,
            _that.yb2,
            _that.eyb);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _BikeStation implements BikeStation {
  const _BikeStation(
      {required this.id,
      required this.name,
      required this.latitude,
      required this.longitude,
      required this.totalDocks,
      required this.availableBikes,
      required this.availableDocks,
      this.address,
      this.status,
      this.updatedAt,
      this.area,
      this.stationNo,
      this.sna,
      this.ar,
      this.act,
      this.mday,
      this.sarea,
      this.tot,
      this.sbi,
      this.bemp,
      this.yb2,
      this.eyb});

  @override
  final String id;
  @override
  final String name;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final int totalDocks;
  @override
  final int availableBikes;
  @override
  final int availableDocks;
  @override
  final String? address;
  @override
  final String? status;
  @override
  final String? updatedAt;
  @override
  final String? area;
  @override
  final String? stationNo;
  @override
  final String? sna;
  @override
  final String? ar;
  @override
  final String? act;
  @override
  final String? mday;
  @override
  final String? sarea;
  @override
  final int? tot;
  @override
  final int? sbi;
  @override
  final int? bemp;
  @override
  final int? yb2;
  @override
  final int? eyb;

  /// Create a copy of BikeStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BikeStationCopyWith<_BikeStation> get copyWith =>
      __$BikeStationCopyWithImpl<_BikeStation>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BikeStation &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.totalDocks, totalDocks) ||
                other.totalDocks == totalDocks) &&
            (identical(other.availableBikes, availableBikes) ||
                other.availableBikes == availableBikes) &&
            (identical(other.availableDocks, availableDocks) ||
                other.availableDocks == availableDocks) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.area, area) || other.area == area) &&
            (identical(other.stationNo, stationNo) ||
                other.stationNo == stationNo) &&
            (identical(other.sna, sna) || other.sna == sna) &&
            (identical(other.ar, ar) || other.ar == ar) &&
            (identical(other.act, act) || other.act == act) &&
            (identical(other.mday, mday) || other.mday == mday) &&
            (identical(other.sarea, sarea) || other.sarea == sarea) &&
            (identical(other.tot, tot) || other.tot == tot) &&
            (identical(other.sbi, sbi) || other.sbi == sbi) &&
            (identical(other.bemp, bemp) || other.bemp == bemp) &&
            (identical(other.yb2, yb2) || other.yb2 == yb2) &&
            (identical(other.eyb, eyb) || other.eyb == eyb));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      id,
      name,
      latitude,
      longitude,
      totalDocks,
      availableBikes,
      availableDocks,
      address,
      status,
      updatedAt,
      area,
      stationNo,
      sna,
      ar,
      act,
      mday,
      sarea,
      tot,
      sbi,
      bemp,
      yb2,
      eyb
    ]);
  }

  @override
  String toString() {
    return 'BikeStation(id: $id, name: $name, latitude: $latitude, longitude: $longitude, totalDocks: $totalDocks, availableBikes: $availableBikes, availableDocks: $availableDocks, address: $address, status: $status, updatedAt: $updatedAt, area: $area, stationNo: $stationNo, sna: $sna, ar: $ar, act: $act, mday: $mday, sarea: $sarea, tot: $tot, sbi: $sbi, bemp: $bemp, yb2: $yb2, eyb: $eyb)';
  }
}

/// @nodoc
abstract mixin class _$BikeStationCopyWith<$Res>
    implements $BikeStationCopyWith<$Res> {
  factory _$BikeStationCopyWith(
          _BikeStation value, $Res Function(_BikeStation) _then) =
      __$BikeStationCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      double latitude,
      double longitude,
      int totalDocks,
      int availableBikes,
      int availableDocks,
      String? address,
      String? status,
      String? updatedAt,
      String? area,
      String? stationNo,
      String? sna,
      String? ar,
      String? act,
      String? mday,
      String? sarea,
      int? tot,
      int? sbi,
      int? bemp,
      int? yb2,
      int? eyb});
}

/// @nodoc
class __$BikeStationCopyWithImpl<$Res> implements _$BikeStationCopyWith<$Res> {
  __$BikeStationCopyWithImpl(this._self, this._then);

  final _BikeStation _self;
  final $Res Function(_BikeStation) _then;

  /// Create a copy of BikeStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? totalDocks = null,
    Object? availableBikes = null,
    Object? availableDocks = null,
    Object? address = freezed,
    Object? status = freezed,
    Object? updatedAt = freezed,
    Object? area = freezed,
    Object? stationNo = freezed,
    Object? sna = freezed,
    Object? ar = freezed,
    Object? act = freezed,
    Object? mday = freezed,
    Object? sarea = freezed,
    Object? tot = freezed,
    Object? sbi = freezed,
    Object? bemp = freezed,
    Object? yb2 = freezed,
    Object? eyb = freezed,
  }) {
    return _then(_BikeStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      totalDocks: null == totalDocks
          ? _self.totalDocks
          : totalDocks // ignore: cast_nullable_to_non_nullable
              as int,
      availableBikes: null == availableBikes
          ? _self.availableBikes
          : availableBikes // ignore: cast_nullable_to_non_nullable
              as int,
      availableDocks: null == availableDocks
          ? _self.availableDocks
          : availableDocks // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      area: freezed == area
          ? _self.area
          : area // ignore: cast_nullable_to_non_nullable
              as String?,
      stationNo: freezed == stationNo
          ? _self.stationNo
          : stationNo // ignore: cast_nullable_to_non_nullable
              as String?,
      sna: freezed == sna
          ? _self.sna
          : sna // ignore: cast_nullable_to_non_nullable
              as String?,
      ar: freezed == ar
          ? _self.ar
          : ar // ignore: cast_nullable_to_non_nullable
              as String?,
      act: freezed == act
          ? _self.act
          : act // ignore: cast_nullable_to_non_nullable
              as String?,
      mday: freezed == mday
          ? _self.mday
          : mday // ignore: cast_nullable_to_non_nullable
              as String?,
      sarea: freezed == sarea
          ? _self.sarea
          : sarea // ignore: cast_nullable_to_non_nullable
              as String?,
      tot: freezed == tot
          ? _self.tot
          : tot // ignore: cast_nullable_to_non_nullable
              as int?,
      sbi: freezed == sbi
          ? _self.sbi
          : sbi // ignore: cast_nullable_to_non_nullable
              as int?,
      bemp: freezed == bemp
          ? _self.bemp
          : bemp // ignore: cast_nullable_to_non_nullable
              as int?,
      yb2: freezed == yb2
          ? _self.yb2
          : yb2 // ignore: cast_nullable_to_non_nullable
              as int?,
      eyb: freezed == eyb
          ? _self.eyb
          : eyb // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
mixin _$BikeStationResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of BikeStationResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BikeStationResponseCopyWith<BikeStationResponse> get copyWith =>
      _$BikeStationResponseCopyWithImpl<BikeStationResponse>(
          this as BikeStationResponse, _$identity);

  /// Serializes this BikeStationResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BikeStationResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BikeStationResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BikeStationResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as BikeStationResponse;
    return 'BikeStationResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $BikeStationResponseCopyWith<$Res> {
  factory $BikeStationResponseCopyWith(
          BikeStationResponse value, $Res Function(BikeStationResponse) _then) =
      _$BikeStationResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$BikeStationResponseCopyWithImpl<$Res>
    implements $BikeStationResponseCopyWith<$Res> {
  _$BikeStationResponseCopyWithImpl(this._self, this._then);

  final BikeStationResponse _self;
  final $Res Function(BikeStationResponse) _then;

  /// Create a copy of BikeStationResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(BikeStationResponse(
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

/// Adds pattern-matching-related methods to [BikeStationResponse].
extension BikeStationResponsePatterns on BikeStationResponse {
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
    TResult Function(_BikeStationResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BikeStationResponse() when $default != null:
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
    TResult Function(_BikeStationResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStationResponse():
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
    TResult? Function(_BikeStationResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BikeStationResponse() when $default != null:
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
      case _BikeStationResponse() when $default != null:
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
      case _BikeStationResponse():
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
      case _BikeStationResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BikeStationResponse implements BikeStationResponse {
  const _BikeStationResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _BikeStationResponse.fromJson(Map<String, dynamic> json) =>
      _$BikeStationResponseFromJson(json);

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

  /// Create a copy of BikeStationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BikeStationResponseCopyWith<_BikeStationResponse> get copyWith =>
      __$BikeStationResponseCopyWithImpl<_BikeStationResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BikeStationResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BikeStationResponse &&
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
    return 'BikeStationResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$BikeStationResponseCopyWith<$Res>
    implements $BikeStationResponseCopyWith<$Res> {
  factory _$BikeStationResponseCopyWith(_BikeStationResponse value,
          $Res Function(_BikeStationResponse) _then) =
      __$BikeStationResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$BikeStationResponseCopyWithImpl<$Res>
    implements _$BikeStationResponseCopyWith<$Res> {
  __$BikeStationResponseCopyWithImpl(this._self, this._then);

  final _BikeStationResponse _self;
  final $Res Function(_BikeStationResponse) _then;

  /// Create a copy of BikeStationResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_BikeStationResponse(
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
mixin _$TrafficInfo {
  String get id;
  String get title;
  String? get description;
  String? get type;
  String? get location;
  String? get startTime;
  String? get endTime;
  String? get severity;
  String? get source;
  String? get updatedAt;

  /// Create a copy of TrafficInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrafficInfoCopyWith<TrafficInfo> get copyWith =>
      _$TrafficInfoCopyWithImpl<TrafficInfo>(this as TrafficInfo, _$identity);

  /// Serializes this TrafficInfo to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TrafficInfo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrafficInfo &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TrafficInfo;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.title,
        _this.description,
        _this.type,
        _this.location,
        _this.startTime,
        _this.endTime,
        _this.severity,
        _this.source,
        _this.updatedAt);
  }

  @override
  String toString() {
    final _this = this as TrafficInfo;
    return 'TrafficInfo(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, type: ${_this.type}, location: ${_this.location}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, severity: ${_this.severity}, source: ${_this.source}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $TrafficInfoCopyWith<$Res> {
  factory $TrafficInfoCopyWith(
          TrafficInfo value, $Res Function(TrafficInfo) _then) =
      _$TrafficInfoCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      String? type,
      String? location,
      String? startTime,
      String? endTime,
      String? severity,
      String? source,
      String? updatedAt});
}

/// @nodoc
class _$TrafficInfoCopyWithImpl<$Res> implements $TrafficInfoCopyWith<$Res> {
  _$TrafficInfoCopyWithImpl(this._self, this._then);

  final TrafficInfo _self;
  final $Res Function(TrafficInfo) _then;

  /// Create a copy of TrafficInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? type = freezed,
    Object? location = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? severity = freezed,
    Object? source = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(TrafficInfo(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      severity: freezed == severity
          ? _self.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrafficInfo].
extension TrafficInfoPatterns on TrafficInfo {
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
    TResult Function(_TrafficInfo value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo() when $default != null:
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
    TResult Function(_TrafficInfo value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo():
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
    TResult? Function(_TrafficInfo value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo() when $default != null:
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
            String? description,
            String? type,
            String? location,
            String? startTime,
            String? endTime,
            String? severity,
            String? source,
            String? updatedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.type,
            _that.location,
            _that.startTime,
            _that.endTime,
            _that.severity,
            _that.source,
            _that.updatedAt);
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
            String? description,
            String? type,
            String? location,
            String? startTime,
            String? endTime,
            String? severity,
            String? source,
            String? updatedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo():
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.type,
            _that.location,
            _that.startTime,
            _that.endTime,
            _that.severity,
            _that.source,
            _that.updatedAt);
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
            String? description,
            String? type,
            String? location,
            String? startTime,
            String? endTime,
            String? severity,
            String? source,
            String? updatedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfo() when $default != null:
        return $default(
            _that.id,
            _that.title,
            _that.description,
            _that.type,
            _that.location,
            _that.startTime,
            _that.endTime,
            _that.severity,
            _that.source,
            _that.updatedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrafficInfo implements TrafficInfo {
  const _TrafficInfo(
      {required this.id,
      required this.title,
      this.description,
      this.type,
      this.location,
      this.startTime,
      this.endTime,
      this.severity,
      this.source,
      this.updatedAt});
  factory _TrafficInfo.fromJson(Map<String, dynamic> json) =>
      _$TrafficInfoFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String? type;
  @override
  final String? location;
  @override
  final String? startTime;
  @override
  final String? endTime;
  @override
  final String? severity;
  @override
  final String? source;
  @override
  final String? updatedAt;

  /// Create a copy of TrafficInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrafficInfoCopyWith<_TrafficInfo> get copyWith =>
      __$TrafficInfoCopyWithImpl<_TrafficInfo>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrafficInfoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrafficInfo &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.severity, severity) ||
                other.severity == severity) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, description, type, location,
        startTime, endTime, severity, source, updatedAt);
  }

  @override
  String toString() {
    return 'TrafficInfo(id: $id, title: $title, description: $description, type: $type, location: $location, startTime: $startTime, endTime: $endTime, severity: $severity, source: $source, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$TrafficInfoCopyWith<$Res>
    implements $TrafficInfoCopyWith<$Res> {
  factory _$TrafficInfoCopyWith(
          _TrafficInfo value, $Res Function(_TrafficInfo) _then) =
      __$TrafficInfoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      String? type,
      String? location,
      String? startTime,
      String? endTime,
      String? severity,
      String? source,
      String? updatedAt});
}

/// @nodoc
class __$TrafficInfoCopyWithImpl<$Res> implements _$TrafficInfoCopyWith<$Res> {
  __$TrafficInfoCopyWithImpl(this._self, this._then);

  final _TrafficInfo _self;
  final $Res Function(_TrafficInfo) _then;

  /// Create a copy of TrafficInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? type = freezed,
    Object? location = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? severity = freezed,
    Object? source = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_TrafficInfo(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      severity: freezed == severity
          ? _self.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$TrafficInfoResponse {
  bool get success;
  String get message;
  List<dynamic> get data;

  /// Create a copy of TrafficInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrafficInfoResponseCopyWith<TrafficInfoResponse> get copyWith =>
      _$TrafficInfoResponseCopyWithImpl<TrafficInfoResponse>(
          this as TrafficInfoResponse, _$identity);

  /// Serializes this TrafficInfoResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TrafficInfoResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrafficInfoResponse &&
            (identical(other.success, _this.success) ||
                other.success == _this.success) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(other.data, _this.data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TrafficInfoResponse;
    return Object.hash(runtimeType, _this.success, _this.message,
        const DeepCollectionEquality().hash(_this.data));
  }

  @override
  String toString() {
    final _this = this as TrafficInfoResponse;
    return 'TrafficInfoResponse(success: ${_this.success}, message: ${_this.message}, data: ${_this.data})';
  }
}

/// @nodoc
abstract mixin class $TrafficInfoResponseCopyWith<$Res> {
  factory $TrafficInfoResponseCopyWith(
          TrafficInfoResponse value, $Res Function(TrafficInfoResponse) _then) =
      _$TrafficInfoResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class _$TrafficInfoResponseCopyWithImpl<$Res>
    implements $TrafficInfoResponseCopyWith<$Res> {
  _$TrafficInfoResponseCopyWithImpl(this._self, this._then);

  final TrafficInfoResponse _self;
  final $Res Function(TrafficInfoResponse) _then;

  /// Create a copy of TrafficInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(TrafficInfoResponse(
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

/// Adds pattern-matching-related methods to [TrafficInfoResponse].
extension TrafficInfoResponsePatterns on TrafficInfoResponse {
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
    TResult Function(_TrafficInfoResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrafficInfoResponse() when $default != null:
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
    TResult Function(_TrafficInfoResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfoResponse():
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
    TResult? Function(_TrafficInfoResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrafficInfoResponse() when $default != null:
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
      case _TrafficInfoResponse() when $default != null:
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
      case _TrafficInfoResponse():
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
      case _TrafficInfoResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrafficInfoResponse implements TrafficInfoResponse {
  const _TrafficInfoResponse(
      {required this.success,
      required this.message,
      List<dynamic> data = const []})
      : _data = data;
  factory _TrafficInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$TrafficInfoResponseFromJson(json);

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

  /// Create a copy of TrafficInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrafficInfoResponseCopyWith<_TrafficInfoResponse> get copyWith =>
      __$TrafficInfoResponseCopyWithImpl<_TrafficInfoResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrafficInfoResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrafficInfoResponse &&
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
    return 'TrafficInfoResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$TrafficInfoResponseCopyWith<$Res>
    implements $TrafficInfoResponseCopyWith<$Res> {
  factory _$TrafficInfoResponseCopyWith(_TrafficInfoResponse value,
          $Res Function(_TrafficInfoResponse) _then) =
      __$TrafficInfoResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, List<dynamic> data});
}

/// @nodoc
class __$TrafficInfoResponseCopyWithImpl<$Res>
    implements _$TrafficInfoResponseCopyWith<$Res> {
  __$TrafficInfoResponseCopyWithImpl(this._self, this._then);

  final _TrafficInfoResponse _self;
  final $Res Function(_TrafficInfoResponse) _then;

  /// Create a copy of TrafficInfoResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_TrafficInfoResponse(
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
mixin _$MetroStation {
  String get id;
  String get name;
  String get nameEn;
  double get latitude;
  double get longitude;
  String get line;
  int get sequence;
  String? get address;
  String? get transfer;

  /// Create a copy of MetroStation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MetroStationCopyWith<MetroStation> get copyWith =>
      _$MetroStationCopyWithImpl<MetroStation>(
          this as MetroStation, _$identity);

  /// Serializes this MetroStation to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as MetroStation;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetroStation &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.nameEn, _this.nameEn) ||
                other.nameEn == _this.nameEn) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.line, _this.line) || other.line == _this.line) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address) &&
            (identical(other.transfer, _this.transfer) ||
                other.transfer == _this.transfer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as MetroStation;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.name,
        _this.nameEn,
        _this.latitude,
        _this.longitude,
        _this.line,
        _this.sequence,
        _this.address,
        _this.transfer);
  }

  @override
  String toString() {
    final _this = this as MetroStation;
    return 'MetroStation(id: ${_this.id}, name: ${_this.name}, nameEn: ${_this.nameEn}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, line: ${_this.line}, sequence: ${_this.sequence}, address: ${_this.address}, transfer: ${_this.transfer})';
  }
}

/// @nodoc
abstract mixin class $MetroStationCopyWith<$Res> {
  factory $MetroStationCopyWith(
          MetroStation value, $Res Function(MetroStation) _then) =
      _$MetroStationCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String nameEn,
      double latitude,
      double longitude,
      String line,
      int sequence,
      String? address,
      String? transfer});
}

/// @nodoc
class _$MetroStationCopyWithImpl<$Res> implements $MetroStationCopyWith<$Res> {
  _$MetroStationCopyWithImpl(this._self, this._then);

  final MetroStation _self;
  final $Res Function(MetroStation) _then;

  /// Create a copy of MetroStation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameEn = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? line = null,
    Object? sequence = null,
    Object? address = freezed,
    Object? transfer = freezed,
  }) {
    return _then(MetroStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _self.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      line: null == line
          ? _self.line
          : line // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      transfer: freezed == transfer
          ? _self.transfer
          : transfer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [MetroStation].
extension MetroStationPatterns on MetroStation {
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
    TResult Function(_MetroStation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MetroStation() when $default != null:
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
    TResult Function(_MetroStation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroStation():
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
    TResult? Function(_MetroStation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroStation() when $default != null:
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
            String nameEn,
            double latitude,
            double longitude,
            String line,
            int sequence,
            String? address,
            String? transfer)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MetroStation() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.nameEn,
            _that.latitude,
            _that.longitude,
            _that.line,
            _that.sequence,
            _that.address,
            _that.transfer);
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
            String nameEn,
            double latitude,
            double longitude,
            String line,
            int sequence,
            String? address,
            String? transfer)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroStation():
        return $default(
            _that.id,
            _that.name,
            _that.nameEn,
            _that.latitude,
            _that.longitude,
            _that.line,
            _that.sequence,
            _that.address,
            _that.transfer);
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
            String nameEn,
            double latitude,
            double longitude,
            String line,
            int sequence,
            String? address,
            String? transfer)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroStation() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.nameEn,
            _that.latitude,
            _that.longitude,
            _that.line,
            _that.sequence,
            _that.address,
            _that.transfer);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _MetroStation implements MetroStation {
  const _MetroStation(
      {required this.id,
      required this.name,
      required this.nameEn,
      required this.latitude,
      required this.longitude,
      required this.line,
      required this.sequence,
      this.address,
      this.transfer});
  factory _MetroStation.fromJson(Map<String, dynamic> json) =>
      _$MetroStationFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String nameEn;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String line;
  @override
  final int sequence;
  @override
  final String? address;
  @override
  final String? transfer;

  /// Create a copy of MetroStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MetroStationCopyWith<_MetroStation> get copyWith =>
      __$MetroStationCopyWithImpl<_MetroStation>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$MetroStationToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MetroStation &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameEn, nameEn) || other.nameEn == nameEn) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.line, line) || other.line == line) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.transfer, transfer) ||
                other.transfer == transfer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, nameEn, latitude, longitude, line,
        sequence, address, transfer);
  }

  @override
  String toString() {
    return 'MetroStation(id: $id, name: $name, nameEn: $nameEn, latitude: $latitude, longitude: $longitude, line: $line, sequence: $sequence, address: $address, transfer: $transfer)';
  }
}

/// @nodoc
abstract mixin class _$MetroStationCopyWith<$Res>
    implements $MetroStationCopyWith<$Res> {
  factory _$MetroStationCopyWith(
          _MetroStation value, $Res Function(_MetroStation) _then) =
      __$MetroStationCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String nameEn,
      double latitude,
      double longitude,
      String line,
      int sequence,
      String? address,
      String? transfer});
}

/// @nodoc
class __$MetroStationCopyWithImpl<$Res>
    implements _$MetroStationCopyWith<$Res> {
  __$MetroStationCopyWithImpl(this._self, this._then);

  final _MetroStation _self;
  final $Res Function(_MetroStation) _then;

  /// Create a copy of MetroStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameEn = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? line = null,
    Object? sequence = null,
    Object? address = freezed,
    Object? transfer = freezed,
  }) {
    return _then(_MetroStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _self.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      line: null == line
          ? _self.line
          : line // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      transfer: freezed == transfer
          ? _self.transfer
          : transfer // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$MetroRealtime {
  String get lineId;
  String get lineName;
  String get stationId;
  String get stationName;
  String get tripHeadSign;
  String get destinationStationId;
  String get destinationStationName;
  int get estimateTime;
  int get serviceStatus;
  String? get srcUpdateTime;

  /// Create a copy of MetroRealtime
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MetroRealtimeCopyWith<MetroRealtime> get copyWith =>
      _$MetroRealtimeCopyWithImpl<MetroRealtime>(
          this as MetroRealtime, _$identity);

  /// Serializes this MetroRealtime to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as MetroRealtime;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetroRealtime &&
            (identical(other.lineId, _this.lineId) ||
                other.lineId == _this.lineId) &&
            (identical(other.lineName, _this.lineName) ||
                other.lineName == _this.lineName) &&
            (identical(other.stationId, _this.stationId) ||
                other.stationId == _this.stationId) &&
            (identical(other.stationName, _this.stationName) ||
                other.stationName == _this.stationName) &&
            (identical(other.tripHeadSign, _this.tripHeadSign) ||
                other.tripHeadSign == _this.tripHeadSign) &&
            (identical(
                    other.destinationStationId, _this.destinationStationId) ||
                other.destinationStationId == _this.destinationStationId) &&
            (identical(other.destinationStationName,
                    _this.destinationStationName) ||
                other.destinationStationName == _this.destinationStationName) &&
            (identical(other.estimateTime, _this.estimateTime) ||
                other.estimateTime == _this.estimateTime) &&
            (identical(other.serviceStatus, _this.serviceStatus) ||
                other.serviceStatus == _this.serviceStatus) &&
            (identical(other.srcUpdateTime, _this.srcUpdateTime) ||
                other.srcUpdateTime == _this.srcUpdateTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as MetroRealtime;
    return Object.hash(
        runtimeType,
        _this.lineId,
        _this.lineName,
        _this.stationId,
        _this.stationName,
        _this.tripHeadSign,
        _this.destinationStationId,
        _this.destinationStationName,
        _this.estimateTime,
        _this.serviceStatus,
        _this.srcUpdateTime);
  }

  @override
  String toString() {
    final _this = this as MetroRealtime;
    return 'MetroRealtime(lineId: ${_this.lineId}, lineName: ${_this.lineName}, stationId: ${_this.stationId}, stationName: ${_this.stationName}, tripHeadSign: ${_this.tripHeadSign}, destinationStationId: ${_this.destinationStationId}, destinationStationName: ${_this.destinationStationName}, estimateTime: ${_this.estimateTime}, serviceStatus: ${_this.serviceStatus}, srcUpdateTime: ${_this.srcUpdateTime})';
  }
}

/// @nodoc
abstract mixin class $MetroRealtimeCopyWith<$Res> {
  factory $MetroRealtimeCopyWith(
          MetroRealtime value, $Res Function(MetroRealtime) _then) =
      _$MetroRealtimeCopyWithImpl;
  @useResult
  $Res call(
      {String lineId,
      String lineName,
      String stationId,
      String stationName,
      String tripHeadSign,
      String destinationStationId,
      String destinationStationName,
      int estimateTime,
      int serviceStatus,
      String? srcUpdateTime});
}

/// @nodoc
class _$MetroRealtimeCopyWithImpl<$Res>
    implements $MetroRealtimeCopyWith<$Res> {
  _$MetroRealtimeCopyWithImpl(this._self, this._then);

  final MetroRealtime _self;
  final $Res Function(MetroRealtime) _then;

  /// Create a copy of MetroRealtime
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lineId = null,
    Object? lineName = null,
    Object? stationId = null,
    Object? stationName = null,
    Object? tripHeadSign = null,
    Object? destinationStationId = null,
    Object? destinationStationName = null,
    Object? estimateTime = null,
    Object? serviceStatus = null,
    Object? srcUpdateTime = freezed,
  }) {
    return _then(MetroRealtime(
      lineId: null == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String,
      lineName: null == lineName
          ? _self.lineName
          : lineName // ignore: cast_nullable_to_non_nullable
              as String,
      stationId: null == stationId
          ? _self.stationId
          : stationId // ignore: cast_nullable_to_non_nullable
              as String,
      stationName: null == stationName
          ? _self.stationName
          : stationName // ignore: cast_nullable_to_non_nullable
              as String,
      tripHeadSign: null == tripHeadSign
          ? _self.tripHeadSign
          : tripHeadSign // ignore: cast_nullable_to_non_nullable
              as String,
      destinationStationId: null == destinationStationId
          ? _self.destinationStationId
          : destinationStationId // ignore: cast_nullable_to_non_nullable
              as String,
      destinationStationName: null == destinationStationName
          ? _self.destinationStationName
          : destinationStationName // ignore: cast_nullable_to_non_nullable
              as String,
      estimateTime: null == estimateTime
          ? _self.estimateTime
          : estimateTime // ignore: cast_nullable_to_non_nullable
              as int,
      serviceStatus: null == serviceStatus
          ? _self.serviceStatus
          : serviceStatus // ignore: cast_nullable_to_non_nullable
              as int,
      srcUpdateTime: freezed == srcUpdateTime
          ? _self.srcUpdateTime
          : srcUpdateTime // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [MetroRealtime].
extension MetroRealtimePatterns on MetroRealtime {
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
    TResult Function(_MetroRealtime value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime() when $default != null:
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
    TResult Function(_MetroRealtime value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime():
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
    TResult? Function(_MetroRealtime value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime() when $default != null:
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
            String lineId,
            String lineName,
            String stationId,
            String stationName,
            String tripHeadSign,
            String destinationStationId,
            String destinationStationName,
            int estimateTime,
            int serviceStatus,
            String? srcUpdateTime)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime() when $default != null:
        return $default(
            _that.lineId,
            _that.lineName,
            _that.stationId,
            _that.stationName,
            _that.tripHeadSign,
            _that.destinationStationId,
            _that.destinationStationName,
            _that.estimateTime,
            _that.serviceStatus,
            _that.srcUpdateTime);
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
            String lineId,
            String lineName,
            String stationId,
            String stationName,
            String tripHeadSign,
            String destinationStationId,
            String destinationStationName,
            int estimateTime,
            int serviceStatus,
            String? srcUpdateTime)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime():
        return $default(
            _that.lineId,
            _that.lineName,
            _that.stationId,
            _that.stationName,
            _that.tripHeadSign,
            _that.destinationStationId,
            _that.destinationStationName,
            _that.estimateTime,
            _that.serviceStatus,
            _that.srcUpdateTime);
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
            String lineId,
            String lineName,
            String stationId,
            String stationName,
            String tripHeadSign,
            String destinationStationId,
            String destinationStationName,
            int estimateTime,
            int serviceStatus,
            String? srcUpdateTime)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MetroRealtime() when $default != null:
        return $default(
            _that.lineId,
            _that.lineName,
            _that.stationId,
            _that.stationName,
            _that.tripHeadSign,
            _that.destinationStationId,
            _that.destinationStationName,
            _that.estimateTime,
            _that.serviceStatus,
            _that.srcUpdateTime);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _MetroRealtime implements MetroRealtime {
  const _MetroRealtime(
      {required this.lineId,
      required this.lineName,
      required this.stationId,
      required this.stationName,
      required this.tripHeadSign,
      required this.destinationStationId,
      required this.destinationStationName,
      required this.estimateTime,
      required this.serviceStatus,
      this.srcUpdateTime});
  factory _MetroRealtime.fromJson(Map<String, dynamic> json) =>
      _$MetroRealtimeFromJson(json);

  @override
  final String lineId;
  @override
  final String lineName;
  @override
  final String stationId;
  @override
  final String stationName;
  @override
  final String tripHeadSign;
  @override
  final String destinationStationId;
  @override
  final String destinationStationName;
  @override
  final int estimateTime;
  @override
  final int serviceStatus;
  @override
  final String? srcUpdateTime;

  /// Create a copy of MetroRealtime
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MetroRealtimeCopyWith<_MetroRealtime> get copyWith =>
      __$MetroRealtimeCopyWithImpl<_MetroRealtime>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$MetroRealtimeToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MetroRealtime &&
            (identical(other.lineId, lineId) || other.lineId == lineId) &&
            (identical(other.lineName, lineName) ||
                other.lineName == lineName) &&
            (identical(other.stationId, stationId) ||
                other.stationId == stationId) &&
            (identical(other.stationName, stationName) ||
                other.stationName == stationName) &&
            (identical(other.tripHeadSign, tripHeadSign) ||
                other.tripHeadSign == tripHeadSign) &&
            (identical(other.destinationStationId, destinationStationId) ||
                other.destinationStationId == destinationStationId) &&
            (identical(other.destinationStationName, destinationStationName) ||
                other.destinationStationName == destinationStationName) &&
            (identical(other.estimateTime, estimateTime) ||
                other.estimateTime == estimateTime) &&
            (identical(other.serviceStatus, serviceStatus) ||
                other.serviceStatus == serviceStatus) &&
            (identical(other.srcUpdateTime, srcUpdateTime) ||
                other.srcUpdateTime == srcUpdateTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        lineId,
        lineName,
        stationId,
        stationName,
        tripHeadSign,
        destinationStationId,
        destinationStationName,
        estimateTime,
        serviceStatus,
        srcUpdateTime);
  }

  @override
  String toString() {
    return 'MetroRealtime(lineId: $lineId, lineName: $lineName, stationId: $stationId, stationName: $stationName, tripHeadSign: $tripHeadSign, destinationStationId: $destinationStationId, destinationStationName: $destinationStationName, estimateTime: $estimateTime, serviceStatus: $serviceStatus, srcUpdateTime: $srcUpdateTime)';
  }
}

/// @nodoc
abstract mixin class _$MetroRealtimeCopyWith<$Res>
    implements $MetroRealtimeCopyWith<$Res> {
  factory _$MetroRealtimeCopyWith(
          _MetroRealtime value, $Res Function(_MetroRealtime) _then) =
      __$MetroRealtimeCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String lineId,
      String lineName,
      String stationId,
      String stationName,
      String tripHeadSign,
      String destinationStationId,
      String destinationStationName,
      int estimateTime,
      int serviceStatus,
      String? srcUpdateTime});
}

/// @nodoc
class __$MetroRealtimeCopyWithImpl<$Res>
    implements _$MetroRealtimeCopyWith<$Res> {
  __$MetroRealtimeCopyWithImpl(this._self, this._then);

  final _MetroRealtime _self;
  final $Res Function(_MetroRealtime) _then;

  /// Create a copy of MetroRealtime
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lineId = null,
    Object? lineName = null,
    Object? stationId = null,
    Object? stationName = null,
    Object? tripHeadSign = null,
    Object? destinationStationId = null,
    Object? destinationStationName = null,
    Object? estimateTime = null,
    Object? serviceStatus = null,
    Object? srcUpdateTime = freezed,
  }) {
    return _then(_MetroRealtime(
      lineId: null == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String,
      lineName: null == lineName
          ? _self.lineName
          : lineName // ignore: cast_nullable_to_non_nullable
              as String,
      stationId: null == stationId
          ? _self.stationId
          : stationId // ignore: cast_nullable_to_non_nullable
              as String,
      stationName: null == stationName
          ? _self.stationName
          : stationName // ignore: cast_nullable_to_non_nullable
              as String,
      tripHeadSign: null == tripHeadSign
          ? _self.tripHeadSign
          : tripHeadSign // ignore: cast_nullable_to_non_nullable
              as String,
      destinationStationId: null == destinationStationId
          ? _self.destinationStationId
          : destinationStationId // ignore: cast_nullable_to_non_nullable
              as String,
      destinationStationName: null == destinationStationName
          ? _self.destinationStationName
          : destinationStationName // ignore: cast_nullable_to_non_nullable
              as String,
      estimateTime: null == estimateTime
          ? _self.estimateTime
          : estimateTime // ignore: cast_nullable_to_non_nullable
              as int,
      serviceStatus: null == serviceStatus
          ? _self.serviceStatus
          : serviceStatus // ignore: cast_nullable_to_non_nullable
              as int,
      srcUpdateTime: freezed == srcUpdateTime
          ? _self.srcUpdateTime
          : srcUpdateTime // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$LRTStation {
  String get id;
  String get name;
  String get nameEn;
  double get latitude;
  double get longitude;
  int get sequence;
  String? get address;

  /// Create a copy of LRTStation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LRTStationCopyWith<LRTStation> get copyWith =>
      _$LRTStationCopyWithImpl<LRTStation>(this as LRTStation, _$identity);

  /// Serializes this LRTStation to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as LRTStation;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LRTStation &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.nameEn, _this.nameEn) ||
                other.nameEn == _this.nameEn) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.address, _this.address) ||
                other.address == _this.address));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LRTStation;
    return Object.hash(runtimeType, _this.id, _this.name, _this.nameEn,
        _this.latitude, _this.longitude, _this.sequence, _this.address);
  }

  @override
  String toString() {
    final _this = this as LRTStation;
    return 'LRTStation(id: ${_this.id}, name: ${_this.name}, nameEn: ${_this.nameEn}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, sequence: ${_this.sequence}, address: ${_this.address})';
  }
}

/// @nodoc
abstract mixin class $LRTStationCopyWith<$Res> {
  factory $LRTStationCopyWith(
          LRTStation value, $Res Function(LRTStation) _then) =
      _$LRTStationCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String nameEn,
      double latitude,
      double longitude,
      int sequence,
      String? address});
}

/// @nodoc
class _$LRTStationCopyWithImpl<$Res> implements $LRTStationCopyWith<$Res> {
  _$LRTStationCopyWithImpl(this._self, this._then);

  final LRTStation _self;
  final $Res Function(LRTStation) _then;

  /// Create a copy of LRTStation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameEn = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? sequence = null,
    Object? address = freezed,
  }) {
    return _then(LRTStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _self.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [LRTStation].
extension LRTStationPatterns on LRTStation {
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
    TResult Function(_LRTStation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LRTStation() when $default != null:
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
    TResult Function(_LRTStation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LRTStation():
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
    TResult? Function(_LRTStation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LRTStation() when $default != null:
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
    TResult Function(String id, String name, String nameEn, double latitude,
            double longitude, int sequence, String? address)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LRTStation() when $default != null:
        return $default(_that.id, _that.name, _that.nameEn, _that.latitude,
            _that.longitude, _that.sequence, _that.address);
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
    TResult Function(String id, String name, String nameEn, double latitude,
            double longitude, int sequence, String? address)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LRTStation():
        return $default(_that.id, _that.name, _that.nameEn, _that.latitude,
            _that.longitude, _that.sequence, _that.address);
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
    TResult? Function(String id, String name, String nameEn, double latitude,
            double longitude, int sequence, String? address)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LRTStation() when $default != null:
        return $default(_that.id, _that.name, _that.nameEn, _that.latitude,
            _that.longitude, _that.sequence, _that.address);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LRTStation implements LRTStation {
  const _LRTStation(
      {required this.id,
      required this.name,
      required this.nameEn,
      required this.latitude,
      required this.longitude,
      required this.sequence,
      this.address});
  factory _LRTStation.fromJson(Map<String, dynamic> json) =>
      _$LRTStationFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String nameEn;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final int sequence;
  @override
  final String? address;

  /// Create a copy of LRTStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LRTStationCopyWith<_LRTStation> get copyWith =>
      __$LRTStationCopyWithImpl<_LRTStation>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LRTStationToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LRTStation &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameEn, nameEn) || other.nameEn == nameEn) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.address, address) || other.address == address));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, name, nameEn, latitude, longitude, sequence, address);
  }

  @override
  String toString() {
    return 'LRTStation(id: $id, name: $name, nameEn: $nameEn, latitude: $latitude, longitude: $longitude, sequence: $sequence, address: $address)';
  }
}

/// @nodoc
abstract mixin class _$LRTStationCopyWith<$Res>
    implements $LRTStationCopyWith<$Res> {
  factory _$LRTStationCopyWith(
          _LRTStation value, $Res Function(_LRTStation) _then) =
      __$LRTStationCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String nameEn,
      double latitude,
      double longitude,
      int sequence,
      String? address});
}

/// @nodoc
class __$LRTStationCopyWithImpl<$Res> implements _$LRTStationCopyWith<$Res> {
  __$LRTStationCopyWithImpl(this._self, this._then);

  final _LRTStation _self;
  final $Res Function(_LRTStation) _then;

  /// Create a copy of LRTStation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameEn = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? sequence = null,
    Object? address = freezed,
  }) {
    return _then(_LRTStation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _self.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _self.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _self.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$TransportState {
  List<BusRoute> get busRoutes;
  List<BusRealtime> get busRealtime;
  List<BikeStation> get bikeStations;
  List<TrafficInfo> get trafficInfos;
  List<MetroStation> get metroStations;
  List<MetroRealtime> get metroRealtime;
  List<LRTStation> get lrtStations;
  String? get selectedRouteId;
  String? get selectedStopId;
  bool get isLoadingRoutes;
  bool get isLoadingRealtime;
  bool get isLoadingBikes;
  bool get isLoadingTraffic;
  bool get isLoadingMetro;
  bool get isLoadingLRT;
  String? get error;

  /// Create a copy of TransportState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TransportStateCopyWith<TransportState> get copyWith =>
      _$TransportStateCopyWithImpl<TransportState>(
          this as TransportState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TransportState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TransportState &&
            const DeepCollectionEquality()
                .equals(other.busRoutes, _this.busRoutes) &&
            const DeepCollectionEquality()
                .equals(other.busRealtime, _this.busRealtime) &&
            const DeepCollectionEquality()
                .equals(other.bikeStations, _this.bikeStations) &&
            const DeepCollectionEquality()
                .equals(other.trafficInfos, _this.trafficInfos) &&
            const DeepCollectionEquality()
                .equals(other.metroStations, _this.metroStations) &&
            const DeepCollectionEquality()
                .equals(other.metroRealtime, _this.metroRealtime) &&
            const DeepCollectionEquality()
                .equals(other.lrtStations, _this.lrtStations) &&
            (identical(other.selectedRouteId, _this.selectedRouteId) ||
                other.selectedRouteId == _this.selectedRouteId) &&
            (identical(other.selectedStopId, _this.selectedStopId) ||
                other.selectedStopId == _this.selectedStopId) &&
            (identical(other.isLoadingRoutes, _this.isLoadingRoutes) ||
                other.isLoadingRoutes == _this.isLoadingRoutes) &&
            (identical(other.isLoadingRealtime, _this.isLoadingRealtime) ||
                other.isLoadingRealtime == _this.isLoadingRealtime) &&
            (identical(other.isLoadingBikes, _this.isLoadingBikes) ||
                other.isLoadingBikes == _this.isLoadingBikes) &&
            (identical(other.isLoadingTraffic, _this.isLoadingTraffic) ||
                other.isLoadingTraffic == _this.isLoadingTraffic) &&
            (identical(other.isLoadingMetro, _this.isLoadingMetro) ||
                other.isLoadingMetro == _this.isLoadingMetro) &&
            (identical(other.isLoadingLRT, _this.isLoadingLRT) ||
                other.isLoadingLRT == _this.isLoadingLRT) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error));
  }

  @override
  int get hashCode {
    final _this = this as TransportState;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.busRoutes),
        const DeepCollectionEquality().hash(_this.busRealtime),
        const DeepCollectionEquality().hash(_this.bikeStations),
        const DeepCollectionEquality().hash(_this.trafficInfos),
        const DeepCollectionEquality().hash(_this.metroStations),
        const DeepCollectionEquality().hash(_this.metroRealtime),
        const DeepCollectionEquality().hash(_this.lrtStations),
        _this.selectedRouteId,
        _this.selectedStopId,
        _this.isLoadingRoutes,
        _this.isLoadingRealtime,
        _this.isLoadingBikes,
        _this.isLoadingTraffic,
        _this.isLoadingMetro,
        _this.isLoadingLRT,
        _this.error);
  }

  @override
  String toString() {
    final _this = this as TransportState;
    return 'TransportState(busRoutes: ${_this.busRoutes}, busRealtime: ${_this.busRealtime}, bikeStations: ${_this.bikeStations}, trafficInfos: ${_this.trafficInfos}, metroStations: ${_this.metroStations}, metroRealtime: ${_this.metroRealtime}, lrtStations: ${_this.lrtStations}, selectedRouteId: ${_this.selectedRouteId}, selectedStopId: ${_this.selectedStopId}, isLoadingRoutes: ${_this.isLoadingRoutes}, isLoadingRealtime: ${_this.isLoadingRealtime}, isLoadingBikes: ${_this.isLoadingBikes}, isLoadingTraffic: ${_this.isLoadingTraffic}, isLoadingMetro: ${_this.isLoadingMetro}, isLoadingLRT: ${_this.isLoadingLRT}, error: ${_this.error})';
  }
}

/// @nodoc
abstract mixin class $TransportStateCopyWith<$Res> {
  factory $TransportStateCopyWith(
          TransportState value, $Res Function(TransportState) _then) =
      _$TransportStateCopyWithImpl;
  @useResult
  $Res call(
      {List<BusRoute> busRoutes,
      List<BusRealtime> busRealtime,
      List<BikeStation> bikeStations,
      List<TrafficInfo> trafficInfos,
      List<MetroStation> metroStations,
      List<MetroRealtime> metroRealtime,
      List<LRTStation> lrtStations,
      String? selectedRouteId,
      String? selectedStopId,
      bool isLoadingRoutes,
      bool isLoadingRealtime,
      bool isLoadingBikes,
      bool isLoadingTraffic,
      bool isLoadingMetro,
      bool isLoadingLRT,
      String? error});
}

/// @nodoc
class _$TransportStateCopyWithImpl<$Res>
    implements $TransportStateCopyWith<$Res> {
  _$TransportStateCopyWithImpl(this._self, this._then);

  final TransportState _self;
  final $Res Function(TransportState) _then;

  /// Create a copy of TransportState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? busRoutes = null,
    Object? busRealtime = null,
    Object? bikeStations = null,
    Object? trafficInfos = null,
    Object? metroStations = null,
    Object? metroRealtime = null,
    Object? lrtStations = null,
    Object? selectedRouteId = freezed,
    Object? selectedStopId = freezed,
    Object? isLoadingRoutes = null,
    Object? isLoadingRealtime = null,
    Object? isLoadingBikes = null,
    Object? isLoadingTraffic = null,
    Object? isLoadingMetro = null,
    Object? isLoadingLRT = null,
    Object? error = freezed,
  }) {
    return _then(TransportState(
      busRoutes: null == busRoutes
          ? _self.busRoutes
          : busRoutes // ignore: cast_nullable_to_non_nullable
              as List<BusRoute>,
      busRealtime: null == busRealtime
          ? _self.busRealtime
          : busRealtime // ignore: cast_nullable_to_non_nullable
              as List<BusRealtime>,
      bikeStations: null == bikeStations
          ? _self.bikeStations
          : bikeStations // ignore: cast_nullable_to_non_nullable
              as List<BikeStation>,
      trafficInfos: null == trafficInfos
          ? _self.trafficInfos
          : trafficInfos // ignore: cast_nullable_to_non_nullable
              as List<TrafficInfo>,
      metroStations: null == metroStations
          ? _self.metroStations
          : metroStations // ignore: cast_nullable_to_non_nullable
              as List<MetroStation>,
      metroRealtime: null == metroRealtime
          ? _self.metroRealtime
          : metroRealtime // ignore: cast_nullable_to_non_nullable
              as List<MetroRealtime>,
      lrtStations: null == lrtStations
          ? _self.lrtStations
          : lrtStations // ignore: cast_nullable_to_non_nullable
              as List<LRTStation>,
      selectedRouteId: freezed == selectedRouteId
          ? _self.selectedRouteId
          : selectedRouteId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedStopId: freezed == selectedStopId
          ? _self.selectedStopId
          : selectedStopId // ignore: cast_nullable_to_non_nullable
              as String?,
      isLoadingRoutes: null == isLoadingRoutes
          ? _self.isLoadingRoutes
          : isLoadingRoutes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingRealtime: null == isLoadingRealtime
          ? _self.isLoadingRealtime
          : isLoadingRealtime // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingBikes: null == isLoadingBikes
          ? _self.isLoadingBikes
          : isLoadingBikes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingTraffic: null == isLoadingTraffic
          ? _self.isLoadingTraffic
          : isLoadingTraffic // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMetro: null == isLoadingMetro
          ? _self.isLoadingMetro
          : isLoadingMetro // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingLRT: null == isLoadingLRT
          ? _self.isLoadingLRT
          : isLoadingLRT // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TransportState].
extension TransportStatePatterns on TransportState {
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
    TResult Function(_TransportState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransportState() when $default != null:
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
    TResult Function(_TransportState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransportState():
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
    TResult? Function(_TransportState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransportState() when $default != null:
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
            List<BusRoute> busRoutes,
            List<BusRealtime> busRealtime,
            List<BikeStation> bikeStations,
            List<TrafficInfo> trafficInfos,
            List<MetroStation> metroStations,
            List<MetroRealtime> metroRealtime,
            List<LRTStation> lrtStations,
            String? selectedRouteId,
            String? selectedStopId,
            bool isLoadingRoutes,
            bool isLoadingRealtime,
            bool isLoadingBikes,
            bool isLoadingTraffic,
            bool isLoadingMetro,
            bool isLoadingLRT,
            String? error)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransportState() when $default != null:
        return $default(
            _that.busRoutes,
            _that.busRealtime,
            _that.bikeStations,
            _that.trafficInfos,
            _that.metroStations,
            _that.metroRealtime,
            _that.lrtStations,
            _that.selectedRouteId,
            _that.selectedStopId,
            _that.isLoadingRoutes,
            _that.isLoadingRealtime,
            _that.isLoadingBikes,
            _that.isLoadingTraffic,
            _that.isLoadingMetro,
            _that.isLoadingLRT,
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
            List<BusRoute> busRoutes,
            List<BusRealtime> busRealtime,
            List<BikeStation> bikeStations,
            List<TrafficInfo> trafficInfos,
            List<MetroStation> metroStations,
            List<MetroRealtime> metroRealtime,
            List<LRTStation> lrtStations,
            String? selectedRouteId,
            String? selectedStopId,
            bool isLoadingRoutes,
            bool isLoadingRealtime,
            bool isLoadingBikes,
            bool isLoadingTraffic,
            bool isLoadingMetro,
            bool isLoadingLRT,
            String? error)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransportState():
        return $default(
            _that.busRoutes,
            _that.busRealtime,
            _that.bikeStations,
            _that.trafficInfos,
            _that.metroStations,
            _that.metroRealtime,
            _that.lrtStations,
            _that.selectedRouteId,
            _that.selectedStopId,
            _that.isLoadingRoutes,
            _that.isLoadingRealtime,
            _that.isLoadingBikes,
            _that.isLoadingTraffic,
            _that.isLoadingMetro,
            _that.isLoadingLRT,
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
            List<BusRoute> busRoutes,
            List<BusRealtime> busRealtime,
            List<BikeStation> bikeStations,
            List<TrafficInfo> trafficInfos,
            List<MetroStation> metroStations,
            List<MetroRealtime> metroRealtime,
            List<LRTStation> lrtStations,
            String? selectedRouteId,
            String? selectedStopId,
            bool isLoadingRoutes,
            bool isLoadingRealtime,
            bool isLoadingBikes,
            bool isLoadingTraffic,
            bool isLoadingMetro,
            bool isLoadingLRT,
            String? error)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransportState() when $default != null:
        return $default(
            _that.busRoutes,
            _that.busRealtime,
            _that.bikeStations,
            _that.trafficInfos,
            _that.metroStations,
            _that.metroRealtime,
            _that.lrtStations,
            _that.selectedRouteId,
            _that.selectedStopId,
            _that.isLoadingRoutes,
            _that.isLoadingRealtime,
            _that.isLoadingBikes,
            _that.isLoadingTraffic,
            _that.isLoadingMetro,
            _that.isLoadingLRT,
            _that.error);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TransportState implements TransportState {
  const _TransportState(
      {List<BusRoute> busRoutes = const [],
      List<BusRealtime> busRealtime = const [],
      List<BikeStation> bikeStations = const [],
      List<TrafficInfo> trafficInfos = const [],
      List<MetroStation> metroStations = const [],
      List<MetroRealtime> metroRealtime = const [],
      List<LRTStation> lrtStations = const [],
      this.selectedRouteId,
      this.selectedStopId,
      this.isLoadingRoutes = false,
      this.isLoadingRealtime = false,
      this.isLoadingBikes = false,
      this.isLoadingTraffic = false,
      this.isLoadingMetro = false,
      this.isLoadingLRT = false,
      this.error})
      : _busRoutes = busRoutes,
        _busRealtime = busRealtime,
        _bikeStations = bikeStations,
        _trafficInfos = trafficInfos,
        _metroStations = metroStations,
        _metroRealtime = metroRealtime,
        _lrtStations = lrtStations;

  final List<BusRoute> _busRoutes;
  @override
  @JsonKey()
  List<BusRoute> get busRoutes {
    if (_busRoutes is EqualUnmodifiableListView) return _busRoutes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_busRoutes);
  }

  final List<BusRealtime> _busRealtime;
  @override
  @JsonKey()
  List<BusRealtime> get busRealtime {
    if (_busRealtime is EqualUnmodifiableListView) return _busRealtime;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_busRealtime);
  }

  final List<BikeStation> _bikeStations;
  @override
  @JsonKey()
  List<BikeStation> get bikeStations {
    if (_bikeStations is EqualUnmodifiableListView) return _bikeStations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_bikeStations);
  }

  final List<TrafficInfo> _trafficInfos;
  @override
  @JsonKey()
  List<TrafficInfo> get trafficInfos {
    if (_trafficInfos is EqualUnmodifiableListView) return _trafficInfos;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_trafficInfos);
  }

  final List<MetroStation> _metroStations;
  @override
  @JsonKey()
  List<MetroStation> get metroStations {
    if (_metroStations is EqualUnmodifiableListView) return _metroStations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_metroStations);
  }

  final List<MetroRealtime> _metroRealtime;
  @override
  @JsonKey()
  List<MetroRealtime> get metroRealtime {
    if (_metroRealtime is EqualUnmodifiableListView) return _metroRealtime;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_metroRealtime);
  }

  final List<LRTStation> _lrtStations;
  @override
  @JsonKey()
  List<LRTStation> get lrtStations {
    if (_lrtStations is EqualUnmodifiableListView) return _lrtStations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lrtStations);
  }

  @override
  final String? selectedRouteId;
  @override
  final String? selectedStopId;
  @override
  @JsonKey()
  final bool isLoadingRoutes;
  @override
  @JsonKey()
  final bool isLoadingRealtime;
  @override
  @JsonKey()
  final bool isLoadingBikes;
  @override
  @JsonKey()
  final bool isLoadingTraffic;
  @override
  @JsonKey()
  final bool isLoadingMetro;
  @override
  @JsonKey()
  final bool isLoadingLRT;
  @override
  final String? error;

  /// Create a copy of TransportState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TransportStateCopyWith<_TransportState> get copyWith =>
      __$TransportStateCopyWithImpl<_TransportState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TransportState &&
            const DeepCollectionEquality()
                .equals(other.busRoutes, _busRoutes) &&
            const DeepCollectionEquality()
                .equals(other.busRealtime, _busRealtime) &&
            const DeepCollectionEquality()
                .equals(other.bikeStations, _bikeStations) &&
            const DeepCollectionEquality()
                .equals(other.trafficInfos, _trafficInfos) &&
            const DeepCollectionEquality()
                .equals(other.metroStations, _metroStations) &&
            const DeepCollectionEquality()
                .equals(other.metroRealtime, _metroRealtime) &&
            const DeepCollectionEquality()
                .equals(other.lrtStations, _lrtStations) &&
            (identical(other.selectedRouteId, selectedRouteId) ||
                other.selectedRouteId == selectedRouteId) &&
            (identical(other.selectedStopId, selectedStopId) ||
                other.selectedStopId == selectedStopId) &&
            (identical(other.isLoadingRoutes, isLoadingRoutes) ||
                other.isLoadingRoutes == isLoadingRoutes) &&
            (identical(other.isLoadingRealtime, isLoadingRealtime) ||
                other.isLoadingRealtime == isLoadingRealtime) &&
            (identical(other.isLoadingBikes, isLoadingBikes) ||
                other.isLoadingBikes == isLoadingBikes) &&
            (identical(other.isLoadingTraffic, isLoadingTraffic) ||
                other.isLoadingTraffic == isLoadingTraffic) &&
            (identical(other.isLoadingMetro, isLoadingMetro) ||
                other.isLoadingMetro == isLoadingMetro) &&
            (identical(other.isLoadingLRT, isLoadingLRT) ||
                other.isLoadingLRT == isLoadingLRT) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_busRoutes),
        const DeepCollectionEquality().hash(_busRealtime),
        const DeepCollectionEquality().hash(_bikeStations),
        const DeepCollectionEquality().hash(_trafficInfos),
        const DeepCollectionEquality().hash(_metroStations),
        const DeepCollectionEquality().hash(_metroRealtime),
        const DeepCollectionEquality().hash(_lrtStations),
        selectedRouteId,
        selectedStopId,
        isLoadingRoutes,
        isLoadingRealtime,
        isLoadingBikes,
        isLoadingTraffic,
        isLoadingMetro,
        isLoadingLRT,
        error);
  }

  @override
  String toString() {
    return 'TransportState(busRoutes: $busRoutes, busRealtime: $busRealtime, bikeStations: $bikeStations, trafficInfos: $trafficInfos, metroStations: $metroStations, metroRealtime: $metroRealtime, lrtStations: $lrtStations, selectedRouteId: $selectedRouteId, selectedStopId: $selectedStopId, isLoadingRoutes: $isLoadingRoutes, isLoadingRealtime: $isLoadingRealtime, isLoadingBikes: $isLoadingBikes, isLoadingTraffic: $isLoadingTraffic, isLoadingMetro: $isLoadingMetro, isLoadingLRT: $isLoadingLRT, error: $error)';
  }
}

/// @nodoc
abstract mixin class _$TransportStateCopyWith<$Res>
    implements $TransportStateCopyWith<$Res> {
  factory _$TransportStateCopyWith(
          _TransportState value, $Res Function(_TransportState) _then) =
      __$TransportStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<BusRoute> busRoutes,
      List<BusRealtime> busRealtime,
      List<BikeStation> bikeStations,
      List<TrafficInfo> trafficInfos,
      List<MetroStation> metroStations,
      List<MetroRealtime> metroRealtime,
      List<LRTStation> lrtStations,
      String? selectedRouteId,
      String? selectedStopId,
      bool isLoadingRoutes,
      bool isLoadingRealtime,
      bool isLoadingBikes,
      bool isLoadingTraffic,
      bool isLoadingMetro,
      bool isLoadingLRT,
      String? error});
}

/// @nodoc
class __$TransportStateCopyWithImpl<$Res>
    implements _$TransportStateCopyWith<$Res> {
  __$TransportStateCopyWithImpl(this._self, this._then);

  final _TransportState _self;
  final $Res Function(_TransportState) _then;

  /// Create a copy of TransportState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? busRoutes = null,
    Object? busRealtime = null,
    Object? bikeStations = null,
    Object? trafficInfos = null,
    Object? metroStations = null,
    Object? metroRealtime = null,
    Object? lrtStations = null,
    Object? selectedRouteId = freezed,
    Object? selectedStopId = freezed,
    Object? isLoadingRoutes = null,
    Object? isLoadingRealtime = null,
    Object? isLoadingBikes = null,
    Object? isLoadingTraffic = null,
    Object? isLoadingMetro = null,
    Object? isLoadingLRT = null,
    Object? error = freezed,
  }) {
    return _then(_TransportState(
      busRoutes: null == busRoutes
          ? _self._busRoutes
          : busRoutes // ignore: cast_nullable_to_non_nullable
              as List<BusRoute>,
      busRealtime: null == busRealtime
          ? _self._busRealtime
          : busRealtime // ignore: cast_nullable_to_non_nullable
              as List<BusRealtime>,
      bikeStations: null == bikeStations
          ? _self._bikeStations
          : bikeStations // ignore: cast_nullable_to_non_nullable
              as List<BikeStation>,
      trafficInfos: null == trafficInfos
          ? _self._trafficInfos
          : trafficInfos // ignore: cast_nullable_to_non_nullable
              as List<TrafficInfo>,
      metroStations: null == metroStations
          ? _self._metroStations
          : metroStations // ignore: cast_nullable_to_non_nullable
              as List<MetroStation>,
      metroRealtime: null == metroRealtime
          ? _self._metroRealtime
          : metroRealtime // ignore: cast_nullable_to_non_nullable
              as List<MetroRealtime>,
      lrtStations: null == lrtStations
          ? _self._lrtStations
          : lrtStations // ignore: cast_nullable_to_non_nullable
              as List<LRTStation>,
      selectedRouteId: freezed == selectedRouteId
          ? _self.selectedRouteId
          : selectedRouteId // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedStopId: freezed == selectedStopId
          ? _self.selectedStopId
          : selectedStopId // ignore: cast_nullable_to_non_nullable
              as String?,
      isLoadingRoutes: null == isLoadingRoutes
          ? _self.isLoadingRoutes
          : isLoadingRoutes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingRealtime: null == isLoadingRealtime
          ? _self.isLoadingRealtime
          : isLoadingRealtime // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingBikes: null == isLoadingBikes
          ? _self.isLoadingBikes
          : isLoadingBikes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingTraffic: null == isLoadingTraffic
          ? _self.isLoadingTraffic
          : isLoadingTraffic // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMetro: null == isLoadingMetro
          ? _self.isLoadingMetro
          : isLoadingMetro // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingLRT: null == isLoadingLRT
          ? _self.isLoadingLRT
          : isLoadingLRT // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
