import '../../../../features/cart/domain/entities/cart_item.dart';

enum OrderStatus { pending, accepted, ready, delivered, rejected }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending => 'جديد',
    OrderStatus.accepted => 'مقبول',
    OrderStatus.ready => 'جاهز',
    OrderStatus.delivered => 'تم التسليم',
    OrderStatus.rejected => 'مرفوض',
  };

  bool get isFinished =>
      this == OrderStatus.delivered || this == OrderStatus.rejected;
}

enum DeliveryType { pickup, delivery }

extension DeliveryTypeLabel on DeliveryType {
  String get label => switch (this) {
    DeliveryType.pickup => 'استلام من الصيدلية',
    DeliveryType.delivery => 'توصيل للعنوان',
  };
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String productId;
  final String name;
  final double price;
  final int quantity;

  double get total => price * quantity;

  factory OrderItem.fromCartItem(CartItem item) {
    return OrderItem(
      productId: item.productId,
      name: item.name,
      price: item.price,
      quantity: item.quantity,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'productId': productId,
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: (map['productId'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.deliveryType,
    required this.address,
    required this.note,
    required this.items,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String customerName;
  final String phone;
  final DeliveryType deliveryType;
  final String address;
  final String note;
  final List<OrderItem> items;
  final OrderStatus status;
  final DateTime createdAt;

  double get total =>
      items.fold(0, (double sum, OrderItem item) => sum + item.total);

  int get itemCount =>
      items.fold(0, (int sum, OrderItem item) => sum + item.quantity);

  Order copyWith({OrderStatus? status}) {
    return Order(
      id: id,
      userId: userId,
      customerName: customerName,
      phone: phone,
      deliveryType: deliveryType,
      address: address,
      note: note,
      items: items,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'userId': userId,
    'customerName': customerName,
    'phone': phone,
    'deliveryType': deliveryType.name,
    'address': address,
    'note': note,
    'items': items.map((OrderItem item) => item.toMap()).toList(),
    'status': status.name,
    'createdAt': createdAt,
    'total': total,
  };

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    final Object? created = map['createdAt'];
    final String type = (map['deliveryType'] as String?) ?? 'delivery';
    final String status = (map['status'] as String?) ?? 'pending';

    return Order(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      customerName: (map['customerName'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      deliveryType: type == DeliveryType.pickup.name
          ? DeliveryType.pickup
          : DeliveryType.delivery,
      address: (map['address'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
      items: ((map['items'] as List<dynamic>?) ?? <dynamic>[])
          .map(
            (dynamic item) => OrderItem.fromMap(
              Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
            ),
          )
          .toList(),
      status: OrderStatus.values.firstWhere(
        (OrderStatus value) => value.name == status,
        orElse: () => OrderStatus.pending,
      ),
      createdAt: created is DateTime ? created : DateTime.now(),
    );
  }
}
