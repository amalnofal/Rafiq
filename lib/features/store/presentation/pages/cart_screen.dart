import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/features/store/domain/entities/cart_entity.dart';
import 'package:rafiq/features/store/presentation/cubit/cart_cubit.dart';
import 'package:rafiq/features/store/presentation/pages/delivery_info_screen.dart';
import 'package:rafiq/features/store/presentation/widgets/cart_item_card.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartCubit>().load();
    });
  }

  // Empties the whole cart.
  void _onClearCart() {
    final cubit = context.read<CartCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => CustomInfoDialog(
        title: context.l10n.emptyCart,
        description: context.l10n.confirmEmptyCartMessage,
        confirmBtnText: context.l10n.emptyCart,
        mainColor: AppColors.kStatusError,
        onConfirm: () async {
          Navigator.pop(dialogContext);
          final errorKey = await cubit.clearAll();
          if (!mounted) return;
          _showResult(errorKey, context.l10n.cartClearedSuccessfully);
        },
      ),
    );
  }

  Future<void> _updateQuantity(int cartItemId, int newQty) async {
    if (newQty < 1) return;
    final errorKey = await context.read<CartCubit>().updateQuantity(
      cartItemId,
      newQty,
    );
    if (!mounted) return;
    _showResult(errorKey, null);
  }

  Future<void> _removeItem(int cartItemId) async {
    final errorKey = await context.read<CartCubit>().remove(cartItemId);
    if (!mounted) return;
    _showResult(errorKey, context.l10n.productRemovedFromCart);
  }

  // Shows the success text (when given) or the error message.
  void _showResult(String? errorKey, String? successText) {
    if (errorKey != null) {
      showSnackBar(context, errorMessage(context, errorKey), isError: true);
    } else if (successText != null) {
      showSnackBar(context, successText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final cart = state.cart;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(context.l10n.shoppingCart),
            actions: [
              if (cart != null && cart.items.isNotEmpty)
                TextButton(
                  onPressed: _onClearCart,
                  child: Text(
                    context.l10n.emptyCart,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.kStatusError,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          body: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(CartState state) {
    final cart = state.cart;
    if (cart == null) {
      if (state.errorKey != null) {
        return ErrorStateView(
          errorKey: state.errorKey,
          onRetry: () => context.read<CartCubit>().load(),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (cart.isEmpty) return _buildEmptyCart();

    return Stack(
      children: [
        Column(
          children: [
            // Items list
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: cart.items.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return CartItemCard(
                    item: item,
                    onUpdateQuantity: (newQty) =>
                        _updateQuantity(item.id, newQty),
                    onRemove: () => _removeItem(item.id),
                  );
                },
              ),
            ),
            // Payment summary
            _buildCheckoutSummary(cart),
          ],
        ),
        if (state.isBusy) const Positioned.fill(child: LoadingOverlay()),
      ],
    );
  }

    Widget _buildCheckoutSummary(CartEntity cart) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.totalAmountLabel,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 18.sp,
                  ),
                ),
                Text(
                  "${cart.totalAmount} ${context.l10n.currencyEGP}",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 18.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Complete order button
            CustomButton(
              title: context.l10n.completeOrderBtn,
              fontWeight: FontWeight.w500,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DeliveryInfoScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/icons/cart.svg",
            width: 90.w,
            height: 90.h,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onTertiary,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            context.l10n.cartIsEmpty,
            style: Theme.of(
              context,
            ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8.h),
          Text(
            context.l10n.addProductsToCart,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
