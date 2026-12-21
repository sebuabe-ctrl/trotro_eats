import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trotro_eats/app/app.dart';
import 'package:trotro_eats/app/flavor.dart';
import 'package:trotro_eats/core/firebase/firebase_setup.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a customer signs in and reaches the menu', (tester) async {
    await setupFirebase();
    // Start signed out, even if an earlier run left Kofi signed in.
    await FirebaseAuth.instance.signOut();
    await tester.pumpWidget(
      ProviderScope(
        retry: (count, error) => null,
        child: const TroTroApp(
          config: FlavorConfig(flavor: Flavor.dev, appTitle: 'Test'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'kofi@student.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));

    // Wait for sign-in, the redirect and the first page of meals.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);
  });
}
