import 'package:rafiq/features/store/domain/entities/cart_entity.dart';

/// The user's cart. Methods throw a `Failure` on error.
abstract class CartRepository {
  Future<CartEntity> getCart();

  Future<void> addToCart(int productId, int quantity);

  Future<void> updateQuantity(int cartItemId, int quantity);

  Future<void> removeItem(int cartItemId);

  Future<void> clearCart();

  /// Turns the cart into an order (cash on delivery).
  Future<void> checkout({required String phone, required String address});
}
