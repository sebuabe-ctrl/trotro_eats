import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';

enum OrderStatus {
  placed,
  preparing,
  ready,
  onTheWay,
  delivered,
  cancelled,
}

@freezed
abstract class Order with _$Order {
  const factory Order({
    required String id,
    required String customerId,
    required String vendorId,
    required double total,
    required OrderStatus status,
    String? riderId,
    @Default('unpaid') String paymentStatus,
  }) = _Order;
}
