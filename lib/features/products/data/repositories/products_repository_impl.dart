import 'dart:async';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_remote_data_source.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._remoteDataSource);

  final ProductsRemoteDataSource _remoteDataSource;

  @override
  Stream<List<Product>> watchProducts() {
    return _remoteDataSource.watchProducts().transform(
      StreamTransformer<List<Product>, List<Product>>.fromHandlers(
        handleError:
            (
              Object error,
              StackTrace stackTrace,
              EventSink<List<Product>> sink,
            ) {
              sink.addError(_mapError(error));
            },
      ),
    );
  }

  @override
  Future<void> addProduct(Product product) async {
    try {
      await _remoteDataSource.addProduct(product);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _remoteDataSource.updateProduct(product);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _remoteDataSource.deleteProduct(id);
    } catch (error) {
      throw _mapError(error);
    }
  }

  AppException _mapError(Object error) {
    if (error is AppException) return error;
    return const AppException('مش قادر أحفظ التعديل، اتأكد من النت وجرب تاني.');
  }
}
