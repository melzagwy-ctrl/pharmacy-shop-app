class FavoriteProduct {
  const FavoriteProduct({
    required this.productId,
    required this.name,
    required this.category,
    required this.price,
  });

  final String productId;
  final String name;
  final String category;
  final double price;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'productId': productId,
    'name': name,
    'category': category,
    'price': price,
  };

  factory FavoriteProduct.fromMap(Map<String, dynamic> map) {
    return FavoriteProduct(
      productId: (map['productId'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
    );
  }
}
