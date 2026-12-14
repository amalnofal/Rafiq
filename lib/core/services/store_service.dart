import 'package:dio/dio.dart';

/// Orders calls. Products and the cart have their own data sources.
class StoreService {
  final Dio _dio;
  StoreService(this._dio);

  // ---------- Orders ----------
  Future<Response> getMyOrders({int page = 1}) =>
      _dio.get('/Order/my-orders', queryParameters: {'page': page});

  Future<Response> getOrderById(String orderId) => _dio.get('/Order/$orderId');

  /// Admin only.
  Future<Response> getAllOrders({int page = 1}) =>
      _dio.get('/Order/all', queryParameters: {'page': page});

  /// Admin only.
  Future<Response> updateOrderStatus(String orderId, int status) =>
      _dio.put('/Order/$orderId/status', data: {"status": status});

  /// The order owner only.
  Future<Response> cancelOrder(String orderId) =>
      _dio.put('/Order/$orderId/cancel');
}
