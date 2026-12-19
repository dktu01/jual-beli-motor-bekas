import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/motor.dart';
import '../logic/valuation.dart';
import '../providers/dealer_provider.dart';
import '../widgets/money_text.dart';

class MotorFormScreen extends StatefulWidget {
  final Motor? motor;
  const MotorFormScreen({super.key, this.motor});
  @override State<MotorFormScreen> createState() => _MotorFormScreenState();
}
class _MotorFormScreenState extends State<MotorFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController brand, type, year, km, newPrice, buyPrice;
  String condition = 'Baik';
  List<String> photos = [];
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final m = widget.motor;
    brand = TextEditingController(text: m?.brand ?? '');
    type = TextEditingController(text: m?.type ?? '');
    year = TextEditingController(text: m?.year.toString() ?? '');
    km = TextEditingController(text: m?.kilometers.toString() ?? '');
    newPrice = TextEditingController(text: m?.newPrice.toString() ?? '');
    buyPrice = TextEditingController(text: m?.buyPrice.toString() ?? '');
    condition = m?.condition ?? 'Baik'; photos = List.of(m?.photos ?? []);
  }
  @override void dispose() {
    brand.dispose(); type.dispose(); year.dispose(); km.dispose(); newPrice.dispose(); buyPrice.dispose(); super.dispose();
  }
  int _number(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;
  Future<void> _pickPhotos() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) setState(() => photos = picked.map((e) => e.path).toList());
  }
  @override
  Widget build(BuildContext context) {
    final age = DateTime.now().year - (_number(year));
    final estimate = (_number(newPrice) > 0 && year.text.isNotEmpty)
      ? Valuation.estimate(newPrice: _number(newPrice), age: age < 0 ? 0 : age,
          kilometers: _number(km), condition: condition) : 0;
    return Scaffold(appBar: AppBar(title: Text(widget.motor == null ? 'Tambah motor' : 'Ubah motor')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(16), children: [
        _field(brand, 'Merek', 'Contoh: Honda'),
        _field(type, 'Tipe / model', 'Contoh: Vario 160'),
        _field(year, 'Tahun', 'Contoh: 2022', numeric: true),
        _field(km, 'Kilometer', 'Contoh: 25000', numeric: true),
        DropdownButtonFormField<String>(initialValue: condition, decoration: const InputDecoration(labelText: 'Kondisi'),
          items: ['Baik', 'Sedang', 'Buruk'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => condition = v ?? 'Baik')),
        const SizedBox(height: 12),
        _field(newPrice, 'Harga baru (Rp)', 'Contoh: 20000000', numeric: true),
        _field(buyPrice, 'Harga beli dealer (Rp)', 'Contoh: 12000000', numeric: true),
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('Hasil taksiran harga beli', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6), MoneyText(estimate, style: Theme.of(context).textTheme.titleLarge),
            const Text('Masukkan harga beli aktual dealer pada kolom di atas.')]))),
        OutlinedButton.icon(onPressed: _pickPhotos, icon: const Icon(Icons.photo_library),
          label: Text('Pilih foto motor (${photos.length})')),
        if (photos.isNotEmpty) Text('${photos.length} foto dipilih.'),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: saving ? null : _save,
          icon: const Icon(Icons.save), label: Text(saving ? 'Menyimpan...' : 'Simpan motor')),
      ])));
  }
  Widget _field(TextEditingController c, String label, String hint, {bool numeric = false}) =>
    Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(
      controller: c, keyboardType: numeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return '$label wajib diisi.';
        if (numeric) {
          final n = int.tryParse(v);
          if (n == null || n < 0) return '$label harus berupa angka positif.';
        }
        final parsed = int.tryParse(v);
        if (label == 'Tahun' && parsed != null && parsed > DateTime.now().year) {
          return 'Tahun tidak boleh melebihi tahun sekarang.';
        }
        return null;
      }));
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => saving = true);
    final m = Motor(id: widget.motor?.id, brand: brand.text.trim(), type: type.text.trim(),
      year: _number(year), kilometers: _number(km), condition: condition,
      newPrice: _number(newPrice), buyPrice: _number(buyPrice),
      status: widget.motor?.status ?? 'Tersedia', photos: photos);
    try {
      await context.read<DealerProvider>().saveMotor(m);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally { if (mounted) setState(() => saving = false); }
  }
}
