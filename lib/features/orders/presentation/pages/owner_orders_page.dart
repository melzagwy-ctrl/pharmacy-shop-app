import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/order_status_chip.dart';

class OwnerOrdersPage extends StatelessWidget {
  const OwnerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersCubit>(
      create: (_) => getIt<OrdersCubit>()..watchAllOrders(),
      child: Scaffold(
        appBar: AppBar(title: const Text('طلبات العملاء')),
        body: SafeArea(
          child: AdaptiveContent(
            maxWidth: 900,
            child: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (BuildContext context, OrdersState state) {
                final OrdersCubit cubit = context.read<OrdersCubit>();

                return switch (state) {
                  OrdersLoading() => const AsyncLoadingView(),
                  OrdersEmpty() => const AsyncEmptyView(
                    message: 'مفيش طلبات لسه.',
                  ),
                  OrdersError(:final failure) => AsyncErrorView(
                    message: failure.message,
                    onRetry: cubit.reload,
                  ),
                  OrdersLoaded() => ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: state.orders.length,
                    itemBuilder: (BuildContext context, int index) =>
                        _OwnerOrderCard(
                          order: state.orders[index],
                          cubit: cubit,
                        ),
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

class _OwnerOrderCard extends StatelessWidget {
  const _OwnerOrderCard({required this.order, required this.cubit});

  final Order order;
  final OrdersCubit cubit;

  Future<void> _call(BuildContext context) async {
    final Uri uri = Uri(scheme: 'tel', path: order.phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    await Clipboard.setData(ClipboardData(text: order.phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('تم نسخ رقم الموبايل')));
  }

  Future<void> _moveTo(BuildContext context, OrderStatus status) async {
    final String? error = await cubit.updateStatus(order.id, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'تم تحديث الطلب إلى ${status.label}')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      order.customerName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.itemCount} صنف · ${formatPrice(order.total)} · ${order.deliveryType.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (order.deliveryType == DeliveryType.delivery &&
              order.address.isNotEmpty)
            Text(
              'العنوان: ${order.address}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          if (order.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'ملاحظات: ${order.note}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () => _call(context),
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text(order.phone),
              ),
              if (order.status == OrderStatus.pending)
                FilledButton(
                  onPressed: () => _moveTo(context, OrderStatus.accepted),
                  child: const Text('قبول'),
                ),
              if (order.status == OrderStatus.accepted)
                FilledButton(
                  onPressed: () => _moveTo(context, OrderStatus.ready),
                  child: const Text('جاهز'),
                ),
              if (order.status == OrderStatus.ready)
                FilledButton(
                  onPressed: () => _moveTo(context, OrderStatus.delivered),
                  child: const Text('تم التسليم'),
                ),
              if (!order.status.isFinished)
                TextButton(
                  onPressed: () => _moveTo(context, OrderStatus.rejected),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  child: const Text('رفض'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
