import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/result.dart';
import '../../cart/domain/cart_item.dart';
import '../domain/order_service.dart';

class FirestoreOrderService implements OrderService {
  FirestoreOrderService(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Future<String> placeOrder({
    required List<CartItem> items,
    required String deliverTo,
  }) async {
    final uid = _auth.currentUser!.uid;
    final vendorId = items.first.meal.vendorId;
    final orderRef = _db.collection('orders').doc();

    await _db.runTransaction((tx) async {
      // 1. Read every meal first.
      final refs = [
        for (final i in items)
          _db.doc('vendors/$vendorId/meals/${i.meal.id}'),
      ];
      final snaps = [for (final r in refs) await tx.get(r)];

      // 2. Check the portions.
      for (var k = 0; k < items.length; k++) {
        final left = (snaps[k].data()?['portionsLeft'] as int?) ?? 0;
        if (left < items[k].quantity) {
          throw AppException(
            'Sorry, ${items[k].meal.name} has only $left left.',
          );
        }
      }

      // 3. Write: lower the portions and create the order.
      for (var k = 0; k < items.length; k++) {
        tx.update(refs[k], {
          'portionsLeft': FieldValue.increment(-items[k].quantity),
        });
      }
      tx.set(orderRef, {
        'customerId': uid,
        'vendorId': vendorId,
        'deliverTo': deliverTo,
        'status': 'placed',
        'total': items.fold<double>(0, (s, i) => s + i.subtotal),
        'items': [
          for (final i in items)
            {
              'mealId': i.meal.id,
              'name': i.meal.name,
              'price': i.meal.price,
              'quantity': i.quantity,
            },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    return orderRef.id;
  }
}
