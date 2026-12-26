import 'package:jual_beli_motor_bekas/models/dealer_account.dart';
import 'package:jual_beli_motor_bekas/models/dealer_transaction.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';
import 'package:jual_beli_motor_bekas/services/auth_service.dart';
import 'package:jual_beli_motor_bekas/services/database_service.dart';

/// Penyimpanan akun in-memory untuk menguji [AuthProvider] tanpa SQLite.
class MemoryAuthStore implements AuthStore {
  final Map<String, ({DealerAccount account, String hash})> _byEmail = {};
  int _nextId = 1;
  int? _sessionAccountId;
  int passwordUpdates = 0;

  @override
  Future<DealerAccount?> findAccountByEmail(String email) async =>
      _byEmail[email.trim().toLowerCase()]?.account;

  @override
  Future<DealerAccount?> findAccountById(int id) async {
    for (final entry in _byEmail.values) {
      if (entry.account.id == id) return entry.account;
    }
    return null;
  }

  @override
  Future<DealerAccount> insertAccount({
    required String namaLengkap,
    required String namaDealer,
    required String email,
    required String passwordHash,
    required String createdAt,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_byEmail.containsKey(normalized)) {
      throw StateError('duplicate email');
    }
    final account = DealerAccount(
      id: _nextId++,
      namaLengkap: namaLengkap.trim(),
      namaDealer: namaDealer.trim(),
      email: normalized,
      createdAt: createdAt,
    );
    _byEmail[normalized] = (account: account, hash: passwordHash);
    return account;
  }

  @override
  Future<void> updateAccount({
    required int id,
    required String namaLengkap,
    required String namaDealer,
  }) async {
    final key = _byEmail.keys.firstWhere((k) => _byEmail[k]!.account.id == id);
    final entry = _byEmail[key]!;
    _byEmail[key] = (
      account: entry.account.copyWith(namaLengkap: namaLengkap.trim(), namaDealer: namaDealer.trim()),
      hash: entry.hash,
    );
  }

  @override
  Future<void> updatePasswordHash(int id, String passwordHash) async {
    passwordUpdates++;
    final key = _byEmail.keys.firstWhere((k) => _byEmail[k]!.account.id == id);
    final entry = _byEmail[key]!;
    _byEmail[key] = (account: entry.account, hash: passwordHash);
  }

  @override
  Future<String?> readPasswordHash(int id) async {
    for (final entry in _byEmail.values) {
      if (entry.account.id == id) return entry.hash;
    }
    return null;
  }

  @override
  Future<int?> readSessionAccountId() async => _sessionAccountId;

  @override
  Future<void> writeSession(int accountId) async {
    _sessionAccountId = accountId;
  }

  @override
  Future<void> clearSession() async {
    _sessionAccountId = null;
  }

  @override
  Future<void> close() async {}

  /// Akses hash tersimpan untuk asersi pengujian.
  String? hashOf(String email) => _byEmail[email.trim().toLowerCase()]?.hash;
}

/// Database dealer in-memory untuk menguji layar tanpa plugin SQLite.
class FakeDealerDatabase extends DatabaseService {
  List<Motor> motors;
  List<DealerTransaction> transactions;
  int _nextMotorId = 100;
  int _nextTxId = 1000;

  FakeDealerDatabase({
    List<Motor>? motors,
    List<DealerTransaction>? transactions,
  })  : motors = List.of(motors ?? const []),
        transactions = List.of(transactions ?? const []);

  @override
  Future<List<Motor>> getMotors() async => List.of(motors);

  @override
  Future<List<DealerTransaction>> getTransactions() async => List.of(transactions);

  @override
  Future<int> saveMotor(Motor motor) async {
    if (motor.id == null) {
      final id = _nextMotorId++;
      motors = [motor.copyWith(id: id), ...motors];
      return id;
    }
    motors = [for (final m in motors) m.id == motor.id ? motor : m];
    return motor.id!;
  }

  @override
  Future<void> deleteMotor(int id) async {
    motors = motors.where((m) => m.id != id).toList();
    transactions = transactions.where((t) => t.motorId != id).toList();
  }

  @override
  Future<void> addTransaction(DealerTransaction transaction) async {
    transactions = [
      DealerTransaction(
        id: _nextTxId++,
        motorId: transaction.motorId,
        type: transaction.type,
        amount: transaction.amount,
        date: transaction.date,
        note: transaction.note,
      ),
      ...transactions,
    ];
  }
}
