import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/widgets/adaptive_content.dart';
import '../cubit/auth_cubit.dart';

class NotOwnerPage extends StatelessWidget {
  const NotOwnerPage({super.key, required this.email}) : unverified = false;

  const NotOwnerPage.unverified({super.key, required this.email})
    : unverified = true;

  final String email;
  final bool unverified;

  @override
  Widget build(BuildContext context) {
    final AuthCubit cubit = context.read<AuthCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(unverified ? 'مش قادرين نتأكد' : 'حساب غير مسموح'),
      ),
      body: SafeArea(
        child: AdaptiveContent(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(
                      unverified ? Icons.cloud_off_outlined : Icons.lock_outline,
                      size: 52,
                      color: unverified ? AppColors.warning : AppColors.accent,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      unverified
                          ? 'مش قادرين نقرا بيانات الحساب'
                          : 'الحساب ده مش حساب مالك',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      unverified
                          ? 'دخلت الحساب خلاص، بس مش قادرين نقرا صلاحيته من قاعدة '
                                'البيانات. اتأكد من النت وجرب تاني.'
                          : 'الإيميل اللي داخل بيه مش متسجل كمالك في قاعدة البيانات، '
                                'فمش هينفع تضيف أو تعدل منتجات. سجّل خروج وادخل بحساب المالك.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (unverified) ...<Widget>[
                      FilledButton(
                        onPressed: cubit.reloadProfile,
                        child: const Text('جرب تاني'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    OutlinedButton(
                      onPressed: cubit.signOut,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.outline),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                      ),
                      child: const Text('تسجيل الخروج'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
