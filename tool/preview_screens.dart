import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:pharmacy_shop/app/app_colors.dart';
import 'package:pharmacy_shop/app/app_config.dart';
import 'package:pharmacy_shop/app/theme.dart';
import 'package:pharmacy_shop/core/di/injection.dart';
import 'package:pharmacy_shop/features/auth/domain/entities/app_user.dart';
import 'package:pharmacy_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacy_shop/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:pharmacy_shop/features/auth/presentation/pages/login_page.dart';
import 'package:pharmacy_shop/features/cart/domain/entities/cart_item.dart';
import 'package:pharmacy_shop/features/cart/domain/repositories/cart_repository.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:pharmacy_shop/features/cart/presentation/pages/cart_page.dart';
import 'package:pharmacy_shop/features/favorites/domain/entities/favorite_product.dart';
import 'package:pharmacy_shop/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:pharmacy_shop/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/stock_filter_page.dart';
import 'package:pharmacy_shop/features/orders/domain/entities/order.dart';
import 'package:pharmacy_shop/features/orders/domain/repositories/orders_repository.dart';
import 'package:pharmacy_shop/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:pharmacy_shop/features/orders/presentation/pages/checkout_page.dart';
import 'package:pharmacy_shop/features/orders/presentation/pages/orders_page.dart';
import 'package:pharmacy_shop/features/orders/presentation/pages/owner_orders_page.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/domain/repositories/products_repository.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/product_details_page.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/owner_products_page.dart';
import 'package:pharmacy_shop/features/products/presentation/pages/shop_page.dart';
import 'package:pharmacy_shop/features/products/presentation/widgets/product_form_sheet.dart';
import 'package:pharmacy_shop/features/profile/presentation/pages/profile_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  setupDependencies();

  getIt.unregister<ProductsRepository>();
  getIt.registerLazySingleton<ProductsRepository>(
    _PreviewProductsRepository.new,
  );

  getIt.unregister<OrdersRepository>();
  getIt.registerLazySingleton<OrdersRepository>(_PreviewOrdersRepository.new);

  getIt.unregister<AuthRepository>();
  getIt.registerLazySingleton<AuthRepository>(_PreviewAuthRepository.new);

  final String screen = Uri.base.queryParameters['screen'] ?? 'shop';

  getIt.unregister<CartRepository>();
  getIt.registerLazySingleton<CartRepository>(_PreviewCartRepository.new);

  getIt.unregister<FavoritesRepository>();
  getIt.registerLazySingleton<FavoritesRepository>(
    _PreviewFavoritesRepository.new,
  );

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Container(
        color: AppColors.background,
        child: switch (screen) {
          'cart' => const CartPage(),
          'details' => BlocProvider<CartCubit>(
            create: (_) => getIt<CartCubit>()..loadCart(),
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
          'login' => BlocProvider<AuthCubit>(
            create: (_) => getIt<AuthCubit>(),
            child: const LoginPage(config: userConfig),
          ),
          'form' => const Scaffold(
            backgroundColor: AppColors.background,
            body: ProductFormSheet(
              categories: <String>['مسكنات', 'فيتامينات', 'أدوية برد'],
            ),
          ),
          'orders' => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<AuthCubit>(create: (_) => getIt<AuthCubit>()),
              BlocProvider<CartCubit>(
                create: (_) => getIt<CartCubit>()..loadCart(),
              ),
            ],
            child: const OrdersPage(),
          ),
          'ownerOrders' => const OwnerOrdersPage(),
          'checkout' => MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<AuthCubit>(create: (_) => getIt<AuthCubit>()),
              BlocProvider<CartCubit>(
                create: (_) => getIt<CartCubit>()..loadCart(),
              ),
              BlocProvider<OrdersCubit>(create: (_) => getIt<OrdersCubit>()),
            ],
            child: const CheckoutPage(),
          ),
          'favorites' => const FavoritesPage(),
          'stock' => const StockFilterPage(),
          'owner' => const OwnerProductsPage(),
          'profile' => const ProfilePage(),
          _ => const ShopPage(),
        },
      ),
    ),
  );
}

