import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/appearanceBloc/appearance_bloc.dart';
import 'package:passvera/application/backupSyncBloc/backup_sync_bloc.dart';
import 'package:passvera/application/lockBloc/lock_bloc.dart';
import 'package:passvera/domain/appearance_mode.dart';
import 'package:passvera/injection.dart';
import 'package:passvera/presentation/profile/profile_view.dart';

import '../application/fakes.dart';

void main() {
  late FakeLockRepository lockRepo;
  late FakeAppearanceRepository appearanceRepo;
  late FakeBackupRepository backupRepo;
  late FakeVaultChanges vaultChanges;

  setUp(() {
    lockRepo = FakeLockRepository(const Right(true), pin: '1234');
    appearanceRepo = FakeAppearanceRepository();
    backupRepo = FakeBackupRepository(enabled: false);
    vaultChanges = FakeVaultChanges();
    getIt.registerFactory<LockBloc>(() => LockBloc(lockRepo));
  });

  tearDown(getIt.reset);

  Future<void> pumpProfile(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AppearanceBloc(appearanceRepo, AppearanceMode.light),
          ),
          BlocProvider(
            create: (_) => BackupSyncBloc(backupRepo, vaultChanges),
          ),
        ],
        child: const MaterialApp(home: ProfileView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterPin(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Change PIN verifies current PIN immediately before asking for a new one',
      (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.byIcon(Icons.lock_reset_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Enter current PIN'), findsOneWidget);

    await enterPin(tester, '0000');
    expect(find.text('Enter current PIN'), findsOneWidget);
    expect(find.text('Wrong PIN'), findsOneWidget);
    expect(find.text('Enter new PIN'), findsNothing);

    await enterPin(tester, '1234');
    expect(find.text('Enter new PIN'), findsOneWidget);
  });
}
