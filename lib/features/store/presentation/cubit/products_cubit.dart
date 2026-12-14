import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/entities/product_input.dart';
import 'package:rafiq/features/store/domain/repositories/product_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/store_error_key.dart';

part 'products_state.dart';

/// The store product list: pages, search, and the admin add / edit / delete.
class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._repository) : super(const ProductsState());

  final ProductRepository _repository;

  // Increases on every first-page request, so older answers are ignored.
  int _requestId = 0;

  /// Loads the first page of the current list (or of the current search).
  Future<void> load() => _loadFirstPage(state.query);

  /// Starts a new search. An empty keyword shows the full list again.
  Future<void> search(String keyword) {
    final query = keyword.trim();
    if (query == state.query && state.products.isNotEmpty) {
      return Future.value();
    }
    return _loadFirstPage(query);
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final requestId = _requestId;
    final query = state.query;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final items = await _fetch(query, nextPage);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          products: [...state.products, ...items],
          page: nextPage,
          hasMore: items.length >= ProductRepository.pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      // The page stays the same, so the next scroll tries again.
      if (requestId != _requestId) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Adds a product, or edits it when [productId] is given.
  /// Returns null on success, or an error key.
  Future<String?> save(ProductInput input, {int? productId}) async {
    if (state.isBusy) return 'unexpectedError';
    emit(state.copyWith(isBusy: true));
    try {
      if (productId == null) {
        await _repository.addProduct(input);
      } else {
        await _repository.updateProduct(productId, input);
      }
    } catch (e) {
      emit(state.copyWith(isBusy: false));
      return storeErrorKey(e);
    }
    emit(state.copyWith(isBusy: false));
    await _loadFirstPage(state.query);
    return null;
  }

  /// Returns null on success, or an error key.
  Future<String?> delete(int productId) async {
    if (state.isBusy) return 'unexpectedError';
    emit(state.copyWith(isBusy: true));
    try {
      await _repository.deleteProduct(productId);
    } catch (e) {
      emit(state.copyWith(isBusy: false));
      return storeErrorKey(e);
    }
    emit(
      state.copyWith(
        products: state.products.where((p) => p.id != productId).toList(),
        isBusy: false,
      ),
    );
    return null;
  }

  Future<void> _loadFirstPage(String query) async {
    final requestId = ++_requestId;
    final queryChanged = query != state.query;
    emit(
      state.copyWith(
        query: query,
        products: queryChanged ? const [] : null,
        page: 1,
        hasMore: true,
        isLoading: true,
        isLoadingMore: false,
        clearError: true,
      ),
    );

    try {
      final items = await _fetch(query, 1);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          products: items,
          hasMore: items.length >= ProductRepository.pageSize,
          isLoading: false,
        ),
      );
    } catch (e) {
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.products.isEmpty ? storeErrorKey(e) : null,
        ),
      );
    }
  }

  Future<List<ProductEntity>> _fetch(String query, int page) => query.isEmpty
      ? _repository.getProducts(page: page)
      : _repository.searchProducts(query, page: page);

  // Ignore emits after the cubit is closed.
  @override
  void emit(ProductsState state) {
    if (!isClosed) super.emit(state);
  }
}
