import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/valuation.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';
import 'package:jual_beli_motor_bekas/providers/dealer_provider.dart';
import 'package:jual_beli_motor_bekas/screens/estimation_screen.dart';
import 'package:jual_beli_motor_bekas/theme/app_theme.dart';
import 'package:jual_beli_motor_bekas/widgets/app_buttons.dart';
import 'package:jual_beli_motor_bekas/widgets/money_text.dart';
import 'package:jual_beli_motor_bekas/widgets/target_price_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Estimasi harga hitung read-only; target hanya berubah lewat aksi terpisah', (tester) async {
    _setSurface(tester);
    final year = DateTime.now().year - 2;
    const buyPrice = 12000000;
    final unit = Motor(
      id: 1,
      brand: 'Honda',
      type: 'Vario 160',
      year: year,
      kilometers: 25000,
      condition: 'Baik',
      newPrice: 20000000,
      buyPrice: buyPrice,
    );
    final db = FakeDealerDatabase(motors: [unit]);
    final provider = DealerProvider(db);
    await provider.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider<DealerProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const EstimationScreen(motorId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // age 2 → susut 20% → 16.000.000; km wajar 20.000; lebih 5.000 → −500.000 → 15.500.000.
    expect(find.text('Rp15.500.000'), findsWidgets);
    expect(find.text('Belum ditetapkan'), findsOneWidget);
    expect(find.text('Atur target harga jual'), findsOneWidget);

    // Estimasi tidak menulis apa pun ke data unit.
    expect(provider.motors.first.targetPrice, isNull);
    expect(db.motors.first.targetPrice, isNull);

    // Aksi terpisah: pengguna menetapkan target manual lewat dialog.
    Future<void> openTargetDialog() async {
      final button = find.widgetWithText(SecondaryButton, 'Atur target harga jual');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await openTargetDialog();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('BIKELY / TARGET HARGA'), findsOneWidget);

    // Field di dalam dialog (bukan field parameter di layar estimasi).
    final dialogField = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogField, '16000000');
    await tester.tap(find.text('Simpan target'));
    await tester.pumpAndSettle();

    expect(provider.motors.first.targetPrice, 16000000);
    expect(db.motors.first.targetPrice, 16000000);
    expect(find.text('Ubah target harga jual'), findsOneWidget);
    // Hasil estimasi tetap nilai hitung, tidak terpengaruh target.
    expect(find.text('Rp15.500.000'), findsWidgets);
  });

  testWidgets('Dialog target harga memvalidasi minimum dan bisa menghapus target', (tester) async {
    _setSurface(tester);
    const unit = Motor(
      id: 7,
      brand: 'Yamaha',
      type: 'NMAX',
      year: 2021,
      kilometers: 18000,
      condition: 'Sedang',
      newPrice: 30000000,
      buyPrice: 12000000,
      targetPrice: 15000000,
    );
    final minimum = Valuation.minimumSalePrice(unit.buyPrice);
    TargetPriceResult? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  result = await showTargetPriceDialog(context, motor: unit);
                },
                child: const Text('Buka dialog'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka dialog'));
    await tester.pumpAndSettle();

    // Di bawah minimum (110% × 12.000.000) ditolak.
    await tester.enterText(find.byType(TextFormField), '10000000');
    await tester.tap(find.text('Simpan target'));
    await tester.pumpAndSettle();
    expect(
      find.text('Target harga jual minimal ${rupiah(minimum)} (110% harga beli dealer).'),
      findsOneWidget,
    );
    expect(result, isNull);

    // Kosong ditolak.
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Simpan target'));
    await tester.pumpAndSettle();
    expect(find.text('Target harga jual wajib diisi.'), findsOneWidget);

    // Hapus target → hasil berisi targetPrice null.
    await tester.tap(find.text('Hapus target harga'));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.targetPrice, isNull);
  });
}
