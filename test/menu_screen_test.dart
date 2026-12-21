import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trotro_eats/core/local/local_db.dart';
import 'package:trotro_eats/features/menu/data/fake_menu_repository.dart';
import 'package:trotro_eats/features/menu/presentation/menu_providers.dart';
import 'package:trotro_eats/features/menu/presentation/menu_screen.dart';
import 'package:trotro_eats/l10n/app_localizations.dart';

Widget testApp() {
  return ProviderScope(
    overrides: [
      menuRepositoryProvider.overrideWithValue(FakeMenuRepository()),
      localDbProvider.overrideWithValue(LocalDb(NativeDatabase.memory())),
    ],
    child: const MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MenuScreen(),
    ),
  );
}

void main() {
  testWidgets('shows meals and updates the cart badge', (tester) async {
    await tester.pumpWidget(testApp());

    // The fake repository waits 800 ms; let that time pass.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Jollof with Chicken'), findsOneWidget);
    expect(find.text('Sold out'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pump();

    expect(find.text('1'), findsOneWidget); // The badge label.
  });
}
