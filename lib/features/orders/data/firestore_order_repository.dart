import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../domain/order.dart';
import '../domain/order_repository.dart';

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository(this._db);

  final FirebaseFirestore _db;

  Order _toOrder(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Order(
      id: doc.id,
      customerId: d['customerId'] as String,
      vendorId: d['vendorId'] as String,
      total: (d['total'] as num).toDouble(),
      status: OrderStatus.values.byName(d['status'] as String),
      riderId: d['riderId'] as String?,
      paymentStatus: (d['paymentStatus'] as String?) ?? 'unpaid',
    );
  }

  @override
  Stream<Order> watchOrder(String orderId) {
    return _db.doc('orders/$orderId').snapshots().map(_toOrder);
  }

  @override
  Stream<List<Order>> watchMyOrders(String customerId) {
    return _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(_toOrder).toList());
  }

  @override
  Stream<List<Order>> watchVendorOrders(String vendorId) {
    return _db
        .collection('orders')
        .where('vendorId', isEqualTo: vendorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(_toOrder).toList());
  }

  @override
  Future<void> setStatus(String orderId, OrderStatus status) {
    return _db.doc('orders/$orderId').update({'status': status.name});
  }
}
