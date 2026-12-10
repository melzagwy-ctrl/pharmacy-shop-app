import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/app/app_config.dart';
import 'package:pharmacy_shop/app/auth_gate.dart';
import 'package:pharmacy_shop/features/auth/domain/entities/app_user.dart';
import 'package:pharmacy_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacy_shop/features/auth/presentation/cubit/auth_cubit.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.user);

  final AppUser user;

  @override
  Stream<AppUser?> watchAuthState() => Stream<AppUser?>.value(user);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => user;

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async => user;

  @override
  Future<AppUser> loadProfile() async => user;

  @override
  Future<void> signOut() async {}
}

Future<void> pumpGate(WidgetTester tester, AppUser user) async {
  final AuthCubit cubit = AuthCubit(_FakeAuthRepository(user))..watchAuthState();

  await tester.pumpWidget(
    BlocProvider<AuthCubit>.value(
      value: cubit,
      child: const MaterialApp(
        locale: Locale('ar'),
        home: AuthGate(config: ownerConfig),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('دور مش معروف بيقفل شاشات المالك ويطلب المحاولة تاني', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      const AppUser(
        uid: 'u1',
        email: 'owner@example.com',
        name: 'مالك',
        role: AppRole.unknown,
      ),
    );

    expect(find.text('مش قادرين نقرا بيانات الحساب'), findsOneWidget);
    expect(find.text('جرب تاني'), findsOneWidget);
    expect(find.text('مخزون الصيدلية'), findsNothing);
  });

  testWidgets('دور عميل على نسخة المالك بيمنع الدخول للمخزون', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      const AppUser(
        uid: 'u2',
        email: 'user@example.com',
        name: 'عميل',
        role: AppRole.user,
      ),
    );

    expect(find.text('الحساب ده مش حساب مالك'), findsOneWidget);
    expect(find.text('مخزون الصيدلية'), findsNothing);
  });
}
