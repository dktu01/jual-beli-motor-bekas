import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/motor.dart';
import '../models/dealer_transaction.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'dealer_motor.db');
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE motors(
        id INTEGER PRIMARY KEY AUTOINCREMENT, brand TEXT NOT NULL,
        type TEXT NOT NULL, year INTEGER NOT NULL, kilometers INTEGER NOT NULL,
        condition TEXT NOT NULL, new_price INTEGER NOT NULL,
        buy_price INTEGER NOT NULL, status TEXT NOT NULL, photos TEXT NOT NULL,
        target_price INTEGER)''');
        await db.execute('''CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT, motor_id INTEGER NOT NULL,
        type TEXT NOT NULL, amount INTEGER NOT NULL, date TEXT NOT NULL,
        note TEXT NOT NULL, FOREIGN KEY(motor_id) REFERENCES motors(id))''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Migrasi aditif v1 -> v2: tambah kolom target harga jual (nullable).
        // Data motor & transaksi lama tidak diubah.
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE motors ADD COLUMN target_price INTEGER');
        }
      },
    );
    return _db!;
  }

  Future<List<Motor>> getMotors() async {
    final rows = await (await database).query('motors', orderBy: 'id DESC');
    return rows.map(Motor.fromMap).toList();
  }

  Future<int> saveMotor(Motor motor) async {
    final db = await database;
    if (motor.id == null) return db.insert('motors', motor.toMap());
    await db.update('motors', motor.toMap(), where: 'id=?', whereArgs: [motor.id]);
    return motor.id!;
  }

  Future<void> deleteMotor(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'motor_id=?', whereArgs: [id]);
    await db.delete('motors', where: 'id=?', whereArgs: [id]);
  }

  Future<List<DealerTransaction>> getTransactions() async {
    final rows = await (await database).query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map(DealerTransaction.fromMap).toList();
  }

  Future<void> addTransaction(DealerTransaction transaction) async {
    await (await database).insert('transactions', transaction.toMap());
  }
}
