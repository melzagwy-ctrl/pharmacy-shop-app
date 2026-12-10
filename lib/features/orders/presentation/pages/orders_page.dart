import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../app/app_nav_bar.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/order_status_chip.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthCubit>().state;
    final String userId = auth is AuthSignedIn ? auth.user.uid : '';

    if (userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('طلباتي')),
        body: const SafeArea(
          bottom: false,
          child: AdaptiveContent(
            child: AsyncEmptyView(message: 'لازم تسجل دخول عشان تشوف طلباتك.'),
          ),
        ),
        bottomNavigationBar: const AppNavBar(currentIndex: 2),
      );
    }

    return BlocProvider<OrdersCubit>(
      create: (_) => getIt<OrdersCubit>()..watchMyOrders(userId),
      child: Scaffold(
        appBar: AppBar(title: const Text('طلباتي')),
        body: SafeArea(
          bottom: false,
          child: AdaptiveContent(
            child: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (BuildContext context, OrdersState state) {
                final OrdersCubit cubit = context.read<OrdersCubit>();

                return switch (state) {
                  OrdersLoading() => const AsyncLoadingView(),
                  OrdersEmpty() => const AsyncEmptyView(
                    message: 'مفيش طلبات لسه. أول ما تعمل طلب هيتسجل هنا.',
                  ),
                  OrdersError(:final failure) => AsyncErrorView(
                    message: failure.message,
                    onRetry: cubit.reload,
                  ),
                  OrdersLoaded() => ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: state.orders.length,
                    itemBuilder: (BuildContext context, int index) =>
                        _OrderTile(
                          order: state.orders[index],
                          onReorder: () =>
                              _reorder(context, state.orders[index]),
                        ),
                  ),
                };
              },
            ),
          ),
        ),
        bottomNavigationBar: const AppNavBar(currentIndex: 2),
      ),
    );
  }

  Future<void> _reorder(BuildContext context, Order order) async {
    final CartCubit cartCubit = getIt<CartCubit>();
    await cartCubit.loadCart();
    for (final OrderItem item in order.items) {
      for (int i = 0; i < item.quantity; i++) {
        await cartCubit.addProduct(
          Product(
            id: item.productId,
            name: item.name,
            category: '',
            price: item.price,
            quantity: 1,
          ),
        );
      }
    }
    if (!context.mounted) return;
    Navigator.of(context).pushNamed('/cart');
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onReorder});

  final Order order;
  final VoidCallback onReorder;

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
                child: Text(
                  'طلب ${shortDate(order.createdAt)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${order.itemCount} صنف · ${formatPrice(order.total)} · ${order.deliveryType.label}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _StatusTrack(status: order.status),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              TextButton.icon(
                onPressed: () => _showItems(context),
                icon: const Icon(Icons.list_alt_outlined, size: 18),
                label: const Text('تفاصيل الطلب'),
              ),
              const Spacer(),
              if (order.status == OrderStatus.delivered)
                TextButton.icon(
                  onPressed: onReorder,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('اطلب تاني'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showItems(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'طلب ${shortDate(order.createdAt)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...order.items.map(
              (OrderItem item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${item.name} × ${item.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      formatPrice(item.total),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'الإجمالي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  formatPrice(order.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            if (order.note.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'ملاحظات: ${order.note}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String shortDate(DateTime date) {
  final String minute = date.minute.toString().padLeft(2, '0');
  return '${date.day}/${date.month} ${date.hour}:$minute';
}

class _StatusTrack extends StatelessWidget {
  const _StatusTrack({required this.status});

  final OrderStatus status;

  static const List<OrderStatus> _steps = <OrderStatus>[
    OrderStatus.pending,
    OrderStatus.accepted,
    OrderStatus.ready,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.rejected) {
      return const Row(
        children: <Widget>[
          Icon(Icons.cancel_outlined, size: 18, color: AppColors.danger),
          SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'الطلب مرفوض. كلم الصيدلية لو محتاج تعرف السبب.',
              style: TextStyle(fontSize: 12, color: AppColors.danger),
            ),
          ),
        ],
      );
    }

    final int currentIndex = _steps.indexOf(status);

    return Row(
      children: List<Widget>.generate(_steps.length * 2 - 1, (int index) {
        if (index.isOdd) {
          final int stepIndex = index ~/ 2;
          final bool done = stepIndex < currentIndex;
          return Expanded(
            child: Container(
              height: 3,
              color: done ? AppColors.primary : AppColors.outline,
            ),
          );
        }

        final int stepIndex = index ~/ 2;
        final bool reached = stepIndex <= currentIndex;
        return Column(
          children: <Widget>[
            Container(
              height: 18,
              width: 18,
              decoration: BoxDecoration(
                color: reached ? AppColors.primary : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: reached ? AppColors.primary : AppColors.outline,
                  width: 2,
                ),
              ),
              child: reached
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 4),
            Text(
              _steps[stepIndex].label,
              style: TextStyle(
                fontSize: 10,
                color: reached ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}
