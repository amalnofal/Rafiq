import 'package:dio/dio.dart';
import 'package:rafiq/features/store/data/models/product_model.dart';
import 'package:rafiq/features/store/domain/entities/product_input.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ProductModel>> getProducts(int page) async {
    final response = await _dio.get('/Product', queryParameters: {'page': page});
    return _products(response.data);
  }

  Future<List<ProductModel>> searchProducts(String query, int page) async {
    final response = await _dio.get(
      '/Product/search',
      queryParameters: {'query': query, 'page': page},
    );
    return _products(response.data);
  }

  Future<ProductModel> getProduct(int productId) async {
    final response = await _dio.get('/Product/$productId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return ProductModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> addProduct(ProductInput input) async {
    await _dio.post('/Product', data: await _form(input));
  }

  Future<void> updateProduct(int productId, ProductInput input) async {
    await _dio.put('/Product/$productId', data: await _form(input));
  }

  Future<void> deleteProduct(int productId) async {
    await _dio.delete('/Product/$productId');
  }

  Future<FormData> _form(ProductInput input) async {
    final form = FormData.fromMap({
      'ProductName': input.name,
      'Description': input.description,
      'Price': input.price.toString(),
      'StockQuantity': input.stockQuantity.toString(),
    });
    final image = input.image;
    if (image != null) {
      form.files.add(
        MapEntry('ImageFile', await MultipartFile.fromFile(image.path)),
      );
    }
    return form;
  }

  // The list is in `data.products`. A plain list or `data` as a list are
  // accepted too.
  List<ProductModel> _products(dynamic body) {
    dynamic items = body;
    if (items is Map) {
      items = items['data'];
      if (items is Map) items = items['products'];
    }
    if (items is! List) return const [];
    return items
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
