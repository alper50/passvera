import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/presentation/core/widgets/form_dialog.dart';

void main() {
  testWidgets('generator options panel configures length and character sets',
      (tester) async {
    String? savedPassword;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showFormDialog(
                context: context,
                onPressed: ({
                  required appKey,
                  required appValue,
                  required tag,
                  required colorValue,
                }) {
                  savedPassword = appValue;
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Length'), findsNothing);

    await tester.tap(find.byTooltip('Generator options'));
    await tester.pumpAndSettle();

    expect(find.text('Length'), findsOneWidget);
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('!@#'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('!@#'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(savedPassword, isNotNull);
    expect(savedPassword, hasLength(16));
    expect(savedPassword, matches(RegExp(r'^[A-Za-z0-9]+$')));
  });
}
