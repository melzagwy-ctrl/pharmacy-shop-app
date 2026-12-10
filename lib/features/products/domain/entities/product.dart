class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.isActive = true,
    this.expiryDate,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final int quantity;
  final bool isActive;
  final DateTime? expiryDate;

  bool get isAvailable => quantity > 0;

  bool get isLowStock => quantity > 0 && quantity <= 5;

  bool get isExpiringSoon {
    final DateTime? expiry = expiryDate;
    if (expiry == null) return false;
    final DateTime now = DateTime.now();
    return expiry.isAfter(now.subtract(const Duration(days: 1))) &&
        expiry.isBefore(now.add(const Duration(days: 30)));
  }
}
