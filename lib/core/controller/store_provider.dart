import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/services/store_service.dart';
import 'package:rafiq/features/store/data/order_model.dart';

class StoreProvider extends ChangeNotifier {
  final StoreService _storeService;
  StoreProvider(this._storeService);

  // ---------- Orders ----------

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
