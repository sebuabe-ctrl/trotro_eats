import 'package:cloud_functions/cloud_functions.dart';

import '../../../core/result.dart';
import '../../cart/domain/cart_item.dart';
import '../domain/order_service.dart';

class FunctionsOrderService implements OrderService {
  FunctionsOrderService(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<String> placeOrder({
    required List<CartItem> items,
    required String deliverTo,
  }) async {
    try {
      final result = await _functions.httpsCallable('placeOrder').call({
        'vendorId': items.first.meal.vendorId,
        'deliverTo': deliverTo,
        'items': [
          for (final i in items)
            {'mealId': i.meal.id, 'quantity': i.quantity},
        ],
      });
      final data = Map<String, dynamic>.from(result.data as Map);
      return data['orderId'] as String;
    } on FirebaseFunctionsException catch (e) {
      throw AppException(e.message ?? 'The order could not be placed.');
    }
  }
}
