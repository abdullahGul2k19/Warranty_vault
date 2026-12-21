import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../models/purchase.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _db;
  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    final file = path.join(await getDatabasesPath(), 'warrantyvault.db');
    return openDatabase(file, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE purchases(
          purchase_id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_name TEXT NOT NULL,
          shop_name TEXT NOT NULL,
          price REAL NOT NULL CHECK(price >= 0),
          purchase_date TEXT NOT NULL,
          replacement_days INTEGER NOT NULL DEFAULT 0,
          warranty_months INTEGER NOT NULL DEFAULT 0,
          receipt_image_path TEXT,
          created_at TEXT NOT NULL
        )''');
      await db.execute(
          'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    });
  }

  Future<List<Purchase>> getAll() async {
    final db = await database;
    final rows = await db.query('purchases', orderBy: 'purchase_date DESC');
    return rows.map(Purchase.fromMap).toList();
  }

  Future<int> insert(Purchase item) async =>
      (await database).insert('purchases', item.toMap());

  Future<int> update(Purchase item) async => (await database).update(
      'purchases', item.toMap(),
      where: 'purchase_id = ?', whereArgs: [item.id]);

  Future<int> delete(int id) async => (await database)
      .delete('purchases', where: 'purchase_id = ?', whereArgs: [id]);

  Future<int> deleteAll() async => (await database).delete('purchases');
}