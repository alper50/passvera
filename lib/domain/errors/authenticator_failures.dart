import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_failures.freezed.dart';

@freezed
sealed class AuthenticatorFailure with _$AuthenticatorFailure {
  const factory AuthenticatorFailure.unexpected(dynamic e) = _Unexpected;
  const factory AuthenticatorFailure.invalidQr() = _InvalidQr;
  const factory AuthenticatorFailure.unsupportedType() = _UnsupportedType;
  const factory AuthenticatorFailure.keyAlreadyUsed() = _KeyAlreadyUsed;
  const factory AuthenticatorFailure.emptySecret() = _EmptySecret;

  /// A hand-typed setup key that is not Base32.
  const factory AuthenticatorFailure.invalidSecret() = _InvalidSecret;

  /// A hand-typed entry with neither a service nor an account name.
  const factory AuthenticatorFailure.missingName() = _MissingName;

  /// A Google Authenticator export QR from a different export than the ones
  /// already scanned.
  const factory AuthenticatorFailure.mismatchedBatch() = _MismatchedBatch;

  /// One or more stored TOTP entries could not be decoded.
  const factory AuthenticatorFailure.corruptedEntries({required int count}) =
      _CorruptedEntries;
}
