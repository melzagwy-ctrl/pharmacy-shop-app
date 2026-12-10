import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersLoading());

  final OrdersRepository _repository;

  StreamSubscription<List<Order>>? _subscription;
  bool _allOrders = false;
  String _userId = '';

  void watchMyOrders(String userId) {
    _userId = userId;
    _allOrders = false;
    _start();
  }

  void watchAllOrders() {
    _allOrders = true;
    _start();
  }

  void reload() => _start();

  void _start() {
    emit(const OrdersLoading());
    _subscription?.cancel();
    final Stream<List<Order>> stream = _allOrders
        ? _repository.watchAllOrders()
        : _repository.watchMyOrders(_userId);

    _subscription = stream.listen(
      (List<Order> orders) {
        if (orders.isEmpty) {
          emit(const OrdersEmpty());
        } else {
          emit(OrdersLoaded(orders));
        }
      },
      onError: (Object error) {
        emit(
          OrdersError(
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

  Future<String?> placeOrder(Order order) async {
    try {
      await _repository.placeOrder(order);
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }

  Future<String?> updateStatus(String orderId, OrderStatus status) async {
    try {
      await _repository.updateStatus(orderId, status);
      return null;
    } on AppException catch (error) {
      return error.message;
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
