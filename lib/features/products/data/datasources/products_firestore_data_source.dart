import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/product.dart';
import 'products_remote_data_source.dart';

class ProductsFirestoreDataSource implements ProductsRemoteDataSource {
  ProductsFirestoreDataSource(this._firestore);

  static const String collection = 'products';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection(collection);

  @override
  Stream<List<Product>> watchProducts() {
    return _products.snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) => _fromDoc(doc),
          )
          .toList(),
    );
  }

  @override
  Future<void> addProduct(Product product) async {
    final DocumentReference<Map<String, dynamic>> ref = product.id.isEmpty
        ? _products.doc()
        : _products.doc(product.id);
    try {
      await ref.set(_toMap(product));
    } on FirebaseException catch (error) {
      throw _mapWriteError(error);
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _products.doc(product.id).update(_toMap(product));
    } on FirebaseException catch (error) {
      throw _mapWriteError(error);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _products.doc(id).delete();
    } on FirebaseException catch (error) {
      throw _mapWriteError(error);
    }
  }

  AppException _mapWriteError(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return const AppException(
          'الحساب اللي داخل بيه مش مسجل كمالك، فمش مسموح له يعدل المخزون.',
        );
      case 'unavailable':
      case 'deadline-exceeded':
        return const NetworkException();
      default:
        return const AppException('مش قادر أحفظ التعديل، جرب تاني.');
    }
  }

  Map<String, dynamic> _toMap(Product product) {
    return <String, dynamic>{
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'quantity': product.quantity,
      'isActive': product.isActive,
      'expiryDate': product.expiryDate == null
          ? null
          : Timestamp.fromDate(product.expiryDate!),
    };
  }

  Product _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data();
    final Object? expiry = data['expiryDate'];

    return Product(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      category: (data['category'] as String?) ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
      expiryDate: expiry is Timestamp ? expiry.toDate() : null,
    );
  }
}
