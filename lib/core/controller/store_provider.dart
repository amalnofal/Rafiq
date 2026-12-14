import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/services/store_service.dart';
import 'package:rafiq/features/store/data/cart_model.dart';
import 'package:rafiq/features/store/data/order_model.dart';

class StoreProvider extends ChangeNotifier {
  final StoreService _storeService;
  StoreProvider(this._storeService);

  // ---------- Cart ----------
  CartModel? _cart;
  bool _isCartLoading = false;

  CartModel? get cart => _cart;
  bool get isCartLoading => _isCartLoading;

  // Loads the cart.
  Future<void> fetchCart() async {
    _isCartLoading = true;
    notifyListeners();
    try {
      final response = await _storeService.getCart();
      final data = response.data['data'] ?? response.data;
      _cart = CartModel.fromMap(data);
    } catch (e) {
      debugPrint("Cart load failed: $e");
      _cart = null;
    } finally {
      _isCartLoading = false;
      notifyListeners();
    }
  }

  // Adds a product, then reloads the cart.
  Future<bool> addToCart(String productId, int quantity) async {
    try {
      await _storeService.addToCart(productId, quantity);
      await fetchCart(); 
      return true;
    } catch (e) {
      return false;
    }
  }

  // Changes the quantity of a cart item.
  Future<bool> updateCartQuantity(String cartItemId, int quantity) async {
    try {
      await _storeService.updateCartItem(cartItemId, quantity);
      await fetchCart();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Removes a cart item.
  Future<bool> removeFromCart(String cartItemId) async {
    try {
      await _storeService.removeCartItem(cartItemId);
      await fetchCart();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Empties the cart.
  Future<bool> clearCart() async {
    try {
      await _storeService.clearCart();
      _cart = null;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ---------- Orders ----------

  // Turns the cart into an order.
  Future<bool> checkout({
    required String phone,
    required String address,
  }) async {
    try {
      await _storeService.checkoutOrder(phone: phone, address: address);
      _cart = null;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Checkout failed: $e");
      return false;
    }
  }

  // My orders.
  Future<List<OrderModel>> getMyOrders() async {
    try {
      final response = await _storeService.getMyOrders();
      final data = response.data['data']?['orders'] ?? [];

      if (data is List) {
        return data
            .map((e) => OrderModel.fromMap(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint("Load orders failed: $e");
      return [];
    }
  }

  // All orders (admin).
  Future<List<OrderModel>> getAllOrders({int page = 1}) async {
    try {
      final response = await _storeService.getAllOrders(page: page);
      final data = response.data['data']?['orders'] ?? [];

      if (data is List) {
        return data
            .map((e) => OrderModel.fromMap(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint("Load all orders failed: $e");
      return [];
    }
  }

  // Changes the status of an order (admin).
  Future<bool> updateOrderStatus(String orderId, int status) async {
    try {
      await _storeService.updateOrderStatus(orderId, status);
      return true;
    } catch (e) {
      debugPrint("Update order status failed: $e");
      return false;
    }
  }

  // Cancels my order.
  Future<bool> cancelOrder(String orderId) async {
    try {
      await _storeService.cancelOrder(orderId);
      return true;
    } catch (e) {
      debugPrint("Cancel order failed: $e");
      return false;
    }
  }
}
