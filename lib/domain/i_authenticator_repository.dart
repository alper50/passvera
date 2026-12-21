import 'package:dartz/dartz.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/authenticator_load_result.dart';
import 'package:passvera/domain/errors/authenticator_failures.dart';

abstract class IAuthenticatorRepository {
  Future<Either<AuthenticatorFailure, List<AuthenticatorEntry>>> getAll();

  /// Loads valid entries and reports how many stored TOTP entries were
  /// unreadable instead of silently dropping them.
  Future<Either<AuthenticatorFailure, AuthenticatorLoadResult>> loadAll();

  Future<Either<AuthenticatorFailure, Unit>> addFromOtpAuthUri(String uri);

  /// Saves a single [entry]; fails with `keyAlreadyUsed` if its id exists.
  Future<Either<AuthenticatorFailure, Unit>> addEntry(AuthenticatorEntry entry);

  Future<Either<AuthenticatorFailure, Unit>> delete({required String id});

  /// Saves [entries], skipping ids that already exist. Right = number added.
  Future<Either<AuthenticatorFailure, int>> addEntries(
    List<AuthenticatorEntry> entries,
  );
}
