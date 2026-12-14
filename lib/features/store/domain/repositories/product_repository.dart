import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/entities/product_input.dart';

/// Store products. Methods throw a `Failure` on error.
abstract class ProductRepository {
  /// Products per page (fixed by the API).
  static const pageSize = 20;

  Future<List<ProductEntity>> getProducts({int page = 1});

  Future<List<ProductEntity>> searchProducts(String query, {int page = 1});

  Future<ProductEntity> getProduct(int productId);

  /// Admin only.
  Future<void> addProduct(ProductInput input);

  /// Admin only.
  Future<void> updateProduct(int productId, ProductInput input);

  /// Admin only.
  Future<void> deleteProduct(int productId);
}
