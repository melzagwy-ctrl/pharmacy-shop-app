import 'package:flutter/material.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/utils/category_style.dart';
import '../../../../core/widgets/product_artwork.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.showStock = false,
    this.onAdd,
    this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final Product product;

  final bool showStock;

  final VoidCallback? onAdd;

  final VoidCallback? onTap;

  final bool isFavorite;

  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final CategoryStyle style = styleForCategory(product.category);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                flex: 5,
                child: Container(
                  decoration: BoxDecoration(
                    color: style.color.withValues(alpha: 0.10),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.card),
                    ),
                  ),
                  child: Stack(
                    children: <Widget>[
                      Center(
                        child: ProductArtwork(
                          category: product.category,
                          width: 88,
                        ),
                      ),
                      Positioned(
                        top: AppSpacing.sm,
                        left: AppSpacing.sm,
                        child: StockBadge(
                          quantity: product.quantity,
                          showQuantity: showStock,
                        ),
                      ),
                      if (onToggleFavorite != null)
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton(
                            tooltip: 'المفضلة',
                            onPressed: onToggleFavorite,
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 20,
                              color: isFavorite
                                  ? AppColors.danger
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              formatPrice(product.price),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (onAdd != null)
                            _AddButton(
                              enabled: product.isAvailable,
                              onTap: onAdd!,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      width: 34,
      child: Material(
        color: enabled ? AppColors.primary : AppColors.outline,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: const Icon(Icons.add, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.quantity,
    this.showQuantity = false,
  });

  final int quantity;
  final bool showQuantity;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;

    if (quantity <= 0) {
      label = 'خلص';
      color = AppColors.danger;
    } else if (quantity <= 5) {
      label = 'آخر كمية';
      color = AppColors.warning;
    } else {
      label = 'متاح';
      color = AppColors.success;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        showQuantity ? '$label · $quantity' : label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
