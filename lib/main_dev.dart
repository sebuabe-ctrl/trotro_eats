import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/flavor.dart';
import 'core/firebase/firebase_setup.dart';
import 'core/router/app_router.dart';
import 'features/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupFirebase();

  final container = ProviderContainer(retry: (count, error) => null);
  final notifications = container.read(notificationServiceProvider);

  void openOrder(String? orderId) {
    if (orderId == null) return;
    container.read(routerProvider).go('/orders/$orderId');
  }

  await notifications.init(openOrder);
  await notifications.requestPermission();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TroTroApp(
        config: FlavorConfig(
          flavor: Flavor.dev,
          appTitle: 'TroTro Eats Dev',
        ),
      ),
    ),
  );

  // If a notification tap started the app, open that order.
  openOrder(await notifications.launchPayload());
}
