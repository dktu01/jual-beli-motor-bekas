import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/dealer_provider.dart';
import '../logic/valuation.dart';
import '../widgets/money_text.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override State<TransactionsScreen> createState() => _TransactionsScreenState();
}
class _TransactionsScreenState extends State<TransactionsScreen> {
  int? selectedId;
  final price = TextEditingController();
  final form = GlobalKey<FormState>();
  @override void dispose() { price.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final available = p.motors.where((m) => m.status == 'Tersedia').toList();
    final selected = available.where((m) => m.id == selectedId).firstOrNull;
    return Scaffold(appBar: AppBar(title: const Text('Transaksi penjualan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (available.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16),
          child: Text('Tidak ada stok motor yang dapat dijual. Tambahkan motor terlebih dahulu.')))
        else Form(key: form, child: Column(children: [
          DropdownButtonFormField<int>(initialValue: selectedId != null && available.any((m) => m.id == selectedId) ? selectedId : null,
            decoration: const InputDecoration(labelText: 'Pilih motor'),
            items: available.map((m) => DropdownMenuItem(value: m.id, child: Text('${m.brand} ${m.type}'))).toList(),
            onChanged: (v) => setState(() => selectedId = v),
            validator: (v) => v == null ? 'Pilih motor terlebih dahulu.' : null),
          const SizedBox(height: 12),
          if (selected != null) Card(child: ListTile(title: const Text('Harga jual minimum'),
            subtitle: MoneyText(Valuation.minimumSalePrice(selected.buyPrice)))),
          TextFormField(controller: price, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Harga jual (Rp)', hintText: 'Contoh: 15000000'),
            validator: (v) {
              final n = int.tryParse(v ?? '');
              if (n == null || n <= 0) return 'Masukkan harga jual yang valid.';
              if (selected != null && !Valuation.isSaleAllowed(buyPrice: selected.buyPrice, salePrice: n)) {
                return 'Harga jual minimal ${Valuation.minimumSalePrice(selected.buyPrice)}.';
              }
              return null;
            }),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () async {
            if (!form.currentState!.validate() || selected == null) return;
            final err = await context.read<DealerProvider>().sellMotor(selected, int.parse(price.text));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? 'Transaksi penjualan berhasil disimpan.')));
            if (err == null) { price.clear(); setState(() => selectedId = null); }
          }, icon: const Icon(Icons.point_of_sale), label: const Text('Simpan penjualan')),
        ])),
        const SizedBox(height: 20),
        Text('Riwayat transaksi', style: Theme.of(context).textTheme.titleLarge),
        ...p.transactions.map((t) {
          final m = p.motors.where((m) => m.id == t.motorId).firstOrNull;
          return Card(child: ListTile(leading: Icon(t.type == 'Jual' ? Icons.sell : Icons.shopping_cart),
            title: Text('${t.type}: ${m == null ? 'Motor' : '${m.brand} ${m.type}'}'),
            subtitle: Text(t.date.substring(0, 10)), trailing: MoneyText(t.amount)));
        }),
      ]));
  }
}
