part of 'orders_cubit.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.orders = const [],
    this.filter = OrderStatus.pending,
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isBusy = false,
    this.errorKey,
  });

  /// Every order loaded so far (all statuses).
  final List<OrderEntity> orders;

  /// The status the list shows.
  final OrderStatus filter;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;

  /// An accept or cancel is running.
  final bool isBusy;

  /// Set when the first page failed and there is nothing to show.
  final String? errorKey;

  List<OrderEntity> get visibleOrders =>
      orders.where((o) => o.status == filter).toList();

  int countOf(OrderStatus status) =>
      orders.where((o) => o.status == status).length;

  OrdersState copyWith({
    List<OrderEntity>? orders,
    OrderStatus? filter,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isBusy,
    String? errorKey,
    bool clearError = false,
  }) => OrdersState(
    orders: orders ?? this.orders,
    filter: filter ?? this.filter,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isBusy: isBusy ?? this.isBusy,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    orders,
    filter,
    page,
    hasMore,
    isLoading,
    isLoadingMore,
    isBusy,
    errorKey,
  ];
}
