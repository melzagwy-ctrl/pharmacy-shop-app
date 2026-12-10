import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../app/app_nav_bar.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/product_filter_bar.dart';
import '../../../../core/widgets/products_grid.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../favorites/domain/entities/favorite_product.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../favorites/presentation/cubit/favorites_state.dart';
import '../../domain/entities/product.dart';
import '../cubit/products_cubit.dart';
import 'product_details_page.dart';
import '../cubit/products_state.dart';
import '../widgets/product_card.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ProductsCubit>(
          create: (_) => getIt<ProductsCubit>()
            ..hideInactive()
            ..loadProducts(),
        ),
        BlocProvider<CartCubit>(create: (_) => getIt<CartCubit>()..loadCart()),
        BlocProvider<FavoritesCubit>(
          create: (_) => getIt<FavoritesCubit>()..load(),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: AdaptiveContent(
            maxWidth: 1100,
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (BuildContext context, ProductsState state) {
                final ProductsCubit cubit = context.read<ProductsCubit>();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _GreetingHeader(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: TextField(
                        onChanged: cubit.search,
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن دواء أو منتج',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: _PromoBanner(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    CategoryRow(
                      categories: cubit.categories,
                      selectedCategory: null,
                      onCategorySelected: cubit.selectCategory,
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Text(
                        'الأكثر طلباً',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: switch (state) {
                        ProductsLoading() => const AsyncLoadingView(),
                        ProductsEmpty() => const AsyncEmptyView(
                          message: 'مفيش منتجات مطابقة. جرب بحث أو قسم تاني.',
                        ),
                        ProductsError(:final failure) => AsyncErrorView(
                          message: failure.message,
                          onRetry: cubit.loadProducts,
                        ),
                        ProductsLoaded(:final List<Product> products) =>
                          ProductsGrid(
                            itemCount: products.length,
                            itemBuilder: (BuildContext context, int index) =>
                                ProductCard(
                                  product: products[index],
                                  isFavorite:
                                      context.watch<FavoritesCubit>().state
                                          is FavoritesLoaded &&
                                      (context.watch<FavoritesCubit>().state
                                              as FavoritesLoaded)
                                          .contains(products[index].id),
                                  onToggleFavorite: () =>
                                      _toggleFavorite(context, products[index]),
                                  onAdd: () =>
                                      _addToCart(context, products[index]),
                                  onTap: () =>
                                      _openDetails(context, products[index]),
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
        bottomNavigationBar: const AppNavBar(currentIndex: 0),
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, Product product) async {
    await context.read<FavoritesCubit>().toggle(
      FavoriteProduct(
        productId: product.id,
        name: product.name,
        category: product.category,
        price: product.price,
      ),
    );
  }

  void _openDetails(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<CartCubit>.value(
          value: context.read<CartCubit>(),
          child: ProductDetailsPage(product: product),
        ),
      ),
    );
  }

  void _addToCart(BuildContext context, Product product) {
    context.read<CartCubit>().addProduct(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name} اتضاف للسلة')));
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أهلاً بيك',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'إيه اللي محتاجه النهاردة؟',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 44,
            width: 44,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_liquid_outlined,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: const Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'خصم 10% على الفيتامينات',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'العرض ساري لفترة محدودة',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          Icon(Icons.local_offer_outlined, color: Colors.white, size: 28),
        ],
      ),
    );
  }
}
