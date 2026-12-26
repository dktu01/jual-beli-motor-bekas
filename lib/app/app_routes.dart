import 'package:material_ui/material_ui.dart';

import '../models/motor.dart';
import '../screens/estimation_screen.dart';
import '../screens/motor_detail_screen.dart';
import '../screens/motor_form_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/sale_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/transaction_detail_screen.dart';

/// Navigasi terpusat untuk layar yang di-push di atas AppShell.
abstract final class AppRoutes {
  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }

  /// Form pembelian baru / ubah unit. Mengembalikan `true` bila tersimpan.
  static Future<bool?> purchase(BuildContext context, {Motor? motor}) =>
      push<bool>(context, MotorFormScreen(motor: motor));

  static Future<void> motorDetail(BuildContext context, int motorId) =>
      push<void>(context, MotorDetailScreen(motorId: motorId));

  /// Form penjualan; [initialMotorId] memilih unit lebih dulu.
  static Future<bool?> sale(BuildContext context, {int? initialMotorId}) =>
      push<bool>(context, SaleScreen(initialMotorId: initialMotorId));

  /// Kalkulator estimasi harga (read-only) dengan panel target terpisah.
  static Future<void> estimation(BuildContext context, {int? motorId}) =>
      push<void>(context, EstimationScreen(motorId: motorId));

  static Future<void> reports(BuildContext context) =>
      push<void>(context, const ReportsScreen());

  static Future<void> transactionDetail(BuildContext context, int transactionId) =>
      push<void>(context, TransactionDetailScreen(transactionId: transactionId));

  static Future<void> profile(BuildContext context) =>
      push<void>(context, const ProfileScreen());

  static Future<void> settings(BuildContext context) =>
      push<void>(context, const SettingsScreen());
}
