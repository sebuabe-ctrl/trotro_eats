import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'cart_controller.dart';
import '../../../l10n/app_localizations.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final cart = ref.read(cartProvider.notifier);

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).cartTitle)),
        body: Center(child: Text(AppLocalizations.of(context).cartEmpty)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).cartTitle)),
      body: ListView(
        children: [
          for (final item in items)
            ListTile(
              title: Text(item.meal.name),
              subtitle: Text('GHS ${item.subtotal.toStringAsFixed(2)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () => cart.remove(item.meal),
                  ),
                  Text('${item.quantity}'),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => cart.add(item.meal),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => context.push('/cart/checkout'),
          child: Text('Checkout  GHS ${total.toStringAsFixed(2)}'),
        ),
      ),
    );
  }
}
