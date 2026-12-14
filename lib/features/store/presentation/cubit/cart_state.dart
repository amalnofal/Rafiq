part of 'cart_cubit.dart';

class CartState extends Equatable {
  const CartState({
    this.cart,
    this.isLoading = false,
    this.isBusy = false,
    this.errorKey,
  });

  /// Null until the first load succeeds.
  final CartEntity? cart;
  final bool isLoading;

  /// A change (quantity, remove, clear) is running.
  final bool isBusy;

  /// Set when the load failed and there is no cart to show.
  final String? errorKey;

  bool get isEmpty => cart == null || cart!.isEmpty;

  CartState copyWith({
    CartEntity? cart,
    bool? isLoading,
    bool? isBusy,
    String? errorKey,
    bool clearError = false,
  }) => CartState(
    cart: cart ?? this.cart,
    isLoading: isLoading ?? this.isLoading,
    isBusy: isBusy ?? this.isBusy,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [cart, isLoading, isBusy, errorKey];
}
