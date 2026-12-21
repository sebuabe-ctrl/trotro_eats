import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/flavor.dart';
import 'features/menu/data/failing_menu_repository.dart';
import 'features/menu/presentation/menu_providers.dart';

void main() {
  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        menuRepositoryProvider.overrideWithValue(FailingMenuRepository()),
      ],
      child: const TroTroApp(
        config: FlavorConfig(flavor: Flavor.dev, appTitle: 'Error demo'),
      ),
    ),
  );
}
