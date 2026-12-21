import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';

final _db = FirebaseFirestore.instance;

final riderAvailableProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, uid) => _db
      .doc('riders/$uid')
      .snapshots()
      .map((d) => (d.data()?['available'] as bool?) ?? false),
);

final riderOrdersProvider = StreamProvider.autoDispose
    .family<List<String>, String>(
      (ref, uid) => _db
          .collection('orders')
          .where('riderId', isEqualTo: uid)
          .snapshots()
          .map((s) => [for (final d in s.docs) d.id]),
    );

class RiderHomeScreen extends ConsumerWidget {
  const RiderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).value!.uid;
    final available = ref.watch(riderAvailableProvider(uid)).value;
    final orderIds = ref.watch(riderOrdersProvider(uid)).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Rider')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('I am available for deliveries'),
            value: available ?? false,
            onChanged: (on) => _db.doc('riders/$uid').set({'available': on}),
          ),
          for (final id in orderIds) _RiderOrderTile(orderId: id),
        ],
      ),
    );
  }
}

class _RiderOrderTile extends ConsumerWidget {
  const _RiderOrderTile({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderStreamProvider(orderId)).value;
    if (order == null) return const SizedBox.shrink();
    final repo = ref.read(orderRepositoryProvider);
    final next = switch (order.status) {
      OrderStatus.ready => OrderStatus.onTheWay,
      OrderStatus.onTheWay => OrderStatus.delivered,
      _ => null,
    };
    return ListTile(
      title: Text('Order ${orderId.substring(0, 6)}'),
      subtitle: Text(order.status.name),
      leading: IconButton(
        icon: const Icon(Icons.qr_code),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Show this to the vendor'),
            content: SizedBox(
              width: 220,
              height: 220,
              child: QrImageView(data: 'trotro:pickup:$orderId'),
            ),
          ),
        ),
      ),
      trailing: next == null
          ? null
          : FilledButton(
              onPressed: () => repo.setStatus(orderId, next),
              child: Text(
                next == OrderStatus.onTheWay ? 'Picked up' : 'Delivered',
              ),
            ),
    );
  }
}
