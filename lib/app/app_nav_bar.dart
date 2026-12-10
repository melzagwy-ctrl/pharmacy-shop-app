import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../features/cart/presentation/cubit/cart_state.dart';
import 'app_router.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  static const List<String> _routes = <String>[
    AppRoutes.shop,
    AppRoutes.cart,
    AppRoutes.orders,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CartCubit>(
      create: (_) => getIt<CartCubit>()..loadCart(),
      child: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState state) {
          final int count = state is CartLoaded ? state.itemCount : 0;

          return NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (int index) {
              if (index == currentIndex) {
                return;
              }
              Navigator.of(context).pushNamedAndRemoveUntil(
                _routes[index],
                (Route<dynamic> route) => route.isFirst,
              );
            },
            destinations: <Widget>[
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'المتجر',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'السلة',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'طلباتي',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'حسابي',
              ),
            ],
          );
        },
      ),
    );
  }
}
