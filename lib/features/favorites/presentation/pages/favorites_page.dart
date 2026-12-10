import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/favorite_product.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FavoritesCubit>(
      create: (_) => getIt<FavoritesCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('المفضلة')),
        body: SafeArea(
          child: AdaptiveContent(
            maxWidth: 900,
            child: BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (BuildContext context, FavoritesState state) {
                final FavoritesCubit cubit = context.read<FavoritesCubit>();

                return switch (state) {
                  FavoritesLoading() => const AsyncLoadingView(),
                  FavoritesEmpty() => const AsyncEmptyView(
                    message: 'مفيش حاجة في المفضلة. اضغط القلب على أي منتج.',
                  ),
                  FavoritesError(:final failure) => AsyncErrorView(
                    message: failure.message,
                    onRetry: cubit.load,
                  ),
                  FavoritesLoaded() => ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (BuildContext context, int index) {
                      final FavoriteProduct item = state.items[index];
                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.name,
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
                                    '${item.category} · ${formatPrice(item.price)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'شيل من المفضلة',
                              onPressed: () => cubit.remove(item.productId),
                              icon: const Icon(
                                Icons.favorite,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }
}
