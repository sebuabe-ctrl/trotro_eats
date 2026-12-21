import '../../cart/domain/cart_item.dart';

abstract class OrderService {
  /// Places an order and returns its new ID.
  Future<String> placeOrder({
    required List<CartItem> items,
    required String deliverTo,
  });
}
