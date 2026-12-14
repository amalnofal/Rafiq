import 'package:rafiq/features/store/domain/entities/cart_entity.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.productId,
    required super.quantity,
    required super.unitPrice,
    required super.totalPrice,
    required super.productName,
    required super.imageUrl,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: int.tryParse(json['cartItemID']?.toString() ?? '') ?? 0,
      productId: int.tryParse(json['productID']?.toString() ?? '') ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      productName: json['productName']?.toString() ?? '',
      imageUrl: json['imageURL']?.toString() ?? '',
    );
  }
}

class CartModel extends CartEntity {
  const CartModel({required super.items, required super.totalAmount});

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['cartItems'] ?? const [];
    return CartModel(
      items: (rawItems as List)
          .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalAmount:
          ((json['totalAmount'] ?? json['totalPrice']) as num?)?.toDouble() ??
          0.0,
    );
  }
}
