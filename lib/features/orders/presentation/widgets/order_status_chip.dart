import 'package:flutter/material.dart';

import '../../../../app/app_colors.dart';
import '../../domain/entities/order.dart';

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  Color get _color => switch (status) {
    OrderStatus.pending => AppColors.accent,
    OrderStatus.accepted => AppColors.primary,
    OrderStatus.ready => AppColors.success,
    OrderStatus.delivered => AppColors.textSecondary,
    OrderStatus.rejected => AppColors.danger,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}
