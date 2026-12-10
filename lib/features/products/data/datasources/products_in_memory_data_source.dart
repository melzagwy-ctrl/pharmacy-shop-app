import '../../domain/entities/product.dart';
import '../../../../core/error/app_exception.dart';
import 'products_remote_data_source.dart';

class InMemoryProductsDataSource implements ProductsRemoteDataSource {
  InMemoryProductsDataSource({this.simulateError = false});

  final bool simulateError;

  @override
  Stream<List<Product>> watchProducts() async* {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    if (simulateError) {
      throw const NetworkException();
    }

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
