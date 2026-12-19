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
}
