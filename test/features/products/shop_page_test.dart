import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/core/di/injection.dart';
import 'package:pharmacy_shop/features/cart/domain/entities/cart_item.dart';
import 'package:pharmacy_shop/features/favorites/domain/entities/favorite_product.dart';
import 'package:pharmacy_shop/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pharmacy_shop/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:pharmacy_shop/features/cart/domain/repositories/cart_repository.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/domain/repositories/products_repository.dart';
import 'package:pharmacy_shop/features/products/presentation/cubit/products_cubit.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/shop_page.dart';
import 'package:pharmacy_shop/features/products/presentation/widgets/product_card.dart';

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
    getIt.registerFactory<FavoritesCubit>(
      () => FavoritesCubit(FakeFavoritesRepository()),
    );
  });

  testWidgets('شاشة المتجر بتترسم على موبايل صغير من غير overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ShopPage()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.byType(ProductCard), findsWidgets);
    expect(find.text('ابحث عن دواء أو منتج'), findsOneWidget);
  });

  testWidgets('شاشة المتجر بتترسم على تابلت عريض', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024 * 2, 768 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ShopPage()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.byType(ProductCard), findsWidgets);
  });
}

class FakeFavoritesRepository implements FavoritesRepository {
  final Map<String, FavoriteProduct> _items = <String, FavoriteProduct>{};

  @override
  Future<List<FavoriteProduct>> getFavorites() async => _items.values.toList();

  @override
  Future<bool> isFavorite(String productId) async =>
      _items.containsKey(productId);

  @override
  Future<void> toggle(FavoriteProduct product) async {
    if (_items.containsKey(product.productId)) {
      _items.remove(product.productId);
    } else {
      _items[product.productId] = product;
    }
  }

  @override
  Future<void> remove(String productId) async {
    _items.remove(productId);
  }
}
