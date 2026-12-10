import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/app/app_config.dart';
import 'package:pharmacy_shop/app/app_router.dart';
import 'package:pharmacy_shop/app/auth_gate.dart';
import 'package:pharmacy_shop/core/di/injection.dart';
import 'package:pharmacy_shop/core/error/app_exception.dart';
import 'package:pharmacy_shop/features/auth/domain/entities/app_user.dart';
import 'package:pharmacy_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacy_shop/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:pharmacy_shop/features/cart/domain/entities/cart_item.dart';
import 'package:pharmacy_shop/features/cart/domain/repositories/cart_repository.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:pharmacy_shop/features/favorites/domain/entities/favorite_product.dart';
import 'package:pharmacy_shop/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pharmacy_shop/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pharmacy_shop/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:pharmacy_shop/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:pharmacy_shop/features/orders/domain/entities/order.dart';
import 'package:pharmacy_shop/features/orders/presentation/pages/orders_page.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/domain/repositories/products_repository.dart';
import 'package:pharmacy_shop/features/products/presentation/cubit/products_cubit.dart';

class _FailingOrdersDataSource implements OrdersRemoteDataSource {
  _FailingOrdersDataSource(this.code);

  final String code;

  @override
  Stream<List<Order>> watchMyOrders(String userId) => Stream<List<Order>>.error(
    FirebaseException(plugin: 'cloud_firestore', code: code),
  );

  @override
  Stream<List<Order>> watchAllOrders() => Stream<List<Order>>.error(
    FirebaseException(plugin: 'cloud_firestore', code: code),
  );

  @override
  Future<void> placeOrder(Order order) async {}

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {}
}

class _FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  void emit(AppUser? user) => _controller.add(user);

  @override
  Stream<AppUser?> watchAuthState() => _controller.stream;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<AppUser> loadProfile() async => throw UnimplementedError();

  @override
  Future<void> signOut() async => emit(null);
}

class _FakeProductsRepository implements ProductsRepository {
  @override
  Stream<List<Product>> watchProducts() async* {
    yield const <Product>[
      Product(
        id: 'p1',
        name: 'بانادول 24 قرص',
        category: 'مسكنات',
        price: 25,
        quantity: 40,
      ),
    ];
  }

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}
}

class _FakeCartRepository implements CartRepository {
  @override
  Future<List<CartItem>> getItems() async => <CartItem>[];

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateQuantity(String productId, int quantity) async {}

  @override
  Future<void> removeItem(String productId) async {}

  @override
  Future<void> clear() async {}
}

class _FakeFavoritesRepository implements FavoritesRepository {
  @override
  Future<List<FavoriteProduct>> getFavorites() async => <FavoriteProduct>[];

  @override
  Future<bool> isFavorite(String productId) async => false;

  @override
  Future<void> toggle(FavoriteProduct product) async {}

  @override
  Future<void> remove(String productId) async {}
}

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerFactory<ProductsCubit>(
      () => ProductsCubit(_FakeProductsRepository()),
    );
    getIt.registerFactory<CartCubit>(() => CartCubit(_FakeCartRepository()));
    getIt.registerFactory<FavoritesCubit>(
      () => FavoritesCubit(_FakeFavoritesRepository()),
    );
  });

  Future<Object?> catchFirst(Stream<Object?> stream) async {
    try {
      await stream.first;
      return null;
    } catch (error) {
      return error;
    }
  }

  test('رفض قراءة الطلبات بيوصل برسالة صلاحيات مش رسالة نت', () async {
    final OrdersRepositoryImpl repository = OrdersRepositoryImpl(
      _FailingOrdersDataSource('permission-denied'),
    );

    final Object? caught = await catchFirst(repository.watchMyOrders('u1'));

    expect(caught, isA<AppException>());
    expect((caught! as AppException).message, contains('مش مسموح'));
  });

  test('انقطاع الشبكة في الطلبات بيوصل برسالة النت', () async {
    final OrdersRepositoryImpl repository = OrdersRepositoryImpl(
      _FailingOrdersDataSource('unavailable'),
    );

    final Object? caught = await catchFirst(repository.watchMyOrders('u1'));

    expect(caught, isA<NetworkException>());
  });

  testWidgets('شاشة طلباتي مش بتعمل استعلام قبل تسجيل الدخول', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final AuthCubit authCubit = AuthCubit(_FakeAuthRepository())
      ..watchAuthState();

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: const MaterialApp(locale: Locale('ar'), home: OrdersPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لازم تسجل دخول عشان تشوف طلباتك.'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('تسجيل الخروج بيرجع على شاشة الدخول', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final _FakeAuthRepository repository = _FakeAuthRepository();
    final AuthCubit authCubit = AuthCubit(repository)..watchAuthState();
    repository.emit(
      const AppUser(
        uid: 'u9',
        email: 'customer@example.com',
        name: 'عميل',
        role: AppRole.user,
      ),
    );

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          home: const AuthGate(config: userConfig),
          routes: buildRoutes(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الخروج'), findsOneWidget);

    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(find.text('سجل دخولك تكمل من مكانك'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsNothing);
  });
}
