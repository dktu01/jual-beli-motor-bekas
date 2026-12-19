import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/dealer_provider.dart';
import '../widgets/money_text.dart';
import 'motor_form_screen.dart';

class MotorListScreen extends StatelessWidget {
  const MotorListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    return Scaffold(appBar: AppBar(title: const Text('Data motor & stok')),
      body: p.loading ? const Center(child: CircularProgressIndicator())
      : p.motors.isEmpty ? const Center(child: Text('Belum ada motor. Tambahkan motor pertama.'))
      : ListView.builder(padding: const EdgeInsets.all(12), itemCount: p.motors.length,
        itemBuilder: (context, i) {
          final m = p.motors[i];
          return Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.two_wheeler)),
            title: Text('${m.brand} ${m.type}'),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m.year} • ${m.kilometers} km • ${m.condition}'),
              Text('Harga beli: ${rupiah(m.buyPrice)}'),
              Text(m.status, style: TextStyle(color: m.status == 'Tersedia' ? Colors.green : Colors.grey)),
            ]),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => MotorFormScreen(motor: m)));
                } else if (v == 'delete') {
                  final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                    title: const Text('Hapus motor?'), content: const Text('Data dan riwayat transaksi motor ini akan dihapus.'),
                    actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus'))]));
                  if (ok == true && m.id != null) await p.deleteMotor(m.id!);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ]),
          ));
        }),
    );
  }
}
