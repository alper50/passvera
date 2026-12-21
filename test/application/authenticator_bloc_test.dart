import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/authenticatorBloc/authenticator_bloc.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/errors/authenticator_failures.dart';

import 'fakes.dart';

void main() {
  test('keeps valid entries usable while reporting corrupted ones', () async {
    const valid = AuthenticatorEntry(
      id: 'totp:github%7Cme',
      issuer: 'GitHub',
      account: 'me',
      secret: 'JBSWY3DPEHPK3PXP',
    );
    final bloc = AuthenticatorBloc(
      FakeAuthenticatorRepository(const [valid], corruptedCount: 1),
    );
    addTearDown(bloc.close);

    bloc.add(const AuthenticatorEvent.loadAll());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.entries, [valid]);
    expect(
      bloc.state.loadFailureOrSuccess,
      some(
        const Left<AuthenticatorFailure, List<AuthenticatorEntry>>(
          AuthenticatorFailure.corruptedEntries(count: 1),
        ),
      ),
    );
  });

  group('addManual', () {
    test('saves a hand-typed key and reports success', () async {
      final repository = FakeAuthenticatorRepository(const []);
      final bloc = AuthenticatorBloc(repository);
      addTearDown(bloc.close);

      bloc.add(
        const AuthenticatorEvent.addManual(
          issuer: 'GitHub',
          account: 'me',
          secret: 'jbsw y3dp ehpk 3pxp',
          digits: 8,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(repository.saved, hasLength(1));
      expect(repository.saved.single.secret, 'JBSWY3DPEHPK3PXP');
      expect(repository.saved.single.digits, 8);
      expect(
        bloc.state.addFailureOrSuccess,
        some(const Right<AuthenticatorFailure, Unit>(unit)),
      );
      expect(bloc.state.isLoading, isFalse);
    });

    test('reports an invalid key without saving', () async {
      final repository = FakeAuthenticatorRepository(const []);
      final bloc = AuthenticatorBloc(repository);
      addTearDown(bloc.close);

      bloc.add(
        const AuthenticatorEvent.addManual(
          issuer: 'GitHub',
          account: 'me',
          secret: 'not base32!',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(repository.saved, isEmpty);
      expect(
        bloc.state.addFailureOrSuccess,
        some(
          const Left<AuthenticatorFailure, Unit>(
            AuthenticatorFailure.invalidSecret(),
          ),
        ),
      );
    });

    test('reports an account that is already added', () async {
      const existing = AuthenticatorEntry(
        id: 'totp:github%7Cme',
        issuer: 'GitHub',
        account: 'me',
        secret: 'JBSWY3DPEHPK3PXP',
      );
      final bloc = AuthenticatorBloc(
        FakeAuthenticatorRepository(const [existing]),
      );
      addTearDown(bloc.close);

      bloc.add(
        const AuthenticatorEvent.addManual(
          issuer: 'github',
          account: 'ME',
          secret: 'JBSWY3DP',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state.addFailureOrSuccess,
        some(
          const Left<AuthenticatorFailure, Unit>(
            AuthenticatorFailure.keyAlreadyUsed(),
          ),
        ),
      );
    });
  });
}
