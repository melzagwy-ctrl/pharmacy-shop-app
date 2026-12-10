import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../domain/entities/order.dart';
import 'orders_remote_data_source.dart';

class OrdersFirestoreDataSource implements OrdersRemoteDataSource {
  OrdersFirestoreDataSource(this._firestore);

  static const String collection = 'orders';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection(collection);

  @override
  Stream<List<Order>> watchMyOrders(String userId) {
    return _orders.where('userId', isEqualTo: userId).snapshots().map(_toList);
  }

  @override
  Stream<List<Order>> watchAllOrders() => _orders.snapshots().map(_toList);

  @override
  Future<void> placeOrder(Order order) async {
    final DocumentReference<Map<String, dynamic>> ref = order.id.isEmpty
        ? _orders.doc()
        : _orders.doc(order.id);
    final Map<String, dynamic> data = order.toMap();
    data['createdAt'] = Timestamp.fromDate(order.createdAt);
    await ref.set(data);
  }

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await _orders.doc(orderId).update(<String, dynamic>{'status': status.name});
  }

  List<Order> _toList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final List<Order> orders = snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              Order.fromMap(doc.id, <String, dynamic>{
                ...doc.data(),
                'createdAt': doc.data()['createdAt'] is Timestamp
                    ? (doc.data()['createdAt'] as Timestamp).toDate()
                    : null,
              }),
        )
        .toList();
    orders.sort((Order a, Order b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }
}
