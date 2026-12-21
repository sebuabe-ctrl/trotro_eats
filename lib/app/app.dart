import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/connectivity.dart';
import '../core/router/app_router.dart';
import '../features/checkout/data/order_outbox.dart';
import '../features/notifications/notification_feed.dart';
import '../features/notifications/notification_service.dart';
import '../l10n/app_localizations.dart';
import 'flavor.dart';
import 'locale.dart';
import 'theme.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

class TroTroApp extends ConsumerWidget {
  const TroTroApp({super.key, required this.config});

  final FlavorConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(unreadNotificationsProvider, (previous, next) {
      final service = ref.read(notificationServiceProvider);
      for (final doc in next.value ?? const <NotificationDoc>[]) {
        final data = doc.data();
        service.showOrderUpdate(
          id: doc.id.hashCode,
          body: data['body'] as String? ?? 'Your order changed.',
          orderId: data['orderId'] as String,
        );
        doc.reference.update({'read': true});
      }
    });
    ref.listen(onlineProvider, (previous, next) async {
      final wasOffline = previous?.value == false;
      if (next.value == true && wasOffline) {
        final sent = await ref.read(orderOutboxProvider).sendAll();
        if (sent > 0) {
          messengerKey.currentState?.showSnackBar(
            SnackBar(content: Text('Back online. $sent saved order(s) sent.')),
          );
        }
      }
    });
    final app = MaterialApp.router(
      title: config.appTitle,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        TwiFallbackDelegate<MaterialLocalizations>(
          GlobalMaterialLocalizations.delegate,
        ),
        TwiFallbackDelegate<CupertinoLocalizations>(
          GlobalCupertinoLocalizations.delegate,
        ),
        TwiFallbackDelegate<WidgetsLocalizations>(
          GlobalWidgetsLocalizations.delegate,
        ),
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: messengerKey,
      builder: (context, child) => _OfflineBanner(child: child!),
    );
    if (!config.isDev) return app;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Banner(
        message: 'DEV',
        location: BannerLocation.topEnd,
        child: app,
      ),
    );
  }
}

class _OfflineBanner extends ConsumerWidget {
  const _OfflineBanner({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final show = !online || pending > 0;
    return Column(
      children: [
        if (show)
          Material(
            color: online ? Colors.amber.shade100 : Colors.grey.shade800,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Icon(
                      online ? Icons.sync : Icons.cloud_off,
                      color: online ? Colors.black87 : Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        online
                            ? '$pending order(s) waiting to send'
                            : AppLocalizations.of(context).offline,
                        style: TextStyle(
                          color: online ? Colors.black87 : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        // The banner already covers the status bar, so the screens
        // below must not add that space again.
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: show,
            child: child,
          ),
        ),
      ],
    );
  }
}
