import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/store/domain/entities/cart_entity.dart';
import 'package:rafiq/features/store/domain/repositories/cart_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/store_error_key.dart';

part 'cart_state.dart';

/// The cart of the logged-in user. It is app-wide because product cards,
/// product details and the cart screens all use it. Cleared on logout.
///
/// Every change returns null on success, or an error key.
class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(const CartState());

  final CartRepository _repository;

  /// Loads the cart. A failure keeps the old cart.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final cart = await _repository.getCart();
      emit(state.copyWith(cart: cart, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.cart == null ? storeErrorKey(e) : null,
        ),
      );
    }
  }

  Future<String?> add(int productId, int quantity) =>
      _change(() => _repository.addToCart(productId, quantity));

  Future<String?> updateQuantity(int cartItemId, int quantity) =>
      _change(() => _repository.updateQuantity(cartItemId, quantity));

  Future<String?> remove(int cartItemId) =>
      _change(() => _repository.removeItem(cartItemId));

  Future<String?> clearAll() async {
    final error = await _run(_repository.clearCart);
    if (error != null) return error;
    emit(state.copyWith(cart: CartEntity.empty));
    return null;
  }

  /// Turns the cart into an order. The cart is empty after it.
  Future<String?> checkout({
    required String phone,
    required String address,
  }) async {
    final error = await _run(
      () => _repository.checkout(phone: phone, address: address),
    );
    if (error != null) return error;
    emit(state.copyWith(cart: CartEntity.empty));
    return null;
  }

  /// Forgets the cart (logout).
  void clear() => emit(const CartState());

  // Runs a change, then reloads the cart.
  Future<String?> _change(Future<void> Function() call) async {
    final error = await _run(call);
    if (error != null) return error;
    try {
      emit(state.copyWith(cart: await _repository.getCart()));
    } catch (_) {
      // The change worked; the next load will show it.
    }
    return null;
  }

  Future<String?> _run(Future<void> Function() call) async {
    if (state.isBusy) return 'unexpectedError';
    emit(state.copyWith(isBusy: true));
    try {
      await call();
      emit(state.copyWith(isBusy: false));
      return null;
    } catch (e) {
      emit(state.copyWith(isBusy: false));
      // The server answers 400 when the stock is not enough.
      return e is BadRequestFailure ? 'quantityNotAvailable' : storeErrorKey(e);
    }
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(CartState state) {
    if (!isClosed) super.emit(state);
  }
}
