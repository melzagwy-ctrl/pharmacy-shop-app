import '../../domain/entities/product.dart';

abstract class ProductsRemoteDataSource {
  Stream<List<Product>> watchProducts();

  Future<void> addProduct(Product product);

  Future<void> updateProduct(Product product);

  Future<void> deleteProduct(String id);
}
