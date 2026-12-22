import 'package:flutter/foundation.dart';
import '../models/purchase.dart';
import 'database_helper.dart';

/// Keeps the screens in step with the database.
class PurchaseStore {
  static final ValueNotifier<List<Purchase>> items = ValueNotifier<List<Purchase>>([]);

  static Future<void> load() async {
    items.value = await DatabaseHelper.instance.getAll();
  }

  static Future<void> save(Purchase p) async {
    final db = DatabaseHelper.instance;
    p.id == 0 ? await db.insert(p) : await db.update(p);
    await load();
  }

  static Future<void> delete(int id) async {
    await DatabaseHelper.instance.delete(id);
    await load();
  }
}