import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/dealer_provider.dart';
import '../widgets/money_text.dart';
import 'motor_list_screen.dart';
import 'transactions_screen.dart';
import 'reports_screen.dart';
import 'motor_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Dealer Motor Bekas')),
      body: p.loading ? const Center(child: CircularProgressIndicator())
        : p.error != null ? Center(child: Text('Terjadi kesalahan: ${p.error}'))
        : RefreshIndicator(onRefresh: p.refresh, child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Ringkasan dealer', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _SummaryCard(title: 'Stok tersedia', value: '${p.stockCount}', icon: Icons.two_wheeler)),
              const SizedBox(width: 10),
              Expanded(child: _SummaryCard(title: 'Total motor', value: '${p.motors.length}', icon: Icons.inventory_2)),
            ]),
            const SizedBox(height: 10),
            Card(child: ListTile(leading: const Icon(Icons.trending_up),
              title: const Text('Laba terealisasi'), subtitle: MoneyText(p.totalProfit))),
            const SizedBox(height: 18),
            _NavTile(icon: Icons.add_circle, title: 'Tambah motor', subtitle: 'Catat motor masuk ke stok',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MotorFormScreen()))),
            _NavTile(icon: Icons.motorcycle, title: 'Data motor / stok', subtitle: 'Lihat, ubah, hapus data motor',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MotorListScreen()))),
            _NavTile(icon: Icons.swap_horiz, title: 'Transaksi jual', subtitle: 'Catat penjualan motor',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsScreen()))),
            _NavTile(icon: Icons.assessment, title: 'Laporan laba', subtitle: 'Ringkasan pembelian dan penjualan',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()))),
          ],
        )),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MotorFormScreen())),
        icon: const Icon(Icons.add), label: const Text('Motor baru')),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title, value; final IconData icon;
  const _SummaryCard({required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineMedium),
        Text(title)])));
}
class _NavTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _NavTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(icon), title: Text(title), subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right), onTap: onTap));
}
