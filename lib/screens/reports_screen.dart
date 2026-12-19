import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/dealer_provider.dart';
import '../widgets/money_text.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final sales = p.transactions.where((t) => t.type == 'Jual').toList();
    final purchases = p.transactions.where((t) => t.type == 'Beli').toList();
    final revenue = sales.fold<int>(0, (s, t) => s + t.amount);
    final cost = sales.fold<int>(0, (s, t) {
      final m = p.motors.where((m) => m.id == t.motorId).firstOrNull;
      return s + (m?.buyPrice ?? 0);
    });
    return Scaffold(appBar: AppBar(title: const Text('Laporan dealer')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _ReportCard('Motor tersedia', '${p.stockCount} unit', Icons.inventory),
        _ReportCard('Total motor tercatat', '${p.motors.length} unit', Icons.two_wheeler),
        _ReportCard('Jumlah transaksi pembelian', '${purchases.length}', Icons.shopping_cart),
        _ReportCard('Jumlah transaksi penjualan', '${sales.length}', Icons.sell),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ringkasan penjualan', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8), _Line('Omzet penjualan', revenue),
            _Line('Modal motor terjual', cost),
            const Divider(), _Line('Laba kotor', revenue - cost, bold: true),
          ]))),
        if (sales.isEmpty) const Center(child: Padding(
          padding: EdgeInsets.all(20), child: Text('Belum ada transaksi penjualan.'))),
      ]));
  }
}
class _ReportCard extends StatelessWidget {
  final String title, value; final IconData icon;
  const _ReportCard(this.title, this.value, this.icon);
  @override Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(icon), title: Text(title), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))));
}
class _Line extends StatelessWidget {
  final String label; final int value; final bool bold;
  const _Line(this.label, this.value, {this.bold = false});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      MoneyText(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
    ]));
}
