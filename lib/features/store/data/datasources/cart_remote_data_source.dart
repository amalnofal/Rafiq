import 'package:dio/dio.dart';
import 'package:rafiq/features/store/data/models/cart_model.dart';

class CartRemoteDataSource {
  CartRemoteDataSource(this._dio);

  final Dio _dio;

  Future<CartModel> getCart() async {
    final response = await _dio.get('/Cart');
    final body = response.data;
    final data = (body is Map && body['data'] is Map) ? body['data'] : body;
    return CartModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> addToCart(int productId, int quantity) async {
    await _dio.post(
      '/Cart/add',
      data: {'productID': productId, 'quantity': quantity},
    );
  }

  Future<void> updateQuantity(int cartItemId, int quantity) async {
    await _dio.put('/Cart/update/$cartItemId', data: {'quantity': quantity});
  }

  Future<void> removeItem(int cartItemId) async {
    await _dio.delete('/Cart/remove/$cartItemId');
  }

  Future<void> clearCart() async {
    await _dio.delete('/Cart/clear');
  }

  Future<void> checkout({required String phone, required String address}) async {
    await _dio.post(
      '/Order/checkout',
      data: {'phoneNumber': phone, 'shippingAddress': address},
    );
  }
}
