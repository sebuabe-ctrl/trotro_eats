import '../../cart/domain/cart_item.dart';
import '../domain/order_service.dart';

class FakeOrderService implements OrderService {
  @override
  Future<String> placeOrder({
    required List<CartItem> items,
    required String deliverTo,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (deliverTo.toLowerCase().contains('library')) {
      throw Exception('Riders cannot deliver inside the library.');
    }
    return 'TT${DateTime.now().millisecondsSinceEpoch % 100000}';
  }
}
