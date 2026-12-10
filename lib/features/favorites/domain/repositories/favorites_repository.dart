import '../entities/favorite_product.dart';

abstract class FavoritesRepository {
  Future<List<FavoriteProduct>> getFavorites();

  Future<bool> isFavorite(String productId);

  Future<void> toggle(FavoriteProduct product);

  Future<void> remove(String productId);
}
