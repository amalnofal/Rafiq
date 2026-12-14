import 'package:equatable/equatable.dart';

/// Server values: 0, 1 and 2. The API summary does not name them; 2 is
/// treated as cancelled (the only other order action the API has).
enum OrderStatus {
  pending(0),
  confirmed(1),
  cancelled(2);

  const OrderStatus(this.value);

  final int value;

  static OrderStatus fromValue(int? value) => OrderStatus.values.firstWhere(
    (s) => s.value == value,
    orElse: () => OrderStatus.pending,
  );
}

class OrderItemEntity extends Equatable {
  const OrderItemEntity({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final int productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  @override
  List<Object?> get props => [
    productId,
    productName,
    imageUrl,
    unitPrice,
    quantity,
    subtotal,
  ];
}

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.status,
    required this.totalAmount,
    required this.orderDate,
    required this.shippingAddress,
    required this.items,
    this.userName,
    this.phoneNumber,
  });

  final int id;
  final OrderStatus status;
  final double totalAmount;

  /// In local time. Null when the server date could not be read.
  final DateTime? orderDate;
  final String shippingAddress;
  final List<OrderItemEntity> items;

  /// Only sent in the admin list.
  final String? userName;
  final String? phoneNumber;

  OrderEntity withStatus(OrderStatus newStatus) => OrderEntity(
    id: id,
    status: newStatus,
    totalAmount: totalAmount,
    orderDate: orderDate,
    shippingAddress: shippingAddress,
    items: items,
    userName: userName,
    phoneNumber: phoneNumber,
  );

  @override
  List<Object?> get props => [
    id,
    status,
    totalAmount,
    orderDate,
    shippingAddress,
    items,
    userName,
    phoneNumber,
  ];
}
