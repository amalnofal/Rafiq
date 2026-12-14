import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/store/data/datasources/order_remote_data_source.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';
import 'package:rafiq/features/store/domain/repositories/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._remote);

  final OrderRemoteDataSource _remote;

  @override
  Future<List<OrderEntity>> getMyOrders({int page = 1}) =>
      _guard(() => _remote.getMyOrders(page));

  @override
  Future<List<OrderEntity>> getAllOrders({int page = 1}) =>
      _guard(() => _remote.getAllOrders(page));

  @override
  Future<void> updateStatus(int orderId, OrderStatus status) =>
      _guard(() => _remote.updateStatus(orderId, status));

  @override
  Future<void> cancelOrder(int orderId) =>
      _guard(() => _remote.cancelOrder(orderId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
