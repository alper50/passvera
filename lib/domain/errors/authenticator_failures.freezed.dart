// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authenticator_failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthenticatorFailure {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AuthenticatorFailure);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure()';
  }
}

/// @nodoc
class $AuthenticatorFailureCopyWith<$Res> {
  $AuthenticatorFailureCopyWith(
      AuthenticatorFailure _, $Res Function(AuthenticatorFailure) __);
}

/// Adds pattern-matching-related methods to [AuthenticatorFailure].
extension AuthenticatorFailurePatterns on AuthenticatorFailure {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unexpected value)? unexpected,
    TResult Function(_InvalidQr value)? invalidQr,
    TResult Function(_UnsupportedType value)? unsupportedType,
    TResult Function(_KeyAlreadyUsed value)? keyAlreadyUsed,
    TResult Function(_EmptySecret value)? emptySecret,
    TResult Function(_InvalidSecret value)? invalidSecret,
    TResult Function(_MissingName value)? missingName,
    TResult Function(_MismatchedBatch value)? mismatchedBatch,
    TResult Function(_CorruptedEntries value)? corruptedEntries,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected() when unexpected != null:
        return unexpected(_that);
      case _InvalidQr() when invalidQr != null:
        return invalidQr(_that);
      case _UnsupportedType() when unsupportedType != null:
        return unsupportedType(_that);
      case _KeyAlreadyUsed() when keyAlreadyUsed != null:
        return keyAlreadyUsed(_that);
      case _EmptySecret() when emptySecret != null:
        return emptySecret(_that);
      case _InvalidSecret() when invalidSecret != null:
        return invalidSecret(_that);
      case _MissingName() when missingName != null:
        return missingName(_that);
      case _MismatchedBatch() when mismatchedBatch != null:
        return mismatchedBatch(_that);
      case _CorruptedEntries() when corruptedEntries != null:
        return corruptedEntries(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(_Unexpected value) unexpected,
    required TResult Function(_InvalidQr value) invalidQr,
    required TResult Function(_UnsupportedType value) unsupportedType,
    required TResult Function(_KeyAlreadyUsed value) keyAlreadyUsed,
    required TResult Function(_EmptySecret value) emptySecret,
    required TResult Function(_InvalidSecret value) invalidSecret,
    required TResult Function(_MissingName value) missingName,
    required TResult Function(_MismatchedBatch value) mismatchedBatch,
    required TResult Function(_CorruptedEntries value) corruptedEntries,
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected():
        return unexpected(_that);
      case _InvalidQr():
        return invalidQr(_that);
      case _UnsupportedType():
        return unsupportedType(_that);
      case _KeyAlreadyUsed():
        return keyAlreadyUsed(_that);
      case _EmptySecret():
        return emptySecret(_that);
      case _InvalidSecret():
        return invalidSecret(_that);
      case _MissingName():
        return missingName(_that);
      case _MismatchedBatch():
        return mismatchedBatch(_that);
      case _CorruptedEntries():
        return corruptedEntries(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unexpected value)? unexpected,
    TResult? Function(_InvalidQr value)? invalidQr,
    TResult? Function(_UnsupportedType value)? unsupportedType,
    TResult? Function(_KeyAlreadyUsed value)? keyAlreadyUsed,
    TResult? Function(_EmptySecret value)? emptySecret,
    TResult? Function(_InvalidSecret value)? invalidSecret,
    TResult? Function(_MissingName value)? missingName,
    TResult? Function(_MismatchedBatch value)? mismatchedBatch,
    TResult? Function(_CorruptedEntries value)? corruptedEntries,
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected() when unexpected != null:
        return unexpected(_that);
      case _InvalidQr() when invalidQr != null:
        return invalidQr(_that);
      case _UnsupportedType() when unsupportedType != null:
        return unsupportedType(_that);
      case _KeyAlreadyUsed() when keyAlreadyUsed != null:
        return keyAlreadyUsed(_that);
      case _EmptySecret() when emptySecret != null:
        return emptySecret(_that);
      case _InvalidSecret() when invalidSecret != null:
        return invalidSecret(_that);
      case _MissingName() when missingName != null:
        return missingName(_that);
      case _MismatchedBatch() when mismatchedBatch != null:
        return mismatchedBatch(_that);
      case _CorruptedEntries() when corruptedEntries != null:
        return corruptedEntries(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(dynamic e)? unexpected,
    TResult Function()? invalidQr,
    TResult Function()? unsupportedType,
    TResult Function()? keyAlreadyUsed,
    TResult Function()? emptySecret,
    TResult Function()? invalidSecret,
    TResult Function()? missingName,
    TResult Function()? mismatchedBatch,
    TResult Function(int count)? corruptedEntries,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected() when unexpected != null:
        return unexpected(_that.e);
      case _InvalidQr() when invalidQr != null:
        return invalidQr();
      case _UnsupportedType() when unsupportedType != null:
        return unsupportedType();
      case _KeyAlreadyUsed() when keyAlreadyUsed != null:
        return keyAlreadyUsed();
      case _EmptySecret() when emptySecret != null:
        return emptySecret();
      case _InvalidSecret() when invalidSecret != null:
        return invalidSecret();
      case _MissingName() when missingName != null:
        return missingName();
      case _MismatchedBatch() when mismatchedBatch != null:
        return mismatchedBatch();
      case _CorruptedEntries() when corruptedEntries != null:
        return corruptedEntries(_that.count);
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
  TResult when<TResult extends Object?>({
    required TResult Function(dynamic e) unexpected,
    required TResult Function() invalidQr,
    required TResult Function() unsupportedType,
    required TResult Function() keyAlreadyUsed,
    required TResult Function() emptySecret,
    required TResult Function() invalidSecret,
    required TResult Function() missingName,
    required TResult Function() mismatchedBatch,
    required TResult Function(int count) corruptedEntries,
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected():
        return unexpected(_that.e);
      case _InvalidQr():
        return invalidQr();
      case _UnsupportedType():
        return unsupportedType();
      case _KeyAlreadyUsed():
        return keyAlreadyUsed();
      case _EmptySecret():
        return emptySecret();
      case _InvalidSecret():
        return invalidSecret();
      case _MissingName():
        return missingName();
      case _MismatchedBatch():
        return mismatchedBatch();
      case _CorruptedEntries():
        return corruptedEntries(_that.count);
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(dynamic e)? unexpected,
    TResult? Function()? invalidQr,
    TResult? Function()? unsupportedType,
    TResult? Function()? keyAlreadyUsed,
    TResult? Function()? emptySecret,
    TResult? Function()? invalidSecret,
    TResult? Function()? missingName,
    TResult? Function()? mismatchedBatch,
    TResult? Function(int count)? corruptedEntries,
  }) {
    final _that = this;
    switch (_that) {
      case _Unexpected() when unexpected != null:
        return unexpected(_that.e);
      case _InvalidQr() when invalidQr != null:
        return invalidQr();
      case _UnsupportedType() when unsupportedType != null:
        return unsupportedType();
      case _KeyAlreadyUsed() when keyAlreadyUsed != null:
        return keyAlreadyUsed();
      case _EmptySecret() when emptySecret != null:
        return emptySecret();
      case _InvalidSecret() when invalidSecret != null:
        return invalidSecret();
      case _MissingName() when missingName != null:
        return missingName();
      case _MismatchedBatch() when mismatchedBatch != null:
        return mismatchedBatch();
      case _CorruptedEntries() when corruptedEntries != null:
        return corruptedEntries(_that.count);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Unexpected implements AuthenticatorFailure {
  const _Unexpected(this.e);

  final dynamic e;

  /// Create a copy of AuthenticatorFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UnexpectedCopyWith<_Unexpected> get copyWith =>
      __$UnexpectedCopyWithImpl<_Unexpected>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Unexpected &&
            const DeepCollectionEquality().equals(other.e, e));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(e));

  @override
  String toString() {
    return 'AuthenticatorFailure.unexpected(e: $e)';
  }
}

/// @nodoc
abstract mixin class _$UnexpectedCopyWith<$Res>
    implements $AuthenticatorFailureCopyWith<$Res> {
  factory _$UnexpectedCopyWith(
          _Unexpected value, $Res Function(_Unexpected) _then) =
      __$UnexpectedCopyWithImpl;
  @useResult
  $Res call({dynamic e});
}

/// @nodoc
class __$UnexpectedCopyWithImpl<$Res> implements _$UnexpectedCopyWith<$Res> {
  __$UnexpectedCopyWithImpl(this._self, this._then);

  final _Unexpected _self;
  final $Res Function(_Unexpected) _then;

  /// Create a copy of AuthenticatorFailure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? e = freezed,
  }) {
    return _then(_Unexpected(
      freezed == e
          ? _self.e
          : e // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ));
  }
}

/// @nodoc

class _InvalidQr implements AuthenticatorFailure {
  const _InvalidQr();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _InvalidQr);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.invalidQr()';
  }
}

