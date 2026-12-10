import '../../../../core/error/failure.dart';
import '../../domain/entities/cart_item.dart';

sealed class CartState {
  const CartState();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartEmpty extends CartState {
  const CartEmpty();
}

class CartLoaded extends CartState {
  const CartLoaded(this.items);

  final List<CartItem> items;

  double get totalPrice =>
      items.fold(0, (double sum, CartItem item) => sum + item.total);

  int get itemCount =>
      items.fold(0, (int sum, CartItem item) => sum + item.quantity);
}

class CartError extends CartState {
  const CartError(this.failure);

  final Failure failure;
}
