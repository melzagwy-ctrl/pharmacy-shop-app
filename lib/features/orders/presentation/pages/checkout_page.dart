import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _note = TextEditingController();
  DeliveryType _deliveryType = DeliveryType.delivery;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is AuthSignedIn) {
      _name.text = auth.user.name;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(List<CartItem> items) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthSignedIn) return;

    setState(() => _saving = true);

    final Order order = Order(
      id: '',
      userId: auth.user.uid,
      customerName: _name.text.trim(),
      phone: _phone.text.trim(),
      deliveryType: _deliveryType,
      address: _deliveryType == DeliveryType.delivery
          ? _address.text.trim()
          : '',
      note: _note.text.trim(),
      items: items.map(OrderItem.fromCartItem).toList(),
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );

    final String? error = await context.read<OrdersCubit>().placeOrder(order);

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    await context.read<CartCubit>().clear();
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('تم إرسال طلبك')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: SafeArea(
        child: AdaptiveContent(
          child: BlocBuilder<CartCubit, CartState>(
            builder: (BuildContext context, CartState state) {
              final List<CartItem> items = state is CartLoaded
                  ? state.items
                  : <CartItem>[];
              final double total = state is CartLoaded ? state.totalPrice : 0;

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: <Widget>[
                    Text(
                      '${items.length} صنف · ${formatPrice(total)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'الاسم',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (String? value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'اكتب اسمك'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: <TextInputFormatter>[
                        const AppNumberFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'رقم الموبايل',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (String? value) =>
                          (value ?? '').trim().length < 11
                          ? 'رقم غير صحيح'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SegmentedButton<DeliveryType>(
                      segments: const <ButtonSegment<DeliveryType>>[
                        ButtonSegment<DeliveryType>(
                          value: DeliveryType.delivery,
                          label: Text('توصيل'),
                          icon: Icon(Icons.local_shipping_outlined),
                        ),
                        ButtonSegment<DeliveryType>(
                          value: DeliveryType.pickup,
                          label: Text('استلام'),
                          icon: Icon(Icons.storefront_outlined),
                        ),
                      ],
                      selected: <DeliveryType>{_deliveryType},
                      onSelectionChanged: (Set<DeliveryType> selection) =>
                          setState(() => _deliveryType = selection.first),
                    ),
                    if (_deliveryType == DeliveryType.delivery) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _address,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'العنوان',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (String? value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'اكتب العنوان'
                            : null,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _note,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظات (اختياري)',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.payments_outlined,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'الدفع كاش عند الاستلام',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            formatPrice(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: _saving || items.isEmpty
                          ? null
                          : () => _submit(items),
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('تأكيد الطلب'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
