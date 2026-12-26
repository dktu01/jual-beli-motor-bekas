import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/valuation.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';
import 'package:jual_beli_motor_bekas/providers/dealer_provider.dart';
import 'package:jual_beli_motor_bekas/screens/sale_screen.dart';
import 'package:jual_beli_motor_bekas/theme/app_theme.dart';
import 'package:jual_beli_motor_bekas/widgets/app_buttons.dart';
import 'package:jual_beli_motor_bekas/widgets/app_text_field.dart';
import 'package:jual_beli_motor_bekas/widgets/money_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

void _setSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 1800);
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

String _fieldText(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(of: _field(label), matching: find.byType(EditableText)),
    )
    .controller
    .text;

Future<void> _openSaleViaNavigator(
  WidgetTester tester,
  DealerProvider provider,
  SaleScreen screen,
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
  testWidgets(
      'Penjualan: prefill dari target, tolak di bawah minimum, simpan nama pembeli & ubah status',
      (tester) async {
    _setSurface(tester);
    final year = DateTime.now().year;
    final unit = Motor(
      id: 1,
      brand: 'Honda',
      type: 'Vario 160',
      year: year,
      kilometers: 25000,
      condition: 'Baik',
      newPrice: 20000000,
      buyPrice: 12000000,
      targetPrice: 16000000,
    );
    final db = FakeDealerDatabase(motors: [unit]);
    final provider = DealerProvider(db);
    await provider.initialize();
    bool? popped;

    await _openSaleViaNavigator(
      tester,
      provider,
      const SaleScreen(initialMotorId: 1),
      (result) => popped = result,
    );

    // Harga terisi dari target harga jual yang ditetapkan manual (bukan estimasi).
    expect(_fieldText(tester, 'Harga jual (Rp)'), '16000000');
    final minimum = Valuation.minimumSalePrice(unit.buyPrice);

    await tester.enterText(_field('Nama pembeli (opsional)'), 'Budi Santoso');
    await tester.enterText(_field('Harga jual (Rp)'), '13000000');
    await tester.tap(find.text('Simpan penjualan'));
    await tester.pumpAndSettle();

    expect(find.text('Harga jual minimal ${rupiah(minimum)}.'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(db.transactions, isEmpty);
    expect(db.motors.single.status, 'Tersedia');
    expect(popped, isNull);

    await tester.enterText(_field('Harga jual (Rp)'), '16500000');
    await tester.pump();
    await tester.tap(find.text('Simpan penjualan'));
    await tester.pumpAndSettle();

    expect(find.text('BIKELY / PENJUALAN'), findsOneWidget);
    await tester.tap(_dialogButton('Simpan penjualan'));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    expect(find.byType(SaleScreen), findsNothing);
    expect(db.transactions, hasLength(1));
    final tx = db.transactions.single;
    expect(tx.type, 'Jual');
    expect(tx.motorId, 1);
    expect(tx.amount, 16500000);
    expect(tx.note, 'Budi Santoso');
    expect(db.motors.single.status, 'Terjual');
    expect(db.motors.single.buyPrice, 12000000);
    expect(provider.totalProfit, 4500000);
  });

  testWidgets(
      'Penjualan: pilih unit tanpa target → harga tidak terisi otomatis; pembeli opsional',
      (tester) async {
    _setSurface(tester);
    const unit = Motor(
      id: 9,
      brand: 'Yamaha',
      type: 'NMAX',
      year: 2021,
      kilometers: 18000,
      condition: 'Sedang',
      newPrice: 30000000,
      buyPrice: 15000000,
    );
    final db = FakeDealerDatabase(motors: [unit]);
    final provider = DealerProvider(db);
    await provider.initialize();
    bool? popped;

    await _openSaleViaNavigator(
      tester,
      provider,
      const SaleScreen(),
      (result) => popped = result,
    );

    expect(find.text('Pilih unit yang akan dijual'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yamaha NMAX · 2021').last);
    await tester.pumpAndSettle();

    // Tanpa target harga jual, kolom harga tidak diisi otomatis.
    expect(_fieldText(tester, 'Harga jual (Rp)'), isEmpty);
    final minimum = Valuation.minimumSalePrice(unit.buyPrice);

    await tester.enterText(_field('Harga jual (Rp)'), '${minimum - 1}');
    await tester.tap(find.text('Simpan penjualan'));
    await tester.pumpAndSettle();
    expect(find.text('Harga jual minimal ${rupiah(minimum)}.'), findsOneWidget);
    expect(db.transactions, isEmpty);

    await tester.enterText(_field('Harga jual (Rp)'), '$minimum');
    await tester.pump();
    await tester.tap(find.text('Simpan penjualan'));
    await tester.pumpAndSettle();
    await tester.tap(_dialogButton('Simpan penjualan'));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    final tx = db.transactions.single;
    expect(tx.type, 'Jual');
    expect(tx.amount, minimum);
    expect(tx.note, isEmpty);
    expect(db.motors.single.status, 'Terjual');
  });
}
