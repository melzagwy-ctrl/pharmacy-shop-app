import '../../../../core/error/failure.dart';
import '../../domain/entities/favorite_product.dart';

sealed class FavoritesState {
  const FavoritesState();
}

class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

class FavoritesEmpty extends FavoritesState {
  const FavoritesEmpty();
}

class FavoritesLoaded extends FavoritesState {
  const FavoritesLoaded(this.items);

  final List<FavoriteProduct> items;

  bool contains(String productId) =>
      items.any((FavoriteProduct item) => item.productId == productId);
}

class FavoritesError extends FavoritesState {
  const FavoritesError(this.failure);

  final Failure failure;
}
