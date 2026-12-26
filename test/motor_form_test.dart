import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/valuation.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';
import 'package:jual_beli_motor_bekas/providers/dealer_provider.dart';
import 'package:jual_beli_motor_bekas/screens/motor_form_screen.dart';
import 'package:jual_beli_motor_bekas/theme/app_theme.dart';
import 'package:jual_beli_motor_bekas/widgets/app_buttons.dart';
import 'package:jual_beli_motor_bekas/widgets/app_text_field.dart';
import 'package:jual_beli_motor_bekas/widgets/money_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _field(String label) => find.descendant(
      of: find.widgetWithText(AppTextField, label),
      matching: find.byType(TextFormField),
    );

Finder _dialogButton(String label) => find.descendant(
      of: find.byType(Dialog),
      matching: find.widgetWithText(PrimaryButton, label),
    );

Future<void> _openFormViaNavigator(
  WidgetTester tester,
  DealerProvider provider,
  MotorFormScreen screen,
  void Function(bool? result) onResult,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<DealerProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => screen),
                  );
                  onResult(result);
                },
                child: const Text('Buka layar'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka layar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Form pembelian: taksiran read-only lalu simpan → stok Tersedia + transaksi Beli',
      (tester) async {
    _setSurface(tester);
    final db = FakeDealerDatabase();
    final provider = DealerProvider(db);
    await provider.initialize();
    bool? popped;

    await _openFormViaNavigator(
      tester,
      provider,
      const MotorFormScreen(),
      (result) => popped = result,
    );

    await tester.enterText(_field('Merek'), ' Honda ');
    await tester.enterText(_field('Tipe / model'), 'Beat');
    await tester.enterText(_field('Tahun'), '2022');
    await tester.enterText(_field('Kilometer'), '25000');
    await tester.enterText(_field('Harga baru (Rp)'), '20000000');
    await tester.enterText(_field('Harga beli dealer (Rp)'), '12000000');
    await tester.pump();

    // Taksiran hanya ditampilkan sebagai acuan read-only.
    final nowYear = DateTime.now().year;
    final expectedEstimate = Valuation.estimate(
      newPrice: 20000000,
      age: (nowYear - 2022).clamp(0, 999),
      kilometers: 25000,
      condition: 'Baik',
    );
    expect(find.text(rupiah(expectedEstimate)), findsOneWidget);
    expect(db.motors, isEmpty);

    await tester.tap(find.text('Simpan pembelian'));
    await tester.pumpAndSettle();
    expect(find.text('BIKELY / PEMBELIAN'), findsOneWidget);

    await tester.tap(_dialogButton('Simpan pembelian'));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    expect(find.byType(MotorFormScreen), findsNothing);
    expect(db.motors, hasLength(1));
    final saved = db.motors.single;
    expect(saved.id, isNotNull);
    expect(saved.brand, 'Honda');
    expect(saved.type, 'Beat');
    expect(saved.year, 2022);
    expect(saved.kilometers, 25000);
    expect(saved.condition, 'Baik');
    expect(saved.newPrice, 20000000);
    expect(saved.buyPrice, 12000000);
    expect(saved.status, 'Tersedia');
    expect(saved.targetPrice, isNull);

    // Transaksi pembelian otomatis (perilaku bisnis lama).
    expect(db.transactions, hasLength(1));
    final tx = db.transactions.single;
    expect(tx.type, 'Beli');
    expect(tx.motorId, saved.id);
    expect(tx.amount, 12000000);
  });

  testWidgets('Form ubah unit: mempertahankan status Terjual & target, tanpa transaksi Beli baru',
      (tester) async {
    _setSurface(tester);
    const existing = Motor(
      id: 5,
      brand: 'Yamaha',
      type: 'NMAX',
      year: 2021,
      kilometers: 18000,
      condition: 'Sedang',
      newPrice: 30000000,
      buyPrice: 15000000,
      status: 'Terjual',
      targetPrice: 18000000,
    );
    final db = FakeDealerDatabase(motors: [existing]);
    final provider = DealerProvider(db);
    await provider.initialize();
    bool? popped;

    await _openFormViaNavigator(
      tester,
      provider,
      const MotorFormScreen(motor: existing),
      (result) => popped = result,
    );

    expect(find.textContaining('sudah terjual'), findsOneWidget);
    await tester.enterText(_field('Harga beli dealer (Rp)'), '16000000');
    await tester.pump();
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('BIKELY / PEMBELIAN'), findsOneWidget);
    await tester.tap(_dialogButton('Simpan perubahan'));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    final updated = db.motors.single;
    expect(updated.id, 5);
    expect(updated.brand, 'Yamaha');
    expect(updated.type, 'NMAX');
    expect(updated.buyPrice, 16000000);
    expect(updated.status, 'Terjual');
    expect(updated.targetPrice, 18000000);
    expect(db.transactions, isEmpty);
  });

  testWidgets('Form pembelian: keluar sebelum simpan memunculkan konfirmasi buang draf',
      (tester) async {
    _setSurface(tester);
    final db = FakeDealerDatabase();
    final provider = DealerProvider(db);
    await provider.initialize();
    bool? popped = false;

    await _openFormViaNavigator(
      tester,
      provider,
      const MotorFormScreen(),
      (result) => popped = result,
    );

    await tester.enterText(_field('Merek'), 'Suzuki');
    await tester.pump();
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus draf pembelian'), findsOneWidget);
    expect(find.text('Hapus draf'), findsOneWidget);

    await tester.tap(find.text('Hapus draf'));
    await tester.pumpAndSettle();

    expect(find.byType(MotorFormScreen), findsNothing);
    expect(popped, isNull);
    expect(db.motors, isEmpty);
    expect(db.transactions, isEmpty);
  });
}
