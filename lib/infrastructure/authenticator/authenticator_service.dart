import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/authenticator_load_result.dart';
import 'package:passvera/domain/errors/authenticator_failures.dart';
import 'package:passvera/domain/otp_auth_parser.dart';
import 'package:passvera/infrastructure/keys/keys_service.dart';

@lazySingleton
class AuthenticatorService {
  AuthenticatorService(this._keysService);

  final KeysService _keysService;

  FlutterSecureStorage get _storage => _keysService.storage;

  Future<Either<AuthenticatorFailure, AuthenticatorLoadResult>>
      loadAll() async {
    try {
      final result = await _storage.readAll();
      final entries = <AuthenticatorEntry>[];
      var corruptedCount = 0;
      result.forEach((key, value) {
        if (!key.startsWith(OtpAuthParser.storagePrefix)) return;
        try {
          entries.add(AuthenticatorEntry.fromStorage(id: key, raw: value));
        } catch (_) {
          corruptedCount++;
        }
      });
      entries.sort((a, b) {
        final issuerCmp =
            a.issuer.toLowerCase().compareTo(b.issuer.toLowerCase());
        if (issuerCmp != 0) return issuerCmp;
        return a.account.toLowerCase().compareTo(b.account.toLowerCase());
      });
      return Right(
        AuthenticatorLoadResult(
          entries: entries,
          corruptedCount: corruptedCount,
        ),
      );
    } catch (e) {
      return Left(AuthenticatorFailure.unexpected(e));
    }
  }

  Future<Either<AuthenticatorFailure, List<AuthenticatorEntry>>>
      getAll() async {
    final result = await loadAll();
    return result.map((loaded) => loaded.entries);
  }

  Future<Either<AuthenticatorFailure, Unit>> addFromOtpAuthUri(
    String uri,
  ) async {
    return OtpAuthParser.parse(uri).fold(
      (failure) async => Left(failure),
      addEntry,
    );
  }

  Future<Either<AuthenticatorFailure, Unit>> addEntry(
    AuthenticatorEntry entry,
  ) async {
    if (!entry.id.startsWith(OtpAuthParser.storagePrefix)) {
      return Left(
        AuthenticatorFailure.unexpected(
          ArgumentError(
              'Entry id must start with ${OtpAuthParser.storagePrefix}'),
        ),
      );
    }
    try {
      final existing = await _storage.read(key: entry.id);
      if (existing != null) {
        return const Left(AuthenticatorFailure.keyAlreadyUsed());
      }
      await _storage.write(key: entry.id, value: entry.toStorageValue());
      return const Right(unit);
    } catch (e) {
      return Left(AuthenticatorFailure.unexpected(e));
    }
  }

  Future<Either<AuthenticatorFailure, int>> addEntries(
    List<AuthenticatorEntry> entries,
  ) async {
    try {
      var added = 0;
      for (final entry in entries) {
        if (!entry.id.startsWith(OtpAuthParser.storagePrefix)) continue;
        if (await _storage.containsKey(key: entry.id)) continue;
        await _storage.write(key: entry.id, value: entry.toStorageValue());
        added++;
      }
      return Right(added);
    } catch (e) {
      return Left(AuthenticatorFailure.unexpected(e));
    }
  }

  Future<Either<AuthenticatorFailure, Unit>> delete({
    required String id,
  }) async {
    try {
      if (!id.startsWith(OtpAuthParser.storagePrefix)) {
        return const Left(AuthenticatorFailure.invalidQr());
      }
      await _storage.delete(key: id);
      return const Right(unit);
    } catch (e) {
      return Left(AuthenticatorFailure.unexpected(e));
    }
  }
}
