import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._repository) : super(const ProductsLoading());

  final ProductsRepository _repository;

  StreamSubscription<List<Product>>? _subscription;
  List<Product> _allProducts = <Product>[];
  String _query = '';
  String? _category;
  bool _onlyActive = false;

  List<String> get categories {
    final List<String> result = _allProducts
        .map((Product p) => p.category)
        .toSet()
        .toList();
    result.sort();
    return result;
  }

  void loadProducts() {
    emit(const ProductsLoading());
    _subscription?.cancel();
    _subscription = _repository.watchProducts().listen(
      (List<Product> products) {
        _allProducts = products;
        _applyFilters();
      },
      onError: (Object error) {
        emit(
          ProductsError(
            Failure(
              error is AppException
                  ? error.message
                  : 'حصل خطأ غير متوقع، جرب تاني.',
            ),
          ),
        );
      },
    );
  }

  Future<String?> saveProduct(Product product) async {
    try {
      if (product.id.isEmpty) {
        await _repository.addProduct(product);
      } else {
        await _repository.updateProduct(product);
      }
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }

  Future<String?> deleteProduct(String id) async {
    try {
      await _repository.deleteProduct(id);
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }

  void hideInactive() {
    _onlyActive = true;
  }

  void search(String query) {
    _query = query.trim();
    _applyFilters();
  }

  void selectCategory(String? category) {
    _category = category;
    _applyFilters();
  }

  void _applyFilters() {
    final List<Product> filtered = _allProducts.where((Product product) {
      final bool matchesQuery =
          _query.isEmpty ||
          product.name.contains(_query) ||
          product.category.contains(_query);
      final bool matchesCategory =
          _category == null || product.category == _category;
      final bool matchesAvailability = !_onlyActive || product.isActive;
      return matchesQuery && matchesCategory && matchesAvailability;
    }).toList();

    if (filtered.isEmpty) {
      emit(const ProductsEmpty());
    } else {
      emit(ProductsLoaded(filtered));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
