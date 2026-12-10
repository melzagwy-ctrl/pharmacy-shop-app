String formatPrice(double price) {
  final bool isWhole = price == price.roundToDouble();
  final String text = isWhole
      ? price.toStringAsFixed(0)
      : price.toStringAsFixed(2);
  return '$text ج.م';
}
