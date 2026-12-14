import 'package:rafiq/features/store/domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.productId,
    required super.productName,
    required super.imageUrl,
    required super.unitPrice,
    required super.quantity,
    required super.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: int.tryParse(json['productID']?.toString() ?? '') ?? 0,
      productName: json['productName']?.toString() ?? '',
      imageUrl: json['imageURL']?.toString() ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.status,
    required super.totalAmount,
    required super.orderDate,
    required super.shippingAddress,
    required super.items,
    super.userName,
    super.phoneNumber,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? const [];
    return OrderModel(
      id: int.tryParse(json['orderID']?.toString() ?? '') ?? 0,
      status: OrderStatus.fromValue((json['status'] as num?)?.toInt()),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      orderDate: _parseDate(json['orderDate']?.toString()),
      shippingAddress: json['shippingAddress']?.toString() ?? '',
      userName: json['userName']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      items: rawItems
          .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  // The server sends UTC without a zone mark, so add one before converting.
  static DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final hasZone = raw.endsWith('Z') || raw.contains('+');
    return DateTime.tryParse(hasZone ? raw : '${raw}Z')?.toLocal();
  }
}
