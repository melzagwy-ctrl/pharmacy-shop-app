import '../../../../core/error/failure.dart';
import '../../domain/entities/order.dart';

sealed class OrdersState {
  const OrdersState();
}

class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

class OrdersEmpty extends OrdersState {
  const OrdersEmpty();
}

class OrdersLoaded extends OrdersState {
  const OrdersLoaded(this.orders);

  final List<Order> orders;
}

class OrdersError extends OrdersState {
  const OrdersError(this.failure);

  final Failure failure;
}
