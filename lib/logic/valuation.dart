import 'dart:math';

class Valuation {
  static int estimate({
    required int newPrice,
    required int age,
    required int kilometers,
    required String condition,
  }) {
    if (newPrice < 0 || age < 0 || kilometers < 0) {
      throw ArgumentError('Harga, usia, dan kilometer tidak boleh negatif.');
    }
    final depreciationRate = min(age * 0.10, 0.70);
    var result = newPrice * (1 - depreciationRate);
    final reasonableKm = age * 10000;
    final excessKm = max(0, kilometers - reasonableKm);
    result -= (excessKm ~/ 1000) * 100000;
    final conditionRate = switch (condition.toLowerCase()) {
      'sedang' => 0.05,
      'buruk' => 0.15,
      _ => 0.0,
    };
    result *= (1 - conditionRate);
    result = max(0, result);
    return (result / 50000).round() * 50000;
  }

  static int minimumSalePrice(int buyPrice) {
    if (buyPrice < 0) throw ArgumentError('Harga beli tidak boleh negatif.');
    return (buyPrice * 1.10).ceil();
  }

  static bool isSaleAllowed({required int buyPrice, required int salePrice}) =>
      salePrice >= minimumSalePrice(buyPrice);
}
