import 'package:equatable/equatable.dart';
import 'package:rafiq/core/error/error_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/repositories/product_repository.dart';

part 'product_details_state.dart';

/// One product. It starts with the product we already have (if any) and
/// refreshes it from the server, so the stock is always current.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(
    this._repository, {
    required this.productId,
    ProductEntity? initial,
  }) : super(ProductDetailsState(product: initial));

  final ProductRepository _repository;
  final int productId;

  /// A failure keeps the product on screen when there is one.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final product = await _repository.getProduct(productId);
      emit(state.copyWith(product: product, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.product == null ? errorKeyOf(e) : null,
        ),
      );
    }
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(ProductDetailsState state) {
    if (!isClosed) super.emit(state);
  }
}
