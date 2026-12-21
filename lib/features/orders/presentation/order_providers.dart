import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/firestore_order_repository.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => FirestoreOrderRepository(FirebaseFirestore.instance),
);

final orderStreamProvider = StreamProvider.autoDispose.family<Order, String>(
  (ref, orderId) => ref.watch(orderRepositoryProvider).watchOrder(orderId),
);

final myOrdersProvider = StreamProvider<List<Order>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(orderRepositoryProvider).watchMyOrders(uid);
});

final vendorOrdersProvider = StreamProvider<List<Order>>((ref) {
  final vendorId = ref.watch(authStateProvider).value?.vendorId;
  if (vendorId == null) return const Stream.empty();
  return ref.watch(orderRepositoryProvider).watchVendorOrders(vendorId);
});
