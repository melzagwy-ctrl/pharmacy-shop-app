import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/category_style.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product.dart';
import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';

class StockFilterPage extends StatelessWidget {
  const StockFilterPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsCubit>(
      create: (_) => getIt<ProductsCubit>()..loadProducts(),
      child: DefaultTabController(
        length: 2,
        initialIndex: initialTab,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('متابعة المخزون'),
            bottom: const TabBar(
              tabs: <Widget>[
                Tab(text: 'كمية قليلة'),
                Tab(text: 'قرب ينتهي'),
              ],
            ),
          ),
          body: SafeArea(
            child: AdaptiveContent(
              maxWidth: 900,
              child: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (BuildContext context, ProductsState state) {
                  final ProductsCubit cubit = context.read<ProductsCubit>();

                  if (state is ProductsLoading) {
                    return const AsyncLoadingView();
                  }
                  if (state is ProductsError) {
                    return AsyncErrorView(
                      message: state.failure.message,
                      onRetry: cubit.loadProducts,
                    );
                  }

                  final List<Product> all = switch (state) {
                    ProductsLoaded() => state.products,
                    _ => <Product>[],
                  };
                  final List<Product> lowStock = all
                      .where((Product p) => p.isLowStock)
                      .toList();
                  final List<Product> expiring = all
                      .where((Product p) => p.isExpiringSoon)
                      .toList();

                  return TabBarView(
                    children: <Widget>[
                      _ProductList(
                        products: lowStock,
                        emptyMessage: 'مفيش منتجات كميتها قليلة.',
                      ),
                      _ProductList(
                        products: expiring,
                        emptyMessage: 'مفيش منتجات هتنتهي خلال 30 يوم.',
                        showExpiry: true,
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
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.products,
    required this.emptyMessage,
    this.showExpiry = false,
  });

  final List<Product> products;
  final String emptyMessage;
  final bool showExpiry;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return AsyncEmptyView(message: emptyMessage);
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        final CategoryStyle style = styleForCategory(product.category);
        final Color color = product.quantity <= 0
            ? AppColors.danger
            : AppColors.warning;

        return Container(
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
                      showExpiry && product.expiryDate != null
                          ? 'ينتهي ${_date(product.expiryDate!)} · ${formatPrice(product.price)}'
                          : '${product.category} · ${formatPrice(product.price)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${product.quantity}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
