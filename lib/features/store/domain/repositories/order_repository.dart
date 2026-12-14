import 'package:rafiq/features/store/domain/entities/order_entity.dart';

/// Orders. Methods throw a `Failure` on error.
abstract class OrderRepository {
  /// Orders per page (fixed by the API).
  static const pageSize = 10;

  Future<List<OrderEntity>> getMyOrders({int page = 1});

  /// Admin only.
  Future<List<OrderEntity>> getAllOrders({int page = 1});

  /// Admin only.
  Future<void> updateStatus(int orderId, OrderStatus status);

  /// Cancels one of my orders.
  Future<void> cancelOrder(int orderId);
}
