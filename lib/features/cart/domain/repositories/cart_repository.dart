import '../../../products/domain/entities/product.dart';
import '../entities/cart_item.dart';

abstract class CartRepository {
  Future<List<CartItem>> getItems();

  Future<void> addProduct(Product product);

  Future<void> updateQuantity(String productId, int quantity);

  Future<void> removeItem(String productId);

  Future<void> clear();
}
