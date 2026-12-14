import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/store/data/cart_model.dart';
import 'package:rafiq/features/store/presentation/pages/product_details_screen.dart';
import 'package:rafiq/features/store/presentation/widgets/quantity_counter.dart';

class CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final ValueChanged<int> onUpdateQuantity;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onUpdateQuantity,
    required this.onRemove,
  });

  void _goToDetails(BuildContext context) {
    final productId = int.tryParse(item.productId);
    if (productId == null) {
      showSnackBar(context, context.l10n.unexpectedError, isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(productId: productId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomContainer(
      margin: EdgeInsets.all(0),
      child: Row(
        children: [
          // Product image (tap opens the details)
          GestureDetector(
            onTap: () => _goToDetails(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SmartImageDisplay(
                path: item.imageUrl,
                height: 80.h,
                width: 80.w,
              ),
            ),
          ),

          SizedBox(width: 16.w),
          // Product info and buttons
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name (tap opens the details)
                GestureDetector(
                  onTap: () => _goToDetails(context),
                  child: Text(
                    item.productName,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Unit price
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "${item.unitPrice} ",
                                style: theme.textTheme.titleLarge?.copyWith(),
                              ),
                              TextSpan(
                                text: context.l10n.currencyEGP,
                                style: theme.textTheme.labelMedium!.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 8.h),
                        // Quantity counter
                        SizedBox(
                          height: 32.h,
                          width: 90.w,
                          child: QuantityCounter(
                            quantity: item.quantity,
                            onIncrement: () =>
                                onUpdateQuantity(item.quantity + 1),
                            onDecrement: () {
                              if (item.quantity > 1) {
                                onUpdateQuantity(item.quantity - 1);
                              } else {
                                onRemove();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    // Remove button
                    CircleIconButton(
                      "assets/icons/trash.svg",
                      onTap: onRemove,
                      color: theme.colorScheme.error,
                      bgColor: theme.colorScheme.error.withValues(alpha: 0.1),
                      size: 32.h,
                      iconSize: 16.h,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
