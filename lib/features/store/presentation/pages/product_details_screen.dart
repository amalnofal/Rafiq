import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/expandable_text.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/presentation/cubit/cart_cubit.dart';
import 'package:rafiq/features/store/presentation/cubit/product_details_cubit.dart';
import 'package:rafiq/features/store/presentation/widgets/quantity_counter.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// Opens with [productId]. Pass [product] when you already have it, so it
/// shows at once while the fresh data loads.
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId, this.product});

  final int productId;
  final ProductEntity? product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ProductDetailsCubit>(param1: productId, param2: product)
            ..load(),
      child: const _ProductDetailsView(),
    );
  }
}

class _ProductDetailsView extends StatefulWidget {
  const _ProductDetailsView();

  @override
  State<_ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<_ProductDetailsView> {
  int _quantity = 1;

  // Keeps the chosen quantity inside the fresh stock.
  void _clampQuantity(ProductEntity product) {
    if (product.stockQuantity <= 0) {
      setState(() => _quantity = 1);
    } else if (_quantity > product.stockQuantity) {
      setState(() => _quantity = product.stockQuantity);
    }
  }

  void _incrementQuantity(ProductEntity product) {
    if (_quantity < product.stockQuantity) {
      setState(() => _quantity++);
    }
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
      listenWhen: (a, b) => a.product != b.product && b.product != null,
      listener: (context, state) => _clampQuantity(state.product!),
      builder: (context, state) {
        final product = state.product;
        if (product != null) return _buildContent(context, state, product);
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(context.l10n.productDetails),
          ),
          body: state.errorKey != null
              ? ErrorStateView(
                  errorKey: state.errorKey,
                  onRetry: () => context.read<ProductDetailsCubit>().load(),
                )
              : const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, ProductDetailsState state, ProductEntity product) {
    final theme = Theme.of(context);
    final hasStock = product.isInStock;
    final isArabicDesc = RegExp(
      r'[\u0600-\u06FF]',
    ).hasMatch(product.description);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(context.l10n.productDetails),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 3,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: CustomButton(
                  title: context.l10n.addToCart,
                  fontWeight: FontWeight.w500,
                  icon: "assets/icons/cart.svg",
                  iconColor: Colors.white,
                  iconSize: 20.r,
                  height: 50.h,
                  onPressed: hasStock
                      ? () async {
                          final errorKey = await context
                              .read<CartCubit>()
                              .add(product.id, _quantity);

                          if (!context.mounted) return;
                          if (errorKey == null) {
                            showSnackBar(
                              context,
                              context.l10n.productAddedToCart,
                            );
                          } else {
                            showSnackBar(
                              context,
                              errorMessage(context, errorKey),
                              isError: true,
                            );
                          }
                        }
                      : null,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                flex: 1,
                child: QuantityCounter(
                  quantity: _quantity,
                  onIncrement: () => _incrementQuantity(product),
                  onDecrement: _decrementQuantity,
                ),
              ),
            ],
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'product_image_${product.id}',
              child: SmartImageDisplay(
                path: product.imageUrl,
                height: 300.h,
                width: double.infinity,
                customBorderRadius: BorderRadius.circular(20.r),
              ),
            ),
            SizedBox(height: 20.h),

            // Stock status
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: hasStock
                        ? AppColors.kStockInTint
                        : AppColors.kStockOutTint,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasStock
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: hasStock ? AppColors.kContentSuccess : AppColors.kStatusError,
                        size: 16.sp,
                      ),
                      SizedBox(width: 6.w),
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          hasStock
                              ? context.l10n.inStock(
                                  product.stockQuantity,
                                )
                              : context.l10n.outOfStock,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: hasStock
                                ? AppColors.kContentSuccess
                                : AppColors.kStatusError,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (state.isLoading) ...[
                  SizedBox(width: 12.w),
                  SizedBox(
                    width: 14.r,
                    height: 14.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
            SizedBox(height: 16.h),

            Text(
              product.name,
              textAlign: isArabicDesc ? TextAlign.right : TextAlign.left,
              textDirection: isArabicDesc
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 20.sp,
              ),
            ),
            SizedBox(height: 8.h),

            Row(
              children: [
                Text(
                  "${product.price % 1 == 0 ? product.price.toInt() : product.price}",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 30.sp,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  " ${context.l10n.currencyEGP}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            Divider(),
            SizedBox(height: 16.h),

            Text(context.l10n.description, style: theme.textTheme.bodyMedium),
            SizedBox(height: 10.h),

            ExpandableText(
              product.description,
              style: theme.textTheme.labelMedium,
              isArabic: isArabicDesc,
            ),
          ],
        ),
      ),
    );
  }
}
