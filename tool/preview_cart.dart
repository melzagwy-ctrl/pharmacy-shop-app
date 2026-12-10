import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmacy_shop/app/theme.dart';
import 'package:pharmacy_shop/core/di/injection.dart';
import 'package:pharmacy_shop/features/cart/presentation/pages/cart_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final Box<dynamic> box = await Hive.openBox<dynamic>('cart');
  await box.put('p1', <String, dynamic>{
    'name': 'بانادول 24 قرص',
    'price': 25.0,
    'quantity': 2,
  });
  await box.put('p2', <String, dynamic>{
    'name': 'فيتامين سي 1000',
    'price': 90.5,
    'quantity': 1,
  });
  await box.put('p3', <String, dynamic>{
    'name': 'مقياس حرارة رقمي',
    'price': 210.0,
    'quantity': 3,
  });
  setupDependencies();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const CartPage(),
    ),
  );
}
