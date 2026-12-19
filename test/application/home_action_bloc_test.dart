import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/homeActionBloc/home_action_bloc.dart';
import 'package:passvera/domain/errors/storage_failures.dart';
import 'package:passvera/domain/tag_palette.dart';

import 'fakes.dart';

void main() {
  test('trims key and tag before saving', () async {
    final repository = FakeKeysRepository();
    final bloc = HomeActionBloc(repository);
    addTearDown(bloc.close);

    bloc.add(
      const HomeActionEvent.encryptValue(
        appKey: '  GitHub  ',
        appValue: 'secret',
        tag: '  Work  ',
        colorValue: TagPalette.defaultColorValue,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(repository.encryptCalls.single.key, 'GitHub');
    expect(repository.encryptCalls.single.tag, 'Work');
  });

  test('rejects whitespace-only key without touching storage', () async {
    final repository = FakeKeysRepository();
    final bloc = HomeActionBloc(repository);
    addTearDown(bloc.close);

    bloc.add(
      const HomeActionEvent.encryptValue(
        appKey: '   ',
        appValue: 'secret',
        tag: 'Work',
        colorValue: TagPalette.defaultColorValue,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(repository.encryptCalls, isEmpty);
    expect(
      bloc.state.verifyFailureOrSuccess,
      some(const Left<StorageFailure, Unit>(StorageFailure.emptyKey())),
    );
  });
}
