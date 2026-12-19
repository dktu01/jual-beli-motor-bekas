import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/valuation.dart';

void main() {
  group('Taksiran harga motor', () {
    test('usia 3 tahun, kilometer wajar, kondisi baik', () {
      expect(Valuation.estimate(newPrice: 20000000, age: 3, kilometers: 30000, condition: 'Baik'), 14000000);
    });
    test('kelebihan 5.000 km mengurangi Rp500.000', () {
      expect(Valuation.estimate(newPrice: 20000000, age: 3, kilometers: 35000, condition: 'Baik'), 13500000);
    });
    test('kondisi sedang mendapat pengurangan 5 persen', () {
      expect(Valuation.estimate(newPrice: 20000000, age: 3, kilometers: 30000, condition: 'Sedang'), 13300000);
    });
    test('penyusutan usia dibatasi 70 persen', () {
      expect(Valuation.estimate(newPrice: 20000000, age: 8, kilometers: 80000, condition: 'Baik'), 6000000);
    });
    test('harga jual di bawah harga beli plus 10 persen ditolak', () {
      expect(Valuation.isSaleAllowed(buyPrice: 10000000, salePrice: 10500000), false);
    });
    test('harga jual tepat pada batas minimum diterima', () {
      expect(Valuation.isSaleAllowed(buyPrice: 10000000, salePrice: 11000000), true);
    });
    test('harga taksiran dibulatkan ke kelipatan Rp50.000', () {
      final result = Valuation.estimate(newPrice: 19900000, age: 0, kilometers: 0, condition: 'Baik');
      expect(result % 50000, 0);
    });
  });
}
