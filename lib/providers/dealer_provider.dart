import 'package:flutter/foundation.dart';
import '../models/motor.dart';
import '../models/dealer_transaction.dart';
import '../services/database_service.dart';
import '../logic/valuation.dart';

class DealerProvider extends ChangeNotifier {
  final DatabaseService db;
  DealerProvider(this.db);

  List<Motor> motors = [];
  List<DealerTransaction> transactions = [];
  bool loading = false;
  String? error;

  Future<void> initialize() async {
    loading = true; error = null; notifyListeners();
    try {
      await refresh();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> refresh() async {
    motors = await db.getMotors();
    transactions = await db.getTransactions();
    notifyListeners();
  }

  Future<void> saveMotor(Motor motor) async {
    final id = await db.saveMotor(motor);
    if (motor.id == null) {
      await db.addTransaction(DealerTransaction(
        motorId: id, type: 'Beli', amount: motor.buyPrice,
        date: DateTime.now().toIso8601String(), note: 'Pencatatan stok motor'));
    }
    await refresh();
  }

  Future<void> deleteMotor(int id) async {
    await db.deleteMotor(id);
    await refresh();
  }

  Future<String?> sellMotor(Motor motor, int salePrice, {String note = ''}) async {
    if (!Valuation.isSaleAllowed(buyPrice: motor.buyPrice, salePrice: salePrice)) {
      return 'Harga jual minimal Rp${Valuation.minimumSalePrice(motor.buyPrice)}.';
    }
    if (motor.status != 'Tersedia') return 'Motor sudah terjual.';
    await db.addTransaction(DealerTransaction(motorId: motor.id!, type: 'Jual',
      amount: salePrice, date: DateTime.now().toIso8601String(), note: note.trim()));
    await db.saveMotor(motor.copyWith(status: 'Terjual'));
    await refresh();
    return null;
  }

  int get stockCount => motors.where((m) => m.status == 'Tersedia').length;
  int get totalProfit {
    var profit = 0;
    for (final t in transactions.where((t) => t.type == 'Jual')) {
      final motor = motors.where((m) => m.id == t.motorId).firstOrNull;
      if (motor != null) profit += t.amount - motor.buyPrice;
    }
    return profit;
  }
}
