import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(const CartLoading());

  final CartRepository _repository;

  Future<void> loadCart() async {
    emit(const CartLoading());
    await _refresh();
  }

  Future<void> addProduct(Product product) async {
    await _run(() => _repository.addProduct(product));
  }

  Future<void> increaseQuantity(String productId, int currentQuantity) async {
    await _run(
      () => _repository.updateQuantity(productId, currentQuantity + 1),
    );
  }

  Future<void> decreaseQuantity(String productId, int currentQuantity) async {
    await _run(
      () => _repository.updateQuantity(productId, currentQuantity - 1),
    );
  }

  Future<void> clear() async {
    await _run(() => _repository.clear());
  }

  Future<void> removeItem(String productId) async {
    await _run(() => _repository.removeItem(productId));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await _refresh();
    } on AppException catch (error) {
      emit(CartError(Failure(error.message)));
    }
  }

  Future<void> _refresh() async {
    try {
      final List<CartItem> items = await _repository.getItems();
      if (items.isEmpty) {
        emit(const CartEmpty());
      } else {
        emit(CartLoaded(items));
      }
    } on AppException catch (error) {
      emit(CartError(Failure(error.message)));
    }
  }
}
