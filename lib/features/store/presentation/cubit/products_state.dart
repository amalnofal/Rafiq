part of 'products_cubit.dart';

class ProductsState extends Equatable {
  const ProductsState({
    this.products = const [],
    this.query = '',
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isBusy = false,
    this.errorKey,
  });

  final List<ProductEntity> products;

  /// The current search keyword. Empty when not searching.
  final String query;

  /// The last loaded page.
  final int page;
  final bool hasMore;

  /// The first page is loading.
  final bool isLoading;
  final bool isLoadingMore;

  /// An admin save or delete is running.
  final bool isBusy;

  /// Set when the first page failed and there is nothing to show.
  final String? errorKey;

  bool get hasQuery => query.isNotEmpty;

  ProductsState copyWith({
    List<ProductEntity>? products,
    String? query,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isBusy,
    String? errorKey,
    bool clearError = false,
  }) => ProductsState(
    products: products ?? this.products,
    query: query ?? this.query,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isBusy: isBusy ?? this.isBusy,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    products,
    query,
    page,
    hasMore,
    isLoading,
    isLoadingMore,
    isBusy,
    errorKey,
  ];
}