class _PreviewCartRepository implements CartRepository {
  final List<CartItem> _items = <CartItem>[
    const CartItem(
      productId: 'p1',
      name: 'بانادول 24 قرص',
      price: 25,
      quantity: 2,
    ),
    const CartItem(
      productId: 'p2',
      name: 'فيتامين سي 1000',
      price: 90.5,
      quantity: 1,
    ),
    const CartItem(
      productId: 'p4',
      name: 'مقياس حرارة رقمي',
      price: 210,
      quantity: 1,
    ),
  ];

  @override
  Future<List<CartItem>> getItems() async => List<CartItem>.of(_items);

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateQuantity(String productId, int quantity) async {}

  @override
  Future<void> removeItem(String productId) async {}

  @override
  Future<void> clear() async {}
}

class _PreviewProductsRepository implements ProductsRepository {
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
      Product(
        id: 'p4',
        name: 'كمامات طبية 50',
        category: 'مستلزمات',
        price: 60,
        quantity: 12,
      ),
      Product(
        id: 'p5',
        name: 'مقياس حرارة رقمي',
        category: 'أجهزة',
        price: 210,
        quantity: 2,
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

class _PreviewAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> watchAuthState() => Stream<AppUser?>.value(null);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => const AppUser(
    uid: 'u1',
    email: 'user@example.com',
    name: 'عميل',
    role: AppRole.user,
  );

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async => AppUser(uid: 'u1', email: email, name: name, role: AppRole.user);

  @override
  Future<AppUser> loadProfile() async =>
      const AppUser(uid: 'u1', email: 'user@example.com', name: 'عميل', role: AppRole.user);

  @override
  Future<void> signOut() async {}
}

class _PreviewOrdersRepository implements OrdersRepository {
  static final List<Order> _orders = <Order>[
    Order(
      id: 'o1',
      userId: 'u1',
      customerName: 'أحمد محمود',
      phone: '01012345678',
      deliveryType: DeliveryType.delivery,
      address: 'شارع الجيش، طنطا',
      note: 'كلمني قبل ما توصل',
      items: const <OrderItem>[
        OrderItem(
          productId: 'p1',
          name: 'بانادول 24 قرص',
          price: 25,
          quantity: 2,
        ),
        OrderItem(
          productId: 'p4',
          name: 'كمامات طبية 50',
          price: 60,
          quantity: 1,
        ),
      ],
      status: OrderStatus.accepted,
      createdAt: DateTime(2026, 12, 10, 1, 20),
    ),
    Order(
      id: 'o2',
      userId: 'u1',
      customerName: 'منى سعيد',
      phone: '01198765432',
      deliveryType: DeliveryType.pickup,
      address: '',
      note: '',
      items: const <OrderItem>[
        OrderItem(
          productId: 'p2',
          name: 'فيتامين سي 1000',
          price: 90.5,
          quantity: 1,
        ),
      ],
      status: OrderStatus.delivered,
      createdAt: DateTime(2026, 12, 9, 20, 5),
    ),
  ];

  @override
  Stream<List<Order>> watchMyOrders(String userId) =>
      Stream<List<Order>>.value(_orders);

  @override
  Stream<List<Order>> watchAllOrders() => Stream<List<Order>>.value(_orders);

  @override
  Future<void> placeOrder(Order order) async {}

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {}
}

class _PreviewFavoritesRepository implements FavoritesRepository {
  final Map<String, FavoriteProduct> _items = <String, FavoriteProduct>{
    'p1': const FavoriteProduct(
      productId: 'p1',
      name: 'بانادول 24 قرص',
      category: 'مسكنات',
      price: 25,
    ),
    'p5': const FavoriteProduct(
      productId: 'p5',
      name: 'مقياس حرارة رقمي',
      category: 'أجهزة',
      price: 210,
    ),
  };

  @override
  Future<List<FavoriteProduct>> getFavorites() async => _items.values.toList();

  @override
  Future<bool> isFavorite(String productId) async =>
      _items.containsKey(productId);

  @override
  Future<void> toggle(FavoriteProduct product) async {}

  @override
  Future<void> remove(String productId) async {
    _items.remove(productId);
  }
}