/// @nodoc

class _UnsupportedType implements AuthenticatorFailure {
  const _UnsupportedType();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _UnsupportedType);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.unsupportedType()';
  }
}

/// @nodoc

class _KeyAlreadyUsed implements AuthenticatorFailure {
  const _KeyAlreadyUsed();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _KeyAlreadyUsed);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.keyAlreadyUsed()';
  }
}

/// @nodoc

class _EmptySecret implements AuthenticatorFailure {
  const _EmptySecret();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _EmptySecret);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.emptySecret()';
  }
}

/// @nodoc

class _InvalidSecret implements AuthenticatorFailure {
  const _InvalidSecret();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _InvalidSecret);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.invalidSecret()';
  }
}

/// @nodoc

class _MissingName implements AuthenticatorFailure {
  const _MissingName();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _MissingName);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.missingName()';
  }
}

/// @nodoc

class _MismatchedBatch implements AuthenticatorFailure {
  const _MismatchedBatch();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _MismatchedBatch);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthenticatorFailure.mismatchedBatch()';
  }
}

/// @nodoc

class _CorruptedEntries implements AuthenticatorFailure {
  const _CorruptedEntries({required this.count});

  final int count;

  /// Create a copy of AuthenticatorFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CorruptedEntriesCopyWith<_CorruptedEntries> get copyWith =>
      __$CorruptedEntriesCopyWithImpl<_CorruptedEntries>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CorruptedEntries &&
            (identical(other.count, count) || other.count == count));
  }

  @override
  int get hashCode => Object.hash(runtimeType, count);

  @override
  String toString() {
    return 'AuthenticatorFailure.corruptedEntries(count: $count)';
  }
}

/// @nodoc
abstract mixin class _$CorruptedEntriesCopyWith<$Res>
    implements $AuthenticatorFailureCopyWith<$Res> {
  factory _$CorruptedEntriesCopyWith(
          _CorruptedEntries value, $Res Function(_CorruptedEntries) _then) =
      __$CorruptedEntriesCopyWithImpl;
  @useResult
  $Res call({int count});
}

/// @nodoc
class __$CorruptedEntriesCopyWithImpl<$Res>
    implements _$CorruptedEntriesCopyWith<$Res> {
  __$CorruptedEntriesCopyWithImpl(this._self, this._then);

  final _CorruptedEntries _self;
  final $Res Function(_CorruptedEntries) _then;

  /// Create a copy of AuthenticatorFailure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? count = null,
  }) {
    return _then(_CorruptedEntries(
      count: null == count
          ? _self.count
          : count // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
