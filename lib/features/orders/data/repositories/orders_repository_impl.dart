import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Stream<List<Order>> watchMyOrders(String userId) {
    return _remoteDataSource
        .watchMyOrders(userId)
        .transform(
          StreamTransformer<List<Order>, List<Order>>.fromHandlers(
            handleError:
                (
                  Object error,
                  StackTrace stackTrace,
                  EventSink<List<Order>> sink,
                ) {
                  sink.addError(_mapError(error));
                },
          ),
        );
  }

  @override
  Stream<List<Order>> watchAllOrders() {
    return _remoteDataSource.watchAllOrders().transform(
      StreamTransformer<List<Order>, List<Order>>.fromHandlers(
        handleError:
            (Object error, StackTrace stackTrace, EventSink<List<Order>> sink) {
              sink.addError(_mapError(error));
            },
      ),
    );
  }

  @override
  Future<void> placeOrder(Order order) async {
    try {
      await _remoteDataSource.placeOrder(order);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {
    try {
      await _remoteDataSource.updateStatus(orderId, status);
    } catch (error) {
      throw _mapError(error);
    }
  }

  AppException _mapError(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return const AppException(
            'مش مسموح نقرا الطلبات بالحساب الحالي. سجّل خروج وادخل تاني.',
          );
        case 'unavailable':
        case 'deadline-exceeded':
        case 'network-request-failed':
          return const NetworkException();
      }
    }
    return const AppException('حصل خطأ في تحميل الطلبات، جرب تاني.');
  }
}
