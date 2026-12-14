import 'package:equatable/equatable.dart';

/// A store product.
class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.stockQuantity,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final double price;
  final String description;
  final int stockQuantity;
  final String imageUrl;

  bool get isInStock => stockQuantity > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    description,
    stockQuantity,
    imageUrl,
  ];
}
