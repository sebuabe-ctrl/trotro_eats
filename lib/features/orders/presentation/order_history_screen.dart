import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'order_providers.dart';
import '../../../l10n/app_localizations.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).ordersTitle)),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No orders yet.'))
            : ListView(
                children: [
                  for (final o in list)
                    ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: Text('GHS ${o.total.toStringAsFixed(2)}'),
                      subtitle: Text(o.status.name),
                      onTap: () => context.go('/orders/${o.id}'),
                    ),
                ],
              ),
      ),
    );
  }
}
