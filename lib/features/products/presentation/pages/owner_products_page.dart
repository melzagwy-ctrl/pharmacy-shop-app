import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../app/app_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/category_style.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/product_filter_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product.dart';
import '../cubit/products_cubit.dart';
import '../widgets/product_form_sheet.dart';
import 'stock_filter_page.dart';
import '../cubit/products_state.dart';

class OwnerProductsPage extends StatelessWidget {
  const OwnerProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..loadProducts(),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          appBar: AppBar(
            title: const Text('مخزون الصيدلية'),
            actions: <Widget>[
              IconButton(
                tooltip: 'طلبات العملاء',
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.ownerOrders),
                icon: const Icon(Icons.receipt_long_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('منتج جديد'),
          ),
          body: SafeArea(
            bottom: false,
            child: AdaptiveContent(
              maxWidth: 1100,
              child: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (BuildContext context, ProductsState state) {
                  final ProductsCubit cubit = context.read<ProductsCubit>();
                  final List<Product> products = state is ProductsLoaded
                      ? state.products
                      : <Product>[];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (state is ProductsLoaded)
                        _StockSummary(
                          products: products,
                          onOpenStock: (int tab) => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StockFilterPage(initialTab: tab),
                            ),
                          ),
                        ),
                      ProductFilterBar(
                        categories: cubit.categories,
                        selectedCategory: null,
                        onQueryChanged: cubit.search,
                        onCategorySelected: cubit.selectCategory,
                      ),
                      Expanded(
                        child: switch (state) {
                          ProductsLoading() => const AsyncLoadingView(),
                          ProductsEmpty() => const AsyncEmptyView(
                            message: 'لسه مفيش منتجات. أضف أول منتج.',
                          ),
                          ProductsError(:final failure) => AsyncErrorView(
                            message: failure.message,
                            onRetry: cubit.loadProducts,
                          ),
                          ProductsLoaded() => ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              96,
                            ),
                            itemCount: products.length,
                            itemBuilder: (BuildContext context, int index) =>
                                _OwnerProductTile(
                                  product: products[index],
                                  onEdit: () => _openForm(
                                    context,
                                    product: products[index],
                                    categories: cubit.categories,
                                  ),
                                  onDelete: () =>
                                      _confirmDelete(context, products[index]),
                                ),
                          ),
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    Product? product,
    List<String> categories = const <String>[],
  }) async {
    final ProductsCubit cubit = context.read<ProductsCubit>();
    final Product? result = await ProductFormSheet.show(
      context,
      product: product,
      categories: categories.isEmpty ? cubit.categories : categories,
    );
    if (result == null) return;

    final String? error = await cubit.saveProduct(result);
    if (!context.mounted) return;

    _showMessage(context, error ?? 'تم الحفظ');
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final ProductsCubit cubit = context.read<ProductsCubit>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('متأكد إنك عايز تحذف "${product.name}"؟'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final String? error = await cubit.deleteProduct(product.id);
    if (!context.mounted) return;

    _showMessage(context, error ?? 'تم الحذف');
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StockSummary extends StatelessWidget {
  const _StockSummary({required this.products, required this.onOpenStock});

  final List<Product> products;
  final void Function(int tab) onOpenStock;

  @override
  Widget build(BuildContext context) {
    final int total = products.length;
    final int outOfStock = products
        .where((Product p) => p.quantity <= 0)
        .length;
    final int lowStock = products
        .where((Product p) => p.quantity > 0 && p.quantity <= 5)
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryCard(
              label: 'المنتجات',
              value: '$total',
              color: AppColors.primary,
              icon: Icons.inventory_2_outlined,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: GestureDetector(
              onTap: () => onOpenStock(0),
              child: _SummaryCard(
                label: 'نواقص',
                value: '$outOfStock',
                color: AppColors.danger,
                icon: Icons.remove_shopping_cart_outlined,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: GestureDetector(
              onTap: () => onOpenStock(1),
              child: _SummaryCard(
                label: 'قرب يخلص',
                value: '$lowStock',
                color: AppColors.warning,
                icon: Icons.hourglass_bottom_outlined,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerProductTile extends StatelessWidget {
  const _OwnerProductTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final CategoryStyle style = styleForCategory(product.category);

    final Color quantityColor = product.quantity <= 0
        ? AppColors.danger
        : product.quantity <= 5
        ? AppColors.warning
        : AppColors.success;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: <Widget>[
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(style.icon, color: style.color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.category} · ${formatPrice(product.price)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: quantityColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              '${product.quantity}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: quantityColor,
              ),
            ),
          ),
          IconButton(
            tooltip: 'تعديل',
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
