part of 'authenticator_bloc.dart';

@freezed
sealed class AuthenticatorEvent with _$AuthenticatorEvent {
  const factory AuthenticatorEvent.loadAll() = _LoadAll;
  const factory AuthenticatorEvent.addFromUri({required String uri}) =
      _AddFromUri;

  /// A setup key typed by hand instead of scanned.
  const factory AuthenticatorEvent.addManual({
    required String issuer,
    required String account,
    required String secret,
    @Default(6) int digits,
    @Default(30) int period,
    @Default(TotpAlgorithm.sha1) TotpAlgorithm algorithm,
  }) = _AddManual;
  const factory AuthenticatorEvent.delete({required String id}) = _Delete;
  const factory AuthenticatorEvent.clearMessages() = _ClearMessages;
}
