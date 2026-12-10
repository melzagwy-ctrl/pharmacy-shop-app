import '../entities/order.dart';

abstract class OrdersRepository {
  Stream<List<Order>> watchMyOrders(String userId);

  Stream<List<Order>> watchAllOrders();

  Future<void> placeOrder(Order order);

  Future<void> updateStatus(String orderId, OrderStatus status);
}
