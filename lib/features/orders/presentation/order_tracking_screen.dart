import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/order.dart';
import 'order_providers.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  static const _labels = {
    OrderStatus.placed: 'Order placed',
    OrderStatus.preparing: 'Vendor is preparing your food',
    OrderStatus.ready: 'Ready for pickup',
    OrderStatus.onTheWay: 'Rider is on the way',
    OrderStatus.delivered: 'Delivered. Enjoy your meal!',
    OrderStatus.cancelled: 'Cancelled',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderStreamProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text('Order $orderId')),
      body: order.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (o) {
          if (o.status == OrderStatus.cancelled) {
            return const Center(child: Text('This order was cancelled.'));
          }
          return ListView(
            children: [
              for (final status in OrderStatus.values)
                if (status != OrderStatus.cancelled)
                  ListTile(
                    leading: Icon(
                      status.index <= o.status.index
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                    title: Text(_labels[status]!),
                  ),
            ],
          );
        },
      ),
    );
  }
}
