// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'environment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Value {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ValueCopyWith<$Res> {
  factory $ValueCopyWith(Value value, $Res Function(Value) then) =
      _$ValueCopyWithImpl<$Res, Value>;
}

/// @nodoc
class _$ValueCopyWithImpl<$Res, $Val extends Value>
    implements $ValueCopyWith<$Res> {
  _$ValueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$Value_IntImplCopyWith<$Res> {
  factory _$$Value_IntImplCopyWith(
          _$Value_IntImpl value, $Res Function(_$Value_IntImpl) then) =
      __$$Value_IntImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int field0});
}

/// @nodoc
class __$$Value_IntImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_IntImpl>
    implements _$$Value_IntImplCopyWith<$Res> {
  __$$Value_IntImplCopyWithImpl(
      _$Value_IntImpl _value, $Res Function(_$Value_IntImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? field0 = null,
  }) {
    return _then(_$Value_IntImpl(
      null == field0
          ? _value.field0
          : field0 // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$Value_IntImpl extends Value_Int {
  const _$Value_IntImpl(this.field0) : super._();

  @override
  final int field0;

  @override
  String toString() {
    return 'Value.int(field0: $field0)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_IntImpl &&
            (identical(other.field0, field0) || other.field0 == field0));
  }

  @override
  int get hashCode => Object.hash(runtimeType, field0);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_IntImplCopyWith<_$Value_IntImpl> get copyWith =>
      __$$Value_IntImplCopyWithImpl<_$Value_IntImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return int(field0);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return int?.call(field0);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (int != null) {
      return int(field0);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return int(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return int?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (int != null) {
      return int(this);
    }
    return orElse();
  }
}

abstract class Value_Int extends Value {
  const factory Value_Int(final int field0) = _$Value_IntImpl;
  const Value_Int._() : super._();

  int get field0;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_IntImplCopyWith<_$Value_IntImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Value_FloatImplCopyWith<$Res> {
  factory _$$Value_FloatImplCopyWith(
          _$Value_FloatImpl value, $Res Function(_$Value_FloatImpl) then) =
      __$$Value_FloatImplCopyWithImpl<$Res>;
  @useResult
  $Res call({double field0});
}

/// @nodoc
class __$$Value_FloatImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_FloatImpl>
    implements _$$Value_FloatImplCopyWith<$Res> {
  __$$Value_FloatImplCopyWithImpl(
      _$Value_FloatImpl _value, $Res Function(_$Value_FloatImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? field0 = null,
  }) {
    return _then(_$Value_FloatImpl(
      null == field0
          ? _value.field0
          : field0 // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$Value_FloatImpl extends Value_Float {
  const _$Value_FloatImpl(this.field0) : super._();

  @override
  final double field0;

  @override
  String toString() {
    return 'Value.float(field0: $field0)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_FloatImpl &&
            (identical(other.field0, field0) || other.field0 == field0));
  }

  @override
  int get hashCode => Object.hash(runtimeType, field0);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_FloatImplCopyWith<_$Value_FloatImpl> get copyWith =>
      __$$Value_FloatImplCopyWithImpl<_$Value_FloatImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return float(field0);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return float?.call(field0);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (float != null) {
      return float(field0);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return float(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return float?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (float != null) {
      return float(this);
    }
    return orElse();
  }
}

abstract class Value_Float extends Value {
  const factory Value_Float(final double field0) = _$Value_FloatImpl;
  const Value_Float._() : super._();

  double get field0;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_FloatImplCopyWith<_$Value_FloatImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Value_StringImplCopyWith<$Res> {
  factory _$$Value_StringImplCopyWith(
          _$Value_StringImpl value, $Res Function(_$Value_StringImpl) then) =
      __$$Value_StringImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String field0});
}

/// @nodoc
class __$$Value_StringImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_StringImpl>
    implements _$$Value_StringImplCopyWith<$Res> {
  __$$Value_StringImplCopyWithImpl(
      _$Value_StringImpl _value, $Res Function(_$Value_StringImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? field0 = null,
  }) {
    return _then(_$Value_StringImpl(
      null == field0
          ? _value.field0
          : field0 // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$Value_StringImpl extends Value_String {
  const _$Value_StringImpl(this.field0) : super._();

  @override
  final String field0;

  @override
  String toString() {
    return 'Value.string(field0: $field0)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_StringImpl &&
            (identical(other.field0, field0) || other.field0 == field0));
  }

  @override
  int get hashCode => Object.hash(runtimeType, field0);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_StringImplCopyWith<_$Value_StringImpl> get copyWith =>
      __$$Value_StringImplCopyWithImpl<_$Value_StringImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return string(field0);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return string?.call(field0);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (string != null) {
      return string(field0);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return string(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return string?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (string != null) {
      return string(this);
    }
    return orElse();
  }
}

abstract class Value_String extends Value {
  const factory Value_String(final String field0) = _$Value_StringImpl;
  const Value_String._() : super._();

  String get field0;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_StringImplCopyWith<_$Value_StringImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Value_BoolImplCopyWith<$Res> {
  factory _$$Value_BoolImplCopyWith(
          _$Value_BoolImpl value, $Res Function(_$Value_BoolImpl) then) =
      __$$Value_BoolImplCopyWithImpl<$Res>;
  @useResult
  $Res call({bool field0});
}

/// @nodoc
class __$$Value_BoolImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_BoolImpl>
    implements _$$Value_BoolImplCopyWith<$Res> {
  __$$Value_BoolImplCopyWithImpl(
      _$Value_BoolImpl _value, $Res Function(_$Value_BoolImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? field0 = null,
  }) {
    return _then(_$Value_BoolImpl(
      null == field0
          ? _value.field0
          : field0 // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$Value_BoolImpl extends Value_Bool {
  const _$Value_BoolImpl(this.field0) : super._();

  @override
  final bool field0;

  @override
  String toString() {
    return 'Value.bool(field0: $field0)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_BoolImpl &&
            (identical(other.field0, field0) || other.field0 == field0));
  }

  @override
  int get hashCode => Object.hash(runtimeType, field0);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_BoolImplCopyWith<_$Value_BoolImpl> get copyWith =>
      __$$Value_BoolImplCopyWithImpl<_$Value_BoolImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return bool(field0);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return bool?.call(field0);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (bool != null) {
      return bool(field0);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return bool(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return bool?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (bool != null) {
      return bool(this);
    }
    return orElse();
  }
}

abstract class Value_Bool extends Value {
  const factory Value_Bool(final bool field0) = _$Value_BoolImpl;
  const Value_Bool._() : super._();

  bool get field0;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_BoolImplCopyWith<_$Value_BoolImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Value_NullImplCopyWith<$Res> {
  factory _$$Value_NullImplCopyWith(
          _$Value_NullImpl value, $Res Function(_$Value_NullImpl) then) =
      __$$Value_NullImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$Value_NullImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_NullImpl>
    implements _$$Value_NullImplCopyWith<$Res> {
  __$$Value_NullImplCopyWithImpl(
      _$Value_NullImpl _value, $Res Function(_$Value_NullImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$Value_NullImpl extends Value_Null {
  const _$Value_NullImpl() : super._();

  @override
  String toString() {
    return 'Value.null_()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$Value_NullImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return null_();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return null_?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (null_ != null) {
      return null_();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return null_(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return null_?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (null_ != null) {
      return null_(this);
    }
    return orElse();
  }
}

abstract class Value_Null extends Value {
  const factory Value_Null() = _$Value_NullImpl;
  const Value_Null._() : super._();
}

/// @nodoc
abstract class _$$Value_ArrayImplCopyWith<$Res> {
  factory _$$Value_ArrayImplCopyWith(
          _$Value_ArrayImpl value, $Res Function(_$Value_ArrayImpl) then) =
      __$$Value_ArrayImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<Value> field0});
}

/// @nodoc
class __$$Value_ArrayImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_ArrayImpl>
    implements _$$Value_ArrayImplCopyWith<$Res> {
  __$$Value_ArrayImplCopyWithImpl(
      _$Value_ArrayImpl _value, $Res Function(_$Value_ArrayImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? field0 = null,
  }) {
    return _then(_$Value_ArrayImpl(
      null == field0
          ? _value._field0
          : field0 // ignore: cast_nullable_to_non_nullable
              as List<Value>,
    ));
  }
}

/// @nodoc

class _$Value_ArrayImpl extends Value_Array {
  const _$Value_ArrayImpl(final List<Value> field0)
      : _field0 = field0,
        super._();

  final List<Value> _field0;
  @override
  List<Value> get field0 {
    if (_field0 is EqualUnmodifiableListView) return _field0;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_field0);
  }

  @override
  String toString() {
    return 'Value.array(field0: $field0)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_ArrayImpl &&
            const DeepCollectionEquality().equals(other._field0, _field0));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_field0));

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_ArrayImplCopyWith<_$Value_ArrayImpl> get copyWith =>
      __$$Value_ArrayImplCopyWithImpl<_$Value_ArrayImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return array(field0);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return array?.call(field0);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (array != null) {
      return array(field0);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return array(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return array?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (array != null) {
      return array(this);
    }
    return orElse();
  }
}

abstract class Value_Array extends Value {
  const factory Value_Array(final List<Value> field0) = _$Value_ArrayImpl;
  const Value_Array._() : super._();

  List<Value> get field0;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_ArrayImplCopyWith<_$Value_ArrayImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Value_FunctionImplCopyWith<$Res> {
  factory _$$Value_FunctionImplCopyWith(_$Value_FunctionImpl value,
          $Res Function(_$Value_FunctionImpl) then) =
      __$$Value_FunctionImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String name, List<String> params, int bodyIndex});
}

/// @nodoc
class __$$Value_FunctionImplCopyWithImpl<$Res>
    extends _$ValueCopyWithImpl<$Res, _$Value_FunctionImpl>
    implements _$$Value_FunctionImplCopyWith<$Res> {
  __$$Value_FunctionImplCopyWithImpl(
      _$Value_FunctionImpl _value, $Res Function(_$Value_FunctionImpl) _then)
      : super(_value, _then);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? params = null,
    Object? bodyIndex = null,
  }) {
    return _then(_$Value_FunctionImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      params: null == params
          ? _value._params
          : params // ignore: cast_nullable_to_non_nullable
              as List<String>,
      bodyIndex: null == bodyIndex
          ? _value.bodyIndex
          : bodyIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$Value_FunctionImpl extends Value_Function {
  const _$Value_FunctionImpl(
      {required this.name,
      required final List<String> params,
      required this.bodyIndex})
      : _params = params,
        super._();

  @override
  final String name;
  final List<String> _params;
  @override
  List<String> get params {
    if (_params is EqualUnmodifiableListView) return _params;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_params);
  }

  /// Index into the program's statement list where the function body lives.
  /// The actual body is looked up from the AST during execution.
  @override
  final int bodyIndex;

  @override
  String toString() {
    return 'Value.function(name: $name, params: $params, bodyIndex: $bodyIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Value_FunctionImpl &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(other._params, _params) &&
            (identical(other.bodyIndex, bodyIndex) ||
                other.bodyIndex == bodyIndex));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name,
      const DeepCollectionEquality().hash(_params), bodyIndex);

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Value_FunctionImplCopyWith<_$Value_FunctionImpl> get copyWith =>
      __$$Value_FunctionImplCopyWithImpl<_$Value_FunctionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int field0) int,
    required TResult Function(double field0) float,
    required TResult Function(String field0) string,
    required TResult Function(bool field0) bool,
    required TResult Function() null_,
    required TResult Function(List<Value> field0) array,
    required TResult Function(String name, List<String> params, int bodyIndex)
        function,
  }) {
    return function(name, params, bodyIndex);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int field0)? int,
    TResult? Function(double field0)? float,
    TResult? Function(String field0)? string,
    TResult? Function(bool field0)? bool,
    TResult? Function()? null_,
    TResult? Function(List<Value> field0)? array,
    TResult? Function(String name, List<String> params, int bodyIndex)?
        function,
  }) {
    return function?.call(name, params, bodyIndex);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int field0)? int,
    TResult Function(double field0)? float,
    TResult Function(String field0)? string,
    TResult Function(bool field0)? bool,
    TResult Function()? null_,
    TResult Function(List<Value> field0)? array,
    TResult Function(String name, List<String> params, int bodyIndex)? function,
    required TResult orElse(),
  }) {
    if (function != null) {
      return function(name, params, bodyIndex);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(Value_Int value) int,
    required TResult Function(Value_Float value) float,
    required TResult Function(Value_String value) string,
    required TResult Function(Value_Bool value) bool,
    required TResult Function(Value_Null value) null_,
    required TResult Function(Value_Array value) array,
    required TResult Function(Value_Function value) function,
  }) {
    return function(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(Value_Int value)? int,
    TResult? Function(Value_Float value)? float,
    TResult? Function(Value_String value)? string,
    TResult? Function(Value_Bool value)? bool,
    TResult? Function(Value_Null value)? null_,
    TResult? Function(Value_Array value)? array,
    TResult? Function(Value_Function value)? function,
  }) {
    return function?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(Value_Int value)? int,
    TResult Function(Value_Float value)? float,
    TResult Function(Value_String value)? string,
    TResult Function(Value_Bool value)? bool,
    TResult Function(Value_Null value)? null_,
    TResult Function(Value_Array value)? array,
    TResult Function(Value_Function value)? function,
    required TResult orElse(),
  }) {
    if (function != null) {
      return function(this);
    }
    return orElse();
  }
}

abstract class Value_Function extends Value {
  const factory Value_Function(
      {required final String name,
      required final List<String> params,
      required final int bodyIndex}) = _$Value_FunctionImpl;
  const Value_Function._() : super._();

  String get name;
  List<String> get params;

  /// Index into the program's statement list where the function body lives.
  /// The actual body is looked up from the AST during execution.
  int get bodyIndex;

  /// Create a copy of Value
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Value_FunctionImplCopyWith<_$Value_FunctionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
