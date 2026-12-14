import 'package:rafiq/features/store/domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.description,
    required super.stockQuantity,
    required super.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['productID'] ?? json['productId'] ?? json['id'];
    return ProductModel(
      id: int.tryParse(rawId?.toString() ?? '') ?? 0,
      name: json['productName']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString() ?? '',
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
      imageUrl:
          (json['imageURL'] ?? json['imageUrl'] ?? json['imageFile'] ?? '')
              .toString(),
    );
  }
}
