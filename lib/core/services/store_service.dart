import 'package:dio/dio.dart';

/// Cart and orders calls. Products live in `ProductRemoteDataSource`.
class StoreService {
  final Dio _dio;
  StoreService(this._dio);

  // ---------- Cart ----------
  Future<Response> getCart() => _dio.get('/Cart');

  Future<Response> addToCart(String productId, int quantity) => _dio.post(
    '/Cart/add',
    data: {"productID": int.tryParse(productId) ?? 0, "quantity": quantity},
  );

  Future<Response> updateCartItem(String cartItemId, int quantity) =>
      _dio.put('/Cart/update/$cartItemId', data: {"quantity": quantity});

  Future<Response> removeCartItem(String cartItemId) =>
      _dio.delete('/Cart/remove/$cartItemId');

  Future<Response> clearCart() => _dio.delete('/Cart/clear');

  // ---------- Orders ----------
  Future<Response> checkoutOrder({
    required String phone,
    required String address,
  }) => _dio.post(
    '/Order/checkout',
    data: {"phoneNumber": phone, "shippingAddress": address},
  );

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
