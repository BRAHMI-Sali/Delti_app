import 'package:delti_app/features/provider/presentation/screens/provider_service_screen.dart';
import 'package:delti_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('provider Log Out navigates to login and clears the stack', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {'/login': (_) => const Scaffold(body: Text('LOGIN_SCREEN'))},
        home: ProviderServiceScreen(
          service: {'name': "Poste d'Isser", 'isOpen': true, 'openCounters': 1},
          provider: {'email': 'manager@poste.dz'},
          visitors: const [],
          onChanged: () {},
        ),
      ),
    );

    expect(find.text('LOGIN_SCREEN'), findsNothing);

    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    // Should land on Login, not just pop.
    expect(find.text('LOGIN_SCREEN'), findsOneWidget);
    expect(find.text('Log Out'), findsNothing);
  });
}
