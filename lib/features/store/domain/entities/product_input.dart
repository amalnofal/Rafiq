import 'dart:io';

/// Data of the add / edit product form.
class ProductInput {
  const ProductInput({
    required this.name,
    required this.description,
    required this.price,
    required this.stockQuantity,
    this.image,
  });

  final String name;
  final String description;
  final double price;
  final int stockQuantity;

  /// A newly picked image. Null keeps the current one when editing.
  final File? image;
}
