import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/auth/domain/entities/app_user.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/cubit/auth_state.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/not_owner_page.dart';
import '../features/products/presentation/pages/owner_products_page.dart';
import '../features/products/presentation/pages/shop_page.dart';
import 'app_colors.dart';
import 'app_config.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (BuildContext context, AuthState state) {
        return switch (state) {
          AuthSignedIn(:final user) =>
            config.flavor == AppFlavor.owner
                ? switch (user.role) {
                    AppRole.owner => const OwnerProductsPage(),
                    AppRole.user => NotOwnerPage(email: user.email),
                    AppRole.unknown => NotOwnerPage.unverified(email: user.email),
                  }
                : const ShopPage(),
          AuthSignedOut() => LoginPage(config: config),
          AuthError() => LoginPage(config: config),
          _ => const _AuthSplash(),
        };
      },
    );
  }
}

class _AuthSplash extends StatelessWidget {
  const _AuthSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SizedBox(
          height: 32,
          width: 32,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    );
  }
}
