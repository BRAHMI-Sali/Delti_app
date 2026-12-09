import 'package:delti_app/core/widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<bool?> _showAndTap(WidgetTester tester, String buttonLabel) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await AppConfirmDialog.show(
                  context,
                  title: 'Cancel Ticket?',
                  message: 'Do you want to cancel your ticket #148?',
                  confirmLabel: 'Yes, Cancel Ticket',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Same layout as the delete dialog.
    expect(find.text('Cancel Ticket?'), findsOneWidget);
    expect(
      find.text('Do you want to cancel your ticket #148?'),
      findsOneWidget,
    );

    await tester.tap(find.text(buttonLabel));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('confirm button resolves to true', (tester) async {
    expect(await _showAndTap(tester, 'Yes, Cancel Ticket'), isTrue);
  });

  testWidgets('cancel button resolves to false', (tester) async {
    expect(await _showAndTap(tester, 'Cancel'), isFalse);
  });
}
