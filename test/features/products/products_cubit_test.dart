import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/core/error/app_exception.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';
import 'package:pharmacy_shop/features/products/domain/repositories/products_repository.dart';
import 'package:pharmacy_shop/features/products/presentation/cubit/products_cubit.dart';
import 'package:pharmacy_shop/features/products/presentation/cubit/products_state.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository(this.products);

  final List<Product> products;

  @override
  Stream<List<Product>> watchProducts() async* {
    yield products;
  }

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}
}

class FailingProductsRepository implements ProductsRepository {
  @override
  Stream<List<Product>> watchProducts() async* {
    throw const AppException('السيرفر وقع');
  }

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}
}

void main() {
  const Product product = Product(
    id: 'p1',
    name: 'بانادول',
    category: 'مسكنات',
    price: 25,
    quantity: 4,
  );

  test('بيطلع Loaded لما فيه منتجات', () async {
    final ProductsCubit cubit = ProductsCubit(
      FakeProductsRepository(<Product>[product]),
    );

    cubit.loadProducts();
    await pumpEventQueue();

    expect(cubit.state, isA<ProductsLoaded>());
    expect((cubit.state as ProductsLoaded).products.length, 1);
  });

  test('بيطلع Empty لما القائمة فاضية', () async {
    final ProductsCubit cubit = ProductsCubit(
      FakeProductsRepository(<Product>[]),
    );

    cubit.loadProducts();
    await pumpEventQueue();

    expect(cubit.state, isA<ProductsEmpty>());
  });

  test('بيطلع Error برسالة مفهومة لما الـ repository يفشل', () async {
    final ProductsCubit cubit = ProductsCubit(FailingProductsRepository());

    cubit.loadProducts();
    await pumpEventQueue();

    expect(cubit.state, isA<ProductsError>());
    expect((cubit.state as ProductsError).failure.message, 'السيرفر وقع');
  });
}
