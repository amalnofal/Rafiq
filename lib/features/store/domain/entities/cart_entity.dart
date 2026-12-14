import 'package:equatable/equatable.dart';

class CartItemEntity extends Equatable {
  const CartItemEntity({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.productName,
    required this.imageUrl,
  });

  /// The cart item id (not the product id).
  final int id;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  /// Empty when the server did not send a name.
  final String productName;
  final String imageUrl;

  @override
  List<Object?> get props => [
    id,
    productId,
    quantity,
    unitPrice,
    totalPrice,
    productName,
    imageUrl,
  ];
}

class CartEntity extends Equatable {
  const CartEntity({required this.items, required this.totalAmount});

  static const empty = CartEntity(items: [], totalAmount: 0);

  final List<CartItemEntity> items;
  final double totalAmount;

  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, totalAmount];
}
