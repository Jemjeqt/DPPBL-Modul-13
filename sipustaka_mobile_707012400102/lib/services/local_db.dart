import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';

/// Database SQLite: sesi login, pengaturan, serta cache buku dan peminjaman.
class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'sipustaka.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session (
            id INTEGER PRIMARY KEY,
            token TEXT NOT NULL,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            email TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY,
            judul TEXT NOT NULL,
            penulis TEXT NOT NULL,
            penerbit TEXT NOT NULL,
            tahun_terbit INTEGER NOT NULL,
            stok INTEGER NOT NULL,
            cover_name TEXT,
            cover_url TEXT,
            updated_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE loans (
            id INTEGER PRIMARY KEY,
            book_id INTEGER NOT NULL,
            user_id INTEGER NOT NULL,
            tanggal_pinjam TEXT,
            tanggal_kembali TEXT,
            status TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> saveSession(String token, User user) async {
    final db = await database;
    await db.insert('session', {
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

  /// Sesi berakhir: data peminjaman milik user ikut dihapus.
  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session');
    await db.delete('loans');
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

  Future<void> replaceBooks(List<Book> books) =>
      _replaceAll('books', books.map((b) => b.toMap()));

  Future<void> saveBook(Book book) async {
    await (await database).insert(
      'books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Book>> getBooks() async {
    final rows = await (await database).query('books', orderBy: 'id DESC');
    return rows.map(Book.fromMap).toList();
  }

  Future<void> deleteBook(int id) async {
    await (await database).delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> replaceLoans(List<Loan> loans) =>
      _replaceAll('loans', loans.map((l) => l.toMap()));

  /// Peminjaman beserta bukunya (dirangkai dari tabel books).
  Future<List<Loan>> getLoans() async {
    final books = {for (final b in await getBooks()) b.id: b};
    final rows = await (await database).query('loans', orderBy: 'id DESC');
    return rows
        .map((row) => Loan.fromMap(row, book: books[row['book_id']]))
        .toList();
  }
}
