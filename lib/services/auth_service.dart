import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/dealer_account.dart';

/// Kontrak penyimpanan akun & sesi. Dipisahkan agar [AuthProvider] dapat
/// diuji tanpa plugin SQLite.
abstract class AuthStore {
  Future<DealerAccount?> findAccountByEmail(String email);

  Future<DealerAccount?> findAccountById(int id);

  Future<DealerAccount> insertAccount({
    required String namaLengkap,
    required String namaDealer,
    required String email,
    required String passwordHash,
    required String createdAt,
  });

  Future<void> updateAccount({
    required int id,
    required String namaLengkap,
    required String namaDealer,
  });

  Future<void> updatePasswordHash(int id, String passwordHash);

  Future<String?> readPasswordHash(int id);

  Future<int?> readSessionAccountId();

  Future<void> writeSession(int accountId);

  Future<void> clearSession();

  Future<void> close();
}

/// Autentikasi dealer lokal — database SQLite terpisah `dealer_auth.db`.
///
/// Sengaja tidak menyentuh `dealer_motor.db` agar data stok & transaksi
/// yang sudah ada tidak terpengaruh.
class AuthService implements AuthStore {
  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'dealer_auth.db');
    _db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE accounts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama_lengkap TEXT NOT NULL,
          nama_dealer TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE COLLATE NOCASE,
          password_hash TEXT NOT NULL,
          created_at TEXT NOT NULL)''');
        await db.execute('''CREATE TABLE session(
          id INTEGER PRIMARY KEY CHECK (id = 1),
          account_id INTEGER NOT NULL,
          FOREIGN KEY(account_id) REFERENCES accounts(id) ON DELETE CASCADE)''');
      },
    );
    return _db!;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  @override
  Future<DealerAccount?> findAccountByEmail(String email) async {
    final rows = await (await _database).query(
      'accounts',
      where: 'email = ?',
      whereArgs: [_normalizeEmail(email)],
      limit: 1,
    );
    return rows.isEmpty ? null : DealerAccount.fromMap(rows.first);
  }

  @override
  Future<DealerAccount?> findAccountById(int id) async {
    final rows = await (await _database).query(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : DealerAccount.fromMap(rows.first);
  }

  @override
  Future<DealerAccount> insertAccount({
    required String namaLengkap,
    required String namaDealer,
    required String email,
    required String passwordHash,
    required String createdAt,
  }) async {
    final db = await _database;
    final id = await db.insert('accounts', {
      'nama_lengkap': namaLengkap.trim(),
      'nama_dealer': namaDealer.trim(),
      'email': _normalizeEmail(email),
      'password_hash': passwordHash,
      'created_at': createdAt,
    });
    return DealerAccount(
      id: id,
      namaLengkap: namaLengkap.trim(),
      namaDealer: namaDealer.trim(),
      email: _normalizeEmail(email),
      createdAt: createdAt,
    );
  }

  @override
  Future<void> updateAccount({
    required int id,
    required String namaLengkap,
    required String namaDealer,
  }) async {
    await (await _database).update(
      'accounts',
      {
        'nama_lengkap': namaLengkap.trim(),
        'nama_dealer': namaDealer.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> updatePasswordHash(int id, String passwordHash) async {
    await (await _database).update(
      'accounts',
      {'password_hash': passwordHash},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<String?> readPasswordHash(int id) async {
    final rows = await (await _database).query(
      'accounts',
      columns: ['password_hash'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['password_hash'] as String?;
  }

  @override
  Future<int?> readSessionAccountId() async {
    final rows = await (await _database).query(
      'session',
      columns: ['account_id'],
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['account_id'] as int?;
  }

  @override
  Future<void> writeSession(int accountId) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('session');
      await txn.insert('session', {'id': 1, 'account_id': accountId});
    });
  }

  @override
  Future<void> clearSession() async {
    await (await _database).delete('session');
  }

  @override
  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null) await db.close();
  }
}
