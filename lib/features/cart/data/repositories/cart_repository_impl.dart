import '../../../../core/error/app_exception.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._localDataSource);

  final CartLocalDataSource _localDataSource;

  @override
  Future<List<CartItem>> getItems() async {
    try {
      final Map<String, Map<String, dynamic>> raw = await _localDataSource
          .readAll();
      final List<CartItem> items = raw.entries.map((
        MapEntry<String, Map<String, dynamic>> entry,
      ) {
        final Map<String, dynamic> value = entry.value;
        return CartItem(
          productId: entry.key,
          name: value['name'] as String? ?? '',
          price: (value['price'] as num?)?.toDouble() ?? 0,
          quantity: (value['quantity'] as num?)?.toInt() ?? 0,
        );
      }).toList();

      items.sort((CartItem a, CartItem b) => a.name.compareTo(b.name));
      return items;
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('مش قادرين نقرا السلة من الموبايل.');
    }
  }

  @override
  Future<void> addProduct(Product product) async {
    try {
      final Map<String, Map<String, dynamic>> raw = await _localDataSource
          .readAll();
      final int current = (raw[product.id]?['quantity'] as num?)?.toInt() ?? 0;

      await _localDataSource.writeItem(product.id, <String, dynamic>{
        'name': product.name,
        'price': product.price,
        'quantity': current + 1,
      });
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('مش قادرين نضيف المنتج للسلة.');
    }
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }

    try {
      final Map<String, Map<String, dynamic>> raw = await _localDataSource
          .readAll();
      final Map<String, dynamic>? item = raw[productId];
      if (item == null) {
        return;
      }

      await _localDataSource.writeItem(productId, <String, dynamic>{
        'name': item['name'],
        'price': item['price'],
        'quantity': quantity,
      });
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('مش قادرين نعدل الكمية.');
    }
  }

  @override
  Future<void> removeItem(String productId) async {
    try {
      await _localDataSource.deleteItem(productId);
    } catch (_) {
      throw const AppException('مش قادرين نشيل الصنف من السلة.');
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _localDataSource.clear();
    } catch (_) {
      throw const AppException('مش قادرين نفضي السلة.');
    }
  }
}
