import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/store/data/datasources/cart_remote_data_source.dart';
import 'package:rafiq/features/store/domain/entities/cart_entity.dart';
import 'package:rafiq/features/store/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._remote);

  final CartRemoteDataSource _remote;

  @override
  Future<CartEntity> getCart() => _guard(_remote.getCart);

  @override
  Future<void> addToCart(int productId, int quantity) =>
      _guard(() => _remote.addToCart(productId, quantity));

  @override
  Future<void> updateQuantity(int cartItemId, int quantity) =>
      _guard(() => _remote.updateQuantity(cartItemId, quantity));

  @override
  Future<void> removeItem(int cartItemId) =>
      _guard(() => _remote.removeItem(cartItemId));

  @override
  Future<void> clearCart() => _guard(_remote.clearCart);

  @override
  Future<void> checkout({required String phone, required String address}) =>
      _guard(() => _remote.checkout(phone: phone, address: address));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
