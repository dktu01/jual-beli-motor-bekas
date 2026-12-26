import 'dart:math' as math;

import 'valuation.dart';

/// Rincian langkah perhitungan estimasi harga untuk tampilan penjelasan.
///
/// Kelas ini **bukan** sumber aturan bisnis: nilai akhir [estimate] selalu
/// berasal dari [Valuation.estimate] sehingga konsisten dengan unit test
/// `valuation_test.dart`. Komponen antara hanya ditampilkan untuk membantu
/// pengguna memahami langkah perhitungan.
class EstimationBreakdown {
  final int estimate;
  final int age;
  final int year;
  final int newPrice;
  final int km;
  final double depreciationRate;
  final double afterDepreciation;
  final int reasonableKm;
  final int excessKm;
  final int kmPenalty;
  final double conditionRate;
  final double afterCondition;

  const EstimationBreakdown({
    required this.estimate,
    required this.age,
    required this.year,
    required this.newPrice,
    required this.km,
    required this.depreciationRate,
    required this.afterDepreciation,
    required this.reasonableKm,
    required this.excessKm,
    required this.kmPenalty,
    required this.conditionRate,
    required this.afterCondition,
  });

  /// Menghitung rincian estimasi untuk [newPrice], [year], [km], dan
  /// [condition] pada tahun berjalan [nowYear].
  factory EstimationBreakdown.compute({
    required int newPrice,
    required int year,
    required int km,
    required String condition,
    required int nowYear,
  }) {
    final age = nowYear - year;
    final estimate = Valuation.estimate(
      newPrice: newPrice,
      age: age,
      kilometers: km,
      condition: condition,
    );
    final depreciationRate = math.min(age * 0.10, 0.70);
    final afterDepreciation = newPrice * (1 - depreciationRate);
    final reasonableKm = age * 10000;
    final excessKm = math.max(0, km - reasonableKm);
    final kmPenalty = (excessKm ~/ 1000) * 100000;
    final conditionRate = switch (condition.toLowerCase()) {
      'sedang' => 0.05,
      'buruk' => 0.15,
      _ => 0.0,
    };
    final afterCondition =
        math.max(0.0, (afterDepreciation - kmPenalty) * (1 - conditionRate));
    return EstimationBreakdown(
      estimate: estimate,
      age: age,
      year: year,
      newPrice: newPrice,
      km: km,
      depreciationRate: depreciationRate,
      afterDepreciation: afterDepreciation,
      reasonableKm: reasonableKm,
      excessKm: excessKm,
      kmPenalty: kmPenalty,
      conditionRate: conditionRate,
      afterCondition: afterCondition,
    );
  }
}
