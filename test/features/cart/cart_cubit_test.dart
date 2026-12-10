import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_shop/features/cart/domain/entities/cart_item.dart';
import 'package:pharmacy_shop/features/cart/domain/repositories/cart_repository.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:pharmacy_shop/features/cart/presentation/cubit/cart_state.dart';
import 'package:pharmacy_shop/features/products/domain/entities/product.dart';

class FakeCartRepository implements CartRepository {
  final Map<String, CartItem> _items = <String, CartItem>{};

  @override
  Future<List<CartItem>> getItems() async => _items.values.toList();

  @override
  Future<void> addProduct(Product product) async {
    final CartItem? current = _items[product.id];
    _items[product.id] = CartItem(
      productId: product.id,
      name: product.name,
      price: product.price,
      quantity: (current?.quantity ?? 0) + 1,
    );
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    final CartItem? current = _items[productId];
    if (current == null) {
      return;
    }
    if (quantity <= 0) {
      _items.remove(productId);
      return;
    }
    _items[productId] = current.copyWith(quantity: quantity);
  }

  @override
  Future<void> removeItem(String productId) async => _items.remove(productId);

  @override
  Future<void> clear() async => _items.clear();
}

void main() {
  const Product product = Product(
    id: 'p1',
    name: 'بانادول',
    category: 'مسكنات',
    price: 25,
    quantity: 10,
  );

  test('السلة بتبدأ فاضية', () async {
    final CartCubit cubit = CartCubit(FakeCartRepository());

    await cubit.loadCart();

    expect(cubit.state, isA<CartEmpty>());
  });

  test('إضافة منتج بتخلي الحالة Loaded والإجمالي صح', () async {
    final CartCubit cubit = CartCubit(FakeCartRepository());

    await cubit.addProduct(product);
    await cubit.addProduct(product);

    expect(cubit.state, isA<CartLoaded>());
    final CartLoaded loaded = cubit.state as CartLoaded;
    expect(loaded.items.single.quantity, 2);
    expect(loaded.totalPrice, 50);
  });

  test('تقليل الكمية لصفر بيشيل الصنف', () async {
    final CartCubit cubit = CartCubit(FakeCartRepository());

    await cubit.addProduct(product);
    await cubit.decreaseQuantity(product.id, 1);

    expect(cubit.state, isA<CartEmpty>());
  });
}
