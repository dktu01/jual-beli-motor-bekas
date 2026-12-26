import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/estimation_breakdown.dart';
import 'package:jual_beli_motor_bekas/logic/valuation.dart';

void main() {
  group('Rincian estimasi harga (read-only)', () {
    test('usia 4 tahun, km wajar, kondisi Baik', () {
      final b = EstimationBreakdown.compute(
        newPrice: 20000000,
        year: 2022,
        km: 25000,
        condition: 'Baik',
        nowYear: 2026,
      );
      expect(b.age, 4);
      expect(b.depreciationRate, closeTo(0.40, 0.0001));
      expect(b.afterDepreciation, closeTo(12000000, 0.0001));
      expect(b.reasonableKm, 40000);
      expect(b.excessKm, 0);
      expect(b.kmPenalty, 0);
      expect(b.conditionRate, 0.0);
      expect(b.afterCondition, closeTo(12000000, 0.0001));
      expect(b.estimate, 12000000);
      expect(
        b.estimate,
        Valuation.estimate(
            newPrice: 20000000, age: 4, kilometers: 25000, condition: 'Baik'),
      );
    });

    test('kelebihan kilometer dikenai penalti Rp100.000 per 1.000 km', () {
      final b = EstimationBreakdown.compute(
        newPrice: 20000000,
        year: 2022,
        km: 47500,
        condition: 'Baik',
        nowYear: 2026,
      );
      expect(b.reasonableKm, 40000);
      expect(b.excessKm, 7500);
      expect(b.kmPenalty, 700000);
      expect(b.afterCondition, closeTo(11300000, 0.0001));
      expect(b.estimate, 11300000);
      expect(
        b.estimate,
        Valuation.estimate(
            newPrice: 20000000, age: 4, kilometers: 47500, condition: 'Baik'),
      );
    });

    test('kondisi Sedang −5% dan Buruk −15%, nama kondisi tidak peka huruf',
        () {
      final sedang = EstimationBreakdown.compute(
        newPrice: 20000000,
        year: 2022,
        km: 40000,
        condition: 'sedang',
        nowYear: 2026,
      );
      expect(sedang.conditionRate, closeTo(0.05, 0.0001));
      expect(sedang.afterCondition, closeTo(11400000, 0.0001));
      expect(sedang.estimate, 11400000);

      final buruk = EstimationBreakdown.compute(
        newPrice: 20000000,
        year: 2022,
        km: 40000,
        condition: 'Buruk',
        nowYear: 2026,
      );
      expect(buruk.conditionRate, closeTo(0.15, 0.0001));
      expect(buruk.afterCondition, closeTo(10200000, 0.0001));
      expect(buruk.estimate, 10200000);

      expect(
        buruk.estimate,
        Valuation.estimate(
            newPrice: 20000000, age: 4, kilometers: 40000, condition: 'Buruk'),
      );
    });

    test('penyusutan dibatasi 70% untuk unit berusia lebih dari 7 tahun', () {
      final b = EstimationBreakdown.compute(
        newPrice: 20000000,
        year: 2016,
        km: 100000,
        condition: 'Baik',
        nowYear: 2026,
      );
      expect(b.age, 10);
      expect(b.depreciationRate, closeTo(0.70, 0.0001));
      expect(b.afterDepreciation, closeTo(6000000, 0.0001));
      expect(b.reasonableKm, 100000);
      expect(b.excessKm, 0);
      expect(b.estimate, 6000000);
    });

    test('nilai tidak pernah negatif walau kilometer sangat berlebih', () {
      final b = EstimationBreakdown.compute(
        newPrice: 10000000,
        year: 2020,
        km: 500000,
        condition: 'Buruk',
        nowYear: 2026,
      );
      expect(b.age, 6);
      expect(b.afterDepreciation, closeTo(4000000, 0.0001));
      expect(b.excessKm, 440000);
      expect(b.kmPenalty, 44000000);
      expect(b.afterCondition, 0.0);
      expect(b.estimate, 0);
      expect(
        b.estimate,
        Valuation.estimate(
            newPrice: 10000000, age: 6, kilometers: 500000, condition: 'Buruk'),
      );
    });

    test('nilai akhir selalu sama dengan Valuation.estimate di semua kondisi',
        () {
      const cases = [
        (20000000, 2026, 0, 'Baik'),
        (20000000, 2021, 48000, 'Sedang'),
        (27000000, 2019, 90000, 'Buruk'),
        (15000000, 2010, 120000, 'Baik'),
        (17500000, 2024, 31000, 'sedang'),
      ];
      for (final (newPrice, year, km, condition) in cases) {
        final b = EstimationBreakdown.compute(
          newPrice: newPrice,
          year: year,
          km: km,
          condition: condition,
          nowYear: 2026,
        );
        expect(
          b.estimate,
          Valuation.estimate(
            newPrice: newPrice,
            age: 2026 - year,
            kilometers: km,
            condition: condition,
          ),
          reason: 'newPrice=$newPrice year=$year km=$km condition=$condition',
        );
      }
    });
  });
}
