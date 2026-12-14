import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/review.dart';
import '../models/user.dart';

/// Database SQLite: sesi login, pengaturan, serta cache produk dan ulasan.
class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'peukan_rumoh.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session (
            id INTEGER PRIMARY KEY,
            token TEXT NOT NULL,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            role TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL,
            stock INTEGER NOT NULL,
            category TEXT NOT NULL,
            store_name TEXT NOT NULL,
            has_uploaded_image INTEGER NOT NULL,
            image_url TEXT,
            updated_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE reviews (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            rating INTEGER NOT NULL,
            comment TEXT,
            user_name TEXT NOT NULL,
            product_name TEXT NOT NULL,
            created_at TEXT
          )
        ''');
      },
    );
  }

  Future<void> saveSession(String token, User user) async {
    await (await database).insert('session', {
      'id': 1,
      'token': token,
      ...user.toMap(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getToken() async {
    final rows = await (await database).query('session', where: 'id = 1');
    return rows.isEmpty ? null : rows.first['token'] as String;
  }

  Future<User?> getSessionUser() async {
    final rows = await (await database).query('session', where: 'id = 1');
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<void> clearSession() async {
    await (await database).delete('session');
  }

  Future<String?> getSetting(String key) async {
    final rows = await (await database).query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> saveSetting(String key, String value) async {
    await (await database).insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DateTime?> getLastSync() async =>
      DateTime.tryParse(await getSetting('last_sync') ?? '');

  Future<void> saveLastSync(DateTime time) =>
      saveSetting('last_sync', time.toIso8601String());

  Future<void> _replaceAll(
    String table,
    Iterable<Map<String, Object?>> rows,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(table);
      for (final row in rows) {
        await txn.insert(table, row);
      }
    });
  }

  Future<void> replaceProducts(List<Product> products) =>
      _replaceAll('products', products.map((p) => p.toMap()));

  /// Menyimpan satu produk beserta ulasannya.
  Future<void> saveProduct(Product product) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'reviews',
        where: 'product_id = ?',
        whereArgs: [product.id],
      );
      for (final review in product.reviews) {
        await txn.insert('reviews', {
          ...review.toMap(),
          'product_name': product.name,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  /// Produk beserta ulasannya (relasi lewat product_id).
  Future<List<Product>> getProducts() async {
    final reviews = await getReviews();
    final rows = await (await database).query('products', orderBy: 'id DESC');
    return rows
        .map(
          (row) => Product.fromMap(
            row,
            reviews: reviews.where((r) => r.productId == row['id']).toList(),
          ),
        )
        .toList();
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
    await db.delete('reviews', where: 'product_id = ?', whereArgs: [id]);
  }

  Future<void> replaceReviews(List<Review> reviews) =>
      _replaceAll('reviews', reviews.map((r) => r.toMap()));

  Future<List<Review>> getReviews() async {
    final rows = await (await database).query('reviews', orderBy: 'id DESC');
    return rows.map(Review.fromMap).toList();
  }
}
