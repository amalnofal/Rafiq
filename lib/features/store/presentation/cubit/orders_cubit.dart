import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';
import 'package:rafiq/features/store/domain/repositories/order_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/store_error_key.dart';

part 'orders_state.dart';

/// My orders, or all orders for an admin. Pages are loaded one by one and the
/// status filter is applied on the loaded orders.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository, {required this.isAdmin})
    : super(const OrdersState());

  final OrderRepository _repository;
  final bool isAdmin;

  // The filter tries to show at least this many orders before it stops
  // loading more pages by itself.
  static const _minVisible = OrderRepository.pageSize;
  static const _maxAutoPages = 5;

  int _requestId = 0;

  /// Loads the first page again. A failure keeps the old list.
  Future<void> load() async {
    final requestId = ++_requestId;
    emit(state.copyWith(isLoading: true, isLoadingMore: false, clearError: true));
    try {
      final items = await _fetch(1);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          orders: items,
          page: 1,
          hasMore: items.length >= OrderRepository.pageSize,
          isLoading: false,
        ),
      );
      await _fillFilter(requestId);
    } catch (e) {
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.orders.isEmpty ? storeErrorKey(e) : null,
        ),
      );
    }
  }

  Future<void> loadMore() => _loadNextPage(_requestId);

  Future<void> selectFilter(OrderStatus filter) async {
    emit(state.copyWith(filter: filter));
    await _fillFilter(_requestId);
  }

  /// Admin: confirms an order. Returns null on success, or an error key.
  Future<String?> accept(int orderId) => _changeStatus(
    orderId,
    OrderStatus.confirmed,
    () => _repository.updateStatus(orderId, OrderStatus.confirmed),
  );

  /// Cancels one of my orders. Returns null on success, or an error key.
  Future<String?> cancel(int orderId) => _changeStatus(
    orderId,
    OrderStatus.cancelled,
    () => _repository.cancelOrder(orderId),
  );

  Future<String?> _changeStatus(
    int orderId,
    OrderStatus newStatus,
    Future<void> Function() call,
  ) async {
    if (state.isBusy) return 'unexpectedError';
    emit(state.copyWith(isBusy: true));
    try {
      await call();
    } catch (e) {
      emit(state.copyWith(isBusy: false));
      return storeErrorKey(e);
    }
    emit(
      state.copyWith(
        orders: [
          for (final o in state.orders)
            o.id == orderId ? o.withStatus(newStatus) : o,
        ],
        isBusy: false,
      ),
    );
    return null;
  }

  Future<bool> _loadNextPage(int requestId) async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return false;

    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final items = await _fetch(nextPage);
      if (requestId != _requestId) return false;
      emit(
        state.copyWith(
          orders: [...state.orders, ...items],
          page: nextPage,
          hasMore: items.length >= OrderRepository.pageSize,
          isLoadingMore: false,
        ),
      );
      return true;
    } catch (_) {
      // The page stays the same, so the next scroll tries again.
      if (requestId != _requestId) return false;
      emit(state.copyWith(isLoadingMore: false));
      return false;
    }
  }

  // The list shows one status only. When it is short, load more pages so
  // the user is not left with an empty list while older orders exist.
  Future<void> _fillFilter(int requestId) async {
    for (var i = 0; i < _maxAutoPages; i++) {
      if (state.visibleOrders.length >= _minVisible || !state.hasMore) return;
      if (!await _loadNextPage(requestId)) return;
    }
  }

  Future<List<OrderEntity>> _fetch(int page) => isAdmin
      ? _repository.getAllOrders(page: page)
      : _repository.getMyOrders(page: page);

  // Ignore emits after the cubit is closed.
  @override
  void emit(OrdersState state) {
    if (!isClosed) super.emit(state);
  }
}
