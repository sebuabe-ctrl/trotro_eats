import 'order.dart';

abstract class OrderRepository {
  Stream<Order> watchOrder(String orderId);
  Stream<List<Order>> watchMyOrders(String customerId);
  Stream<List<Order>> watchVendorOrders(String vendorId);
  Future<void> setStatus(String orderId, OrderStatus status);
}
