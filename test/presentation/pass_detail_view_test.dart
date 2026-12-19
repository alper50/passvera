import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/clipboardBloc/clipboard_bloc.dart';
import 'package:passvera/application/lockBloc/lock_bloc.dart';
import 'package:passvera/application/passActionBloc/pass_action_bloc.dart';
import 'package:passvera/domain/application_model.dart';
import 'package:passvera/domain/errors/storage_failures.dart';
import 'package:passvera/injection.dart';
import 'package:passvera/presentation/core/route/route.dart';

import '../application/fakes.dart';

class _TestKeysRepository extends FakeKeysRepository {
  final deletedKeys = <String>[];

  @override
  Future<Either<StorageFailure, Unit>> deleteValue({
    required String appKey,
  }) async {
    deletedKeys.add(appKey);
    return const Right(unit);
  }
}

void main() {
  late _TestKeysRepository keysRepo;
  late FakeClipboardRepository clipboardRepo;

  setUp(() {
    keysRepo = _TestKeysRepository();
    clipboardRepo = FakeClipboardRepository();
    getIt
      ..registerFactory<PassActionBloc>(() => PassActionBloc(keysRepo))
      ..registerFactory<ClipboardBloc>(() => ClipboardBloc(clipboardRepo))
      ..registerFactory<LockBloc>(
        () => LockBloc(FakeLockRepository(const Right(true))),
      );
  });

  tearDown(getIt.reset);

  testWidgets('updates in place on edit and pops with true on back',
      (tester) async {
    const initial = ApplicationModel(
      key: 'Gmail',
      value: 'old-pass',
      tag: 'Personal',
    );
    final router = MyRouter();
    bool? popResult;

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(
          deepLinkBuilder: (_) => const DeepLink([LockRoute()]),
        ),
      ),
    );
    // Replace initial stack with a lightweight host page using router directly.
    final hostFuture = router.push<bool>(PassDetailRoute(model: initial));
    hostFuture.then((value) => popResult = value);
    await tester.pumpAndSettle();

    expect(find.text('Gmail'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Gmail Work');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Still on PassDetailView with updated title.
    expect(find.text('Gmail Work'), findsOneWidget);
    expect(keysRepo.updateCalls.single.key, 'Gmail Work');

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    expect(popResult, isTrue);
  });
}
