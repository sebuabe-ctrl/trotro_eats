import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_db.dart';
import '../../cart/domain/cart_item.dart';

class OrderOutbox {
  OrderOutbox(this._db, this._functions);

  final LocalDb _db;
  final FirebaseFunctions _functions;
  bool _sending = false;

  Future<void> queue(List<CartItem> items, String deliverTo) {
    final payload = jsonEncode({
      'vendorId': items.first.meal.vendorId,
      'deliverTo': deliverTo,
      'items': [
        for (final i in items)
          {'mealId': i.meal.id, 'quantity': i.quantity},
      ],
    });
    return _db
        .into(_db.pendingOrders)
        .insert(PendingOrdersCompanion.insert(payload: payload));
  }

  Stream<int> watchCount() {
    final count = _db.pendingOrders.id.count();
    final query = _db.selectOnly(_db.pendingOrders)..addColumns([count]);
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  /// Returns how many queued orders were sent.
  Future<int> sendAll() async {
    if (_sending) return 0;
    _sending = true;
    var sent = 0;
    try {
      final rows = await _db.select(_db.pendingOrders).get();
      for (final row in rows) {
        try {
          await _functions
              .httpsCallable('placeOrder')
              .call<dynamic>(jsonDecode(row.payload));
          await (_db.delete(_db.pendingOrders)
                ..where((t) => t.id.equals(row.id)))
              .go();
          sent++;
        } on FirebaseFunctionsException catch (e) {
          await (_db.update(_db.pendingOrders)
                ..where((t) => t.id.equals(row.id)))
              .write(PendingOrdersCompanion(lastError: Value(e.message)));
        }
      }
    } finally {
      _sending = false;
    }
    return sent;
  }
}

final orderOutboxProvider = Provider<OrderOutbox>(
  (ref) => OrderOutbox(
    ref.watch(localDbProvider),
    FirebaseFunctions.instance,
  ),
);

final pendingCountProvider = StreamProvider<int>(
  (ref) => ref.watch(orderOutboxProvider).watchCount(),
);
