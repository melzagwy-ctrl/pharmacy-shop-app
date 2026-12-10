import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/core/di/injection.dart';
import 'package:pharmacy_shop/features/cart/domain/entities/cart_item.dart';
import 'package:pharmacy_shop/features/cart/domain/repositories/cart_repository.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/domain/repositories/products_repository.dart';
import 'package:pharmacy_shop/features/products/presentation/cubit/products_cubit.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/owner_products_page.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/product_details_page.dart';

class FakeProductsRepository implements ProductsRepository {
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
      Product(
        id: 'p2',
        name: 'فيتامين سي 1000',
        category: 'فيتامينات',
        price: 90.5,
        quantity: 3,
      ),
      Product(
        id: 'p3',
        name: 'شراب كحة للأطفال',
        category: 'أدوية برد',
        price: 42,
        quantity: 0,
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

class FakeCartRepository implements CartRepository {
  final List<CartItem> _items = <CartItem>[];

  @override
  Future<List<CartItem>> getItems() async => _items;

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateQuantity(String productId, int quantity) async {}

  @override
  Future<void> removeItem(String productId) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  setUp(() {
    getIt.reset();
    getIt.registerFactory<ProductsCubit>(
      () => ProductsCubit(FakeProductsRepository()),
    );
    getIt.registerFactory<CartCubit>(() => CartCubit(FakeCartRepository()));
  });

  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
    tester.view.physicalSize = Size(size.width * 2, size.height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: child));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('شاشة تفاصيل المنتج بتترسم من غير overflow', (
    WidgetTester tester,
  ) async {
    await pumpAt(
      tester,
      const Size(390, 844),
      BlocProvider<CartCubit>(
        create: (_) => getIt<CartCubit>(),
        child: const ProductDetailsPage(
          product: Product(
            id: 'p2',
            name: 'فيتامين سي 1000',
            category: 'فيتامينات',
            price: 90.5,
            quantity: 3,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('فيتامين سي 1000'), findsOneWidget);
    expect(find.text('أضف للسلة'), findsOneWidget);
  });

  testWidgets('شاشة تفاصيل منتج خلص بتبين إنه مش متاح', (
    WidgetTester tester,
  ) async {
    await pumpAt(
      tester,
      const Size(390, 844),
      BlocProvider<CartCubit>(
        create: (_) => getIt<CartCubit>(),
        child: const ProductDetailsPage(
          product: Product(
            id: 'p3',
            name: 'شراب كحة للأطفال',
            category: 'أدوية برد',
            price: 42,
            quantity: 0,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('المنتج خلص'), findsOneWidget);
  });

  testWidgets('زرار منتج جديد بيفتح فورم الإضافة', (WidgetTester tester) async {
    await pumpAt(tester, const Size(390, 844), const OwnerProductsPage());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('اسم المنتج'), findsOneWidget);
  });

  testWidgets('لوحة المالك بتعرض كروت الملخص والمنتجات', (
    WidgetTester tester,
  ) async {
    await pumpAt(tester, const Size(390, 844), const OwnerProductsPage());

    expect(tester.takeException(), isNull);
    expect(find.text('المنتجات'), findsOneWidget);
    expect(find.text('نواقص'), findsOneWidget);
    expect(find.text('قرب يخلص'), findsOneWidget);
    expect(find.text('منتج جديد'), findsOneWidget);
  });
}
