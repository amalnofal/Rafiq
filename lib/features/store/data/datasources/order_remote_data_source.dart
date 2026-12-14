import 'package:dio/dio.dart';
import 'package:rafiq/features/store/data/models/order_model.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';

class OrderRemoteDataSource {
  OrderRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<OrderModel>> getMyOrders(int page) async {
    final response = await _dio.get(
      '/Order/my-orders',
      queryParameters: {'page': page},
    );
    return _orders(response.data);
  }

  Future<List<OrderModel>> getAllOrders(int page) async {
    final response = await _dio.get(
      '/Order/all',
      queryParameters: {'page': page},
    );
    return _orders(response.data);
  }

  Future<void> updateStatus(int orderId, OrderStatus status) async {
    await _dio.put('/Order/$orderId/status', data: {'status': status.value});
  }

  Future<void> cancelOrder(int orderId) async {
    await _dio.put('/Order/$orderId/cancel');
  }

  // The list is in `data.orders`.
  List<OrderModel> _orders(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final items = data is Map ? data['orders'] : null;
    if (items is! List) return const [];

    return items
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
