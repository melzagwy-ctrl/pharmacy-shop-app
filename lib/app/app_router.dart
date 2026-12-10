import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/cart/presentation/pages/cart_page.dart';
import '../core/di/injection.dart';
import '../features/orders/presentation/cubit/orders_cubit.dart';
import '../features/orders/presentation/pages/checkout_page.dart';
import '../features/orders/presentation/pages/orders_page.dart';
import '../features/orders/presentation/pages/owner_orders_page.dart';
import '../features/products/presentation/pages/owner_products_page.dart';
import '../features/products/presentation/pages/shop_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';

class AppRoutes {
  const AppRoutes._();

  static const String ownerProducts = '/owner/products';
  static const String shop = '/shop';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';
  static const String checkout = '/checkout';
  static const String ownerOrders = '/owner/orders';
}

Map<String, WidgetBuilder> buildRoutes() {
  return <String, WidgetBuilder>{
    AppRoutes.ownerProducts: (_) => const OwnerProductsPage(),
    AppRoutes.shop: (_) => const ShopPage(),
    AppRoutes.cart: (_) => const CartPage(),
    AppRoutes.orders: (_) => const OrdersPage(),
    AppRoutes.profile: (_) => const ProfilePage(),
    AppRoutes.checkout: (_) => BlocProvider<OrdersCubit>(
      create: (_) => getIt<OrdersCubit>(),
      child: const CheckoutPage(),
    ),
    AppRoutes.ownerOrders: (_) => const OwnerOrdersPage(),
  };
}
