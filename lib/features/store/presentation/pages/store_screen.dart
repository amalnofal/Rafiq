import 'dart:async';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/main_header.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/presentation/cubit/products_cubit.dart';
import 'package:rafiq/features/store/presentation/pages/cart_screen.dart';
import 'package:rafiq/features/store/presentation/pages/orders_screen.dart';
import 'package:rafiq/features/store/presentation/pages/product_details_screen.dart';
import 'package:rafiq/features/store/presentation/widgets/add_product_dialog.dart';
import 'package:rafiq/features/store/presentation/widgets/product_card_item.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductsCubit>()..load(),
      child: const _StoreView(),
    );
  }
}

class _StoreView extends StatefulWidget {
  const _StoreView();

  @override
  State<_StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends State<_StoreView> {
  Timer? _debounce;

  /// The tab's primary controller (given by `MainLayout`, so a tap on the
  /// active tab can scroll it to the top).
  ScrollController? _scrollController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = PrimaryScrollController.of(context);
    if (controller == _scrollController) return;
    _scrollController?.removeListener(_onScroll);
    _scrollController = controller..addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController!.position;
    if (position.pixels >= position.maxScrollExtent - 50) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) context.read<ProductsCubit>().search(value);
    });
  }

  void _openProductDialog([ProductEntity? product]) {
    final cubit = context.read<ProductsCubit>();
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AddProductDialog(product: product),
      ),
    );
  }

  void _onDeleteProduct(ProductEntity product) {
    final cubit = context.read<ProductsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => CustomInfoDialog(
        title: "${context.l10n.deleteAction} ${product.name}?",
        description: context.l10n.deleteDialogMessage,
        confirmBtnText: context.l10n.deleteAction,
        mainColor: AppColors.kStatusError,
        onConfirm: () async {
          Navigator.pop(dialogContext);
          final errorKey = await cubit.delete(product.id);
          if (!mounted) return;
          if (errorKey == null) {
            showSnackBar(context, context.l10n.productDeletedSuccessfully);
          } else {
            showSnackBar(
              context,
              errorMessage(context, errorKey),
              isError: true,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ProfileCubit>().user;
    final isAdmin = user?.role == UserType.admin;

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      hasMainBottomNav: true,
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: _openProductDialog,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: Column(
        children: [
          MainHeader(
            title: context.l10n.store,
            icon: "assets/icons/cart.svg",
            onIconTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
            secondIcon: "assets/icons/bag.svg",
            onSecondIconTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrdersScreen(isAdmin: isAdmin),
                ),
              );
            },
            searchHintText: context.l10n.searchProductHint,
            onSearchChanged: _onSearchChanged,
            onClearSearch: () {
              _debounce?.cancel();
              context.read<ProductsCubit>().search('');
            },
          ),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state.isLoading && state.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.errorKey != null && state.products.isEmpty) {
                  return ErrorStateView(
                    errorKey: state.errorKey,
                    onRetry: () => context.read<ProductsCubit>().load(),
                  );
                }
                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () => context.read<ProductsCubit>().load(),
                      child: state.products.isEmpty
                          ? _EmptyList(query: state.query)
                          : _ProductGrid(
                              state: state,
                              isAdmin: isAdmin,
                              onEdit: _openProductDialog,
                              onDelete: _onDeleteProduct,
                            ),
                    ),
                    if (state.isBusy)
                      const Positioned.fill(child: LoadingOverlay()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 150.h),
        if (query.isNotEmpty)
          Center(
            child: Text(
              context.l10n.noMatchingResults(query),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
      ],
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.state,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductsState state;
  final bool isAdmin;
  final void Function(ProductEntity product) onEdit;
  final void Function(ProductEntity product) onDelete;

  @override
  Widget build(BuildContext context) {
    final products = state.products;
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCardItem(
          product: product,
          isAdmin: isAdmin,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(
                  productId: product.id,
                  product: product,
                ),
              ),
            );
          },
          onDelete: () => onDelete(product),
          onEdit: () => onEdit(product),
        );
      },
    );
  }
}
