import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';
import '../../payments/data/payment_repository.dart';

class VendorHomeScreen extends ConsumerWidget {
  const VendorHomeScreen({super.key});

  OrderStatus? _next(OrderStatus s) => switch (s) {
        OrderStatus.placed => OrderStatus.preparing,
        OrderStatus.preparing => OrderStatus.ready,
        _ => null, // Riders take it from "ready".
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(vendorOrdersProvider);
    final repo = ref.read(orderRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor orders'),
        actions: [
          TextButton(
            onPressed: () => context.push('/vendor/photos'),
            child: const Text('Meal photos'),
          ),
        ],
      ),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => ListView(
          children: [
            for (final o in list)
              ListTile(
                title: Text('Order ${o.id.substring(0, 6)}'),
                subtitle: Text('${o.status.name}, ${o.paymentStatus}'),
                leading: o.paymentStatus == 'paid'
                    ? IconButton(
                        tooltip: 'Refund',
                        icon: const Icon(Icons.undo),
                        onPressed: () => ref
                            .read(paymentRepositoryProvider)
                            .refund(o.id),
                      )
                    : null,
                trailing: _next(o.status) == null
                    ? null
                    : FilledButton(
                        onPressed: () =>
                            repo.setStatus(o.id, _next(o.status)!),
                        child: Text(_next(o.status)!.name),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
