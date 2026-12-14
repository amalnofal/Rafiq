part of 'product_details_cubit.dart';

class ProductDetailsState extends Equatable {
  const ProductDetailsState({
    this.product,
    this.isLoading = false,
    this.errorKey,
  });

  /// Null until the product is loaded (when opened with an id only).
  final ProductEntity? product;
  final bool isLoading;

  /// Set when the load failed and there is no product to show.
  final String? errorKey;

  ProductDetailsState copyWith({
    ProductEntity? product,
    bool? isLoading,
    String? errorKey,
    bool clearError = false,
  }) => ProductDetailsState(
    product: product ?? this.product,
    isLoading: isLoading ?? this.isLoading,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [product, isLoading, errorKey];
}
