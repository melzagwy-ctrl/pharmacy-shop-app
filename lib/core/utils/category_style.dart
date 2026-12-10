import 'package:flutter/material.dart';

class CategoryStyle {
  const CategoryStyle({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

CategoryStyle styleForCategory(String category) {
  switch (category) {
    case 'مسكنات':
      return const CategoryStyle(
        icon: Icons.medication_outlined,
        color: Color(0xFF1565C0),
      );
    case 'فيتامينات':
      return const CategoryStyle(
        icon: Icons.eco_outlined,
        color: Color(0xFF2E7D32),
      );
    case 'أدوية برد':
      return const CategoryStyle(
        icon: Icons.sick_outlined,
        color: Color(0xFF6A1B9A),
      );
    case 'مستلزمات':
      return const CategoryStyle(
        icon: Icons.medical_services_outlined,
        color: Color(0xFF00838F),
      );
    case 'أجهزة':
      return const CategoryStyle(
        icon: Icons.monitor_heart_outlined,
        color: Color(0xFFEF6C00),
      );
    default:
      return const CategoryStyle(
        icon: Icons.inventory_2_outlined,
        color: Color(0xFF546E7A),
      );
  }
}
