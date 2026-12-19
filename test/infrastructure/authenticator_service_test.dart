import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/infrastructure/authenticator/authenticator_service.dart';
import 'package:passvera/infrastructure/keys/keys_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadAll returns valid entries and counts corrupted ones', () async {
    const valid = AuthenticatorEntry(
      id: 'totp:github%7Cme',
      issuer: 'GitHub',
      account: 'me',
      secret: 'JBSWY3DPEHPK3PXP',
    );
    FlutterSecureStorage.setMockInitialValues({
      valid.id: valid.toStorageValue(),
      'totp:broken%7Cone': 'not-valid-json',
      'totp:broken%7Ctwo': '[]',
    });

    final service = AuthenticatorService(KeysService());
    final result = await service.loadAll();

    expect(result.isRight(), isTrue);
    final loaded = result.getOrElse(() => throw StateError('expected right'));
    expect(loaded.entries, [valid]);
    expect(loaded.corruptedCount, 2);
    expect(loaded.hasCorrupted, isTrue);
  });
}
