import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/core/widgets/stat_card.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';
import 'package:rafiq/features/store/presentation/widgets/order_item_row.dart';
import 'package:rafiq/features/store/presentation/widgets/order_status_ui.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class OrderCard extends StatefulWidget {
  final OrderEntity order;
  final bool isAdmin;
  final VoidCallback? onAccept;
  final VoidCallback? onCancel;

  const OrderCard({
    super.key,
    required this.order,
    this.isAdmin = false,
    this.onAccept,
    this.onCancel,
  });

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final OrderStatus status = widget.order.status;
    final List<OrderItemEntity> items = widget.order.items;

    final Color statusColor = orderStatusColor(status);
    final Color statusBgColor = orderStatusBackground(status, isDark);
    final String statusText = orderStatusLabel(context, status);
    final IconData statusIcon = orderStatusIcon(status);

    final DateTime orderDate = widget.order.orderDate ?? DateTime.now();
    final String formattedDate = DateHelper.formatFullDate(orderDate, context);
    final String formattedTime = DateHelper.formatTime(
      "${orderDate.hour.toString().padLeft(2, '0')}:${orderDate.minute.toString().padLeft(2, '0')}",
      context,
    );

    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header (order number and status)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    "assets/icons/box.svg",
                    width: 16.r,
                    height: 16.r,
                    colorFilter: ColorFilter.mode(
                      theme.colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    context.l10n.orderNumber(widget.order.id.toString()),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              // Order status
              StatCard(
                title: statusText,
                bgcolor: statusBgColor,
                color: statusColor,
                icon: statusIcon,
              ),
            ],
          ),

          // Date
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              "$formattedDate • $formattedTime",
              style: theme.textTheme.labelSmall,
            ),
          ),
          SizedBox(height: 8.h),

          // 2. Customer info (admin only)
          if (widget.isAdmin) ...[
            Card(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  children: [
                    _buildAdminInfoRow(
                      "assets/icons/user_icon.svg",
                      widget.order.userName ?? context.l10n.customerFallback,
                    ),
                    SizedBox(height: 8.h),
                    _buildAdminInfoRow(
                      "assets/icons/phone.svg",
                      widget.order.phoneNumber ?? context.l10n.phoneNumberNotAvailable,
                      isLtr: true,
                    ),
                    SizedBox(height: 8.h),
                    _buildAdminInfoRow(
                      "assets/icons/location.svg",
                      widget.order.shippingAddress,
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: 12.h),
          Divider(),

          // 3. Products
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              children: [
                ...items
                    .take(_isExpanded ? items.length : 2)
                    .map(
                      (item) => OrderItemRow(
                        imageUrl: item.imageUrl,
                        productName: item.productName,
                        unitPrice: item.unitPrice,
                        quantity: item.quantity,
                      ),
                    ),

                if (items.length > 2)
                  GestureDetector(
                    onTap: () => setState(() => _isExpanded = !_isExpanded),
                    child: Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isExpanded
                                ? context.l10n.showLessBtn
                                : context.l10n.otherProductsCount(
                                    items.length - 2,
                                  ),
                            style: theme.textTheme.titleSmall,
                          ),
                          Icon(
                            _isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18.r,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Divider(),
          SizedBox(height: 12.h),

          // 4. Footer (total and actions)
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.totalAmountLabel,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "${widget.order.totalAmount} ${context.l10n.currencyEGP}",
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // A pending order can be accepted (admin) or cancelled (owner)
              if (status == OrderStatus.pending) ...[
                SizedBox(height: 16.h),

                if (widget.isAdmin)
                  // Accept the user's order (admin)
                  CustomButton(
                    onPressed: widget.onAccept,
                    title: context.l10n.acceptOrderBtn,
                    fontWeight: FontWeight.w500,
                    height: 52.h,
                  )
                else
                  // Cancel my order
                  InkWell(
                    onTap: widget.onCancel != null
                        ? () => widget.onCancel!()
                        : null,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      constraints: BoxConstraints(minHeight: 45.h),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.kDarkDangerTint
                            : AppColors.kDangerTint,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.cancelOrderBtn,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.kContentWarning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdminInfoRow(String icon, String text, {bool isLtr = false}) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          width: 16.r,
          height: 16.r,
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.primary,
            BlendMode.srcIn,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w500),
            textDirection: isLtr ? TextDirection.ltr : null,
          ),
        ),
      ],
    );
  }
}
