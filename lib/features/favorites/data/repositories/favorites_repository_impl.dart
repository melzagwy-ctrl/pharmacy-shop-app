import '../../../../core/error/app_exception.dart';
import '../../domain/entities/favorite_product.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_data_source.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._localDataSource);

  final FavoritesLocalDataSource _localDataSource;

  @override
  Future<List<FavoriteProduct>> getFavorites() async {
    try {
      final Map<String, Map<String, dynamic>> items = await _localDataSource
          .readAll();
      return items.values.map(FavoriteProduct.fromMap).toList();
    } catch (_) {
      throw const AppException('مش قادر أقرأ المفضلة، جرب تاني.');
    }
  }

  @override
  Future<bool> isFavorite(String productId) async {
    try {
      final Map<String, Map<String, dynamic>> items = await _localDataSource
          .readAll();
      return items.containsKey(productId);
    } catch (_) {
      throw const AppException('مش قادر أقرأ المفضلة، جرب تاني.');
    }
  }

  @override
  Future<void> toggle(FavoriteProduct product) async {
    try {
      final Map<String, Map<String, dynamic>> items = await _localDataSource
          .readAll();
      if (items.containsKey(product.productId)) {
        await _localDataSource.deleteItem(product.productId);
      } else {
        await _localDataSource.writeItem(product.productId, product.toMap());
      }
    } catch (_) {
      throw const AppException('مش قادر أحفظ المفضلة، جرب تاني.');
    }
  }

  @override
  Future<void> remove(String productId) async {
    try {
      await _localDataSource.deleteItem(productId);
    } catch (_) {
      throw const AppException('مش قادر أمسح من المفضلة، جرب تاني.');
    }
  }
}
