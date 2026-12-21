import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/presentation/cart_controller.dart';
import '../data/functions_order_service.dart';
import '../domain/order_service.dart';

final orderServiceProvider = Provider<OrderService>(
  (ref) => FunctionsOrderService(FirebaseFunctions.instance),
);

class CheckoutController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<void> placeOrder(String deliverTo) async {
    final items = ref.read(cartProvider);
    final service = ref.read(orderServiceProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => service.placeOrder(items: items, deliverTo: deliverTo),
    );
    // After an error, Riverpod 3 still keeps the previous value.
    final orderId = state.hasError ? null : state.value;
    if (orderId != null) {
      ref.read(cartProvider.notifier).clear();
    }
  }
}

final checkoutProvider = AsyncNotifierProvider<CheckoutController, String?>(
  CheckoutController.new,
);
