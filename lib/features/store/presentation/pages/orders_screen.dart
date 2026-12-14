import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';
import 'package:rafiq/features/store/domain/entities/order_entity.dart';
import 'package:rafiq/features/store/presentation/cubit/orders_cubit.dart';
import 'package:rafiq/features/store/presentation/widgets/order_card.dart';
import 'package:rafiq/features/store/presentation/widgets/order_status_ui.dart';

class OrdersScreen extends StatelessWidget {
  final bool isAdmin;

  const OrdersScreen({super.key, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrdersCubit>(param1: isAdmin)..load(),
      child: _OrdersView(isAdmin: isAdmin),
    );
  }
}

class _OrdersView extends StatefulWidget {
  const _OrdersView({required this.isAdmin});

  final bool isAdmin;

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      context.read<OrdersCubit>().loadMore();
    }
  }

  // Runs an order action and shows the result.
  Future<void> _run(Future<String?> action, String successText) async {
    final errorKey = await action;
    if (!mounted) return;
    if (errorKey == null) {
      showSnackBar(context, successText);
    } else {
      showSnackBar(
        context,
        imageUploadErrorMessage(context, errorKey),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RafiqScaffold(
      appBar: AppBar(title: Text(context.l10n.ordersTitle), centerTitle: true),
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.padding,
        vertical: 16.h,
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.isLoading && state.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorKey != null && state.orders.isEmpty) {
            return ErrorStateView(
              errorKey: state.errorKey,
              onRetry: () => context.read<OrdersCubit>().load(),
            );
          }

          final orders = state.visibleOrders;
          return Stack(
            children: [
              Column(
                children: [
                  _FilterBar(state: state),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => context.read<OrdersCubit>().load(),
                      child: orders.isEmpty
                          ? const _EmptyOrders()
                          : ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              itemCount:
                                  orders.length + (state.isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == orders.length) {
                                  return Padding(
                                    padding: EdgeInsets.all(16.r),
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                final order = orders[index];
                                return OrderCard(
                                  order: order,
                                  isAdmin: widget.isAdmin,
                                  onAccept: () => _run(
                                    context.read<OrdersCubit>().accept(
                                      order.id,
                                    ),
                                    context.l10n.orderAcceptedSuccessfully,
                                  ),
                                  onCancel: () => _run(
                                    context.read<OrdersCubit>().cancel(
                                      order.id,
                                    ),
                                    context.l10n.orderCanceledSuccessfully,
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
              if (state.isBusy) const Positioned.fill(child: LoadingOverlay()),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.state});

  final OrdersState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (final status in OrderStatus.values)
            // The backend uses 0 (pending) and 1 (approved). The chip for 2
            // shows only if such orders exist.
            if (status != OrderStatus.cancelled ||
                state.countOf(status) > 0 ||
                state.filter == status)
              _FilterChip(
                title:
                    '${orderStatusLabel(context, status)} (${state.countOf(status)})',
                isSelected: state.filter == status,
                inactiveBg: orderStatusBackground(status, isDark),
                inactiveText: orderStatusColor(status),
                onTap: () => context.read<OrdersCubit>().selectFilter(status),
              ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.title,
    required this.isSelected,
    required this.inactiveBg,
    required this.inactiveText,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final Color inactiveBg;
  final Color inactiveText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : inactiveBg,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          title,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isSelected ? Colors.white : inactiveText,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                "assets/icons/bag.svg",
                width: 100.w,
                height: 100.h,
                colorFilter: ColorFilter.mode(
                  theme.colorScheme.onTertiary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                context.l10n.noOrdersToDisplay,
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
