import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/favorite_product.dart';
import '../../domain/repositories/favorites_repository.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository) : super(const FavoritesLoading());

  final FavoritesRepository _repository;

  Future<void> load() async {
    emit(const FavoritesLoading());
    await _refresh();
  }

  Future<void> toggle(FavoriteProduct product) async {
    try {
      await _repository.toggle(product);
      await _refresh();
    } on AppException catch (error) {
      emit(FavoritesError(Failure(error.message)));
    }
  }

  Future<void> remove(String productId) async {
    try {
      await _repository.remove(productId);
      await _refresh();
    } on AppException catch (error) {
      emit(FavoritesError(Failure(error.message)));
    }
  }

  Future<void> _refresh() async {
    try {
      final List<FavoriteProduct> items = await _repository.getFavorites();
      if (items.isEmpty) {
        emit(const FavoritesEmpty());
      } else {
        emit(FavoritesLoaded(items));
      }
    } on AppException catch (error) {
      emit(FavoritesError(Failure(error.message)));
    }
  }
}
