import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/phone_login_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/menu/domain/meal.dart';
import '../../features/menu/presentation/meal_detail_screen.dart';
import '../../features/menu/presentation/menu_screen.dart';
import '../../features/orders/presentation/order_history_screen.dart';
import '../../features/orders/presentation/order_tracking_screen.dart';
import '../../features/payments/presentation/payment_webview_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/location/vendor_map_screen.dart';
import '../../features/reviews/vendor_screen.dart';
import '../../features/rider/presentation/rider_home_screen.dart';
import '../../features/sms/presentation/sms_test_screen.dart';
import '../../features/vendor/presentation/meal_photos_screen.dart';
import '../../features/vendor/presentation/vendor_home_screen.dart';
import 'shell_scaffold.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final user = ValueNotifier<AppUser?>(ref.read(authStateProvider).value);
  ref.listen(authStateProvider, (_, next) => user.value = next.value);
  ref.onDispose(user.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/menu',
    refreshListenable: user,
    redirect: (context, state) {
      final u = user.value;
      final loc = state.matchedLocation;
      final atSignIn = loc == '/login' || loc == '/phone';
      if (u == null) {
        if (atSignIn) return null;
        final from = Uri.encodeComponent(state.uri.toString());
        return '/login?from=$from';
      }
      if (u.needsEmailVerification) {
        return loc == '/verify-email' ? null : '/verify-email';
      }
      if (atSignIn || loc == '/verify-email') {
        return state.uri.queryParameters['from'] ?? '/menu';
      }
      if (loc.startsWith('/vendor') && u.role != 'vendor') return '/menu';
      if (loc.startsWith('/rider') && u.role != 'rider') return '/menu';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/phone',
        builder: (context, state) => const PhoneLoginScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/vendor',
        builder: (context, state) => const VendorHomeScreen(),
        routes: [
          GoRoute(
            path: 'photos',
            builder: (context, state) => const MealPhotosScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/rider',
        builder: (context, state) => const RiderHomeScreen(),
      ),
      GoRoute(
        path: '/sms-test',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SmsTestScreen(),
      ),
      GoRoute(
        path: '/pay',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final (url, callback) = state.extra! as (String, String);
          return PaymentWebViewScreen(url: url, callbackUrl: callback);
        },
      ),
      // Cart and checkout cover the whole screen, above the tabs.
      GoRoute(
        path: '/cart',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CartScreen(),
        routes: [
          GoRoute(
            path: 'checkout',
            builder: (context, state) => const CheckoutScreen(),
          ),
        ],
      ),
      // The three tabs.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/menu',
                builder: (context, state) => const MenuScreen(),
                routes: [
                  GoRoute(
                    path: 'meal/:vendorId/:mealId',
                    // go_router 18 uses material_ui, so with
                    // flutter/material it builds pages with no
                    // transition. A MaterialPage gives the Hero a
                    // route transition to fly in.
                    pageBuilder: (context, state) => MaterialPage(
                      key: state.pageKey,
                      child: MealDetailScreen(
                        vendorId: state.pathParameters['vendorId']!,
                        mealId: state.pathParameters['mealId']!,
                        initial: state.extra as Meal?,
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'map',
                    builder: (context, state) => const VendorMapScreen(),
                  ),
                  GoRoute(
                    path: 'vendor/:vendorId',
                    builder: (context, state) => VendorScreen(
                      vendorId: state.pathParameters['vendorId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrderHistoryScreen(),
                routes: [
                  GoRoute(
                    path: ':orderId',
                    builder: (context, state) => OrderTrackingScreen(
                      orderId: state.pathParameters['orderId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
