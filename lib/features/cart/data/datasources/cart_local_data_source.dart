import 'package:hive_flutter/hive_flutter.dart';

class CartLocalDataSource {
  static const String boxName = 'cart';

  Future<Box<dynamic>> _openBox() => Hive.openBox<dynamic>(boxName);

  Future<Map<String, Map<String, dynamic>>> readAll() async {
    final Box<dynamic> box = await _openBox();
    final Map<String, Map<String, dynamic>> items =
        <String, Map<String, dynamic>>{};

    for (final dynamic key in box.keys) {
      final dynamic value = box.get(key);
      if (value is Map) {
        items['$key'] = Map<String, dynamic>.from(value);
      }
    }
    return items;
  }

  Future<void> writeItem(String productId, Map<String, dynamic> item) async {
    final Box<dynamic> box = await _openBox();
    await box.put(productId, item);
  }

  Future<void> deleteItem(String productId) async {
    final Box<dynamic> box = await _openBox();
    await box.delete(productId);
  }

  Future<void> clear() async {
    final Box<dynamic> box = await _openBox();
    await box.clear();
  }
}
