import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/store/data/datasources/product_remote_data_source.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/entities/product_input.dart';
import 'package:rafiq/features/store/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<ProductEntity>> getProducts({int page = 1}) =>
      _guard(() => _remote.getProducts(page));

  @override
  Future<List<ProductEntity>> searchProducts(String query, {int page = 1}) =>
      _guard(() => _remote.searchProducts(query, page));

  @override
  Future<ProductEntity> getProduct(int productId) =>
      _guard(() => _remote.getProduct(productId));

  @override
  Future<void> addProduct(ProductInput input) =>
      _guard(() => _remote.addProduct(input));

  @override
  Future<void> updateProduct(int productId, ProductInput input) =>
      _guard(() => _remote.updateProduct(productId, input));

  @override
  Future<void> deleteProduct(int productId) =>
      _guard(() => _remote.deleteProduct(productId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
