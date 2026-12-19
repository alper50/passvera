import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/application/clipboardBloc/clipboard_bloc.dart';
import 'package:passvera/domain/authenticator_entry.dart';
import 'package:passvera/domain/totp_generator.dart';
import 'package:passvera/presentation/home/authenticator/authenticator_tile.dart';

import '../application/fakes.dart';

void main() {
  const entry = AuthenticatorEntry(
    id: 'totp:github%7Cme',
    issuer: 'GitHub',
    account: 'me',
    secret: 'JBSWY3DPEHPK3PXP',
  );

  String format(String code) => '${code.substring(0, 3)} ${code.substring(3)}';

  testWidgets('updates progress and flips code when shared clock crosses period',
      (tester) async {
    final t1 = DateTime.utc(2026, 1, 1, 0, 0, 29);
    final t2 = DateTime.utc(2026, 1, 1, 0, 0, 30);
    final clock = ValueNotifier<DateTime>(t1);
    addTearDown(clock.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider(
            create: (_) => ClipboardBloc(FakeClipboardRepository()),
            child: AuthenticatorTile(
              entry: entry,
              clock: clock,
              onDelete: () {},
            ),
          ),
        ),
      ),
    );

    final code1 = format(TotpGenerator.generate(entry, at: t1));
    final code2 = format(TotpGenerator.generate(entry, at: t2));
    expect(code1, isNot(code2));
    expect(find.text(code1), findsOneWidget);

    clock.value = t2;
    await tester.pump();

    expect(find.text(code2), findsOneWidget);
  });
}
