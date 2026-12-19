class Motor {
  final int? id;
  final String brand;
  final String type;
  final int year;
  final int kilometers;
  final String condition;
  final int newPrice;
  final int buyPrice;
  final String status;
  final List<String> photos;

  const Motor({
    this.id,
    required this.brand,
    required this.type,
    required this.year,
    required this.kilometers,
    required this.condition,
    required this.newPrice,
    required this.buyPrice,
    this.status = 'Tersedia',
    this.photos = const [],
  });

  Map<String, Object?> toMap() => {
    'id': id, 'brand': brand, 'type': type, 'year': year,
    'kilometers': kilometers, 'condition': condition,
    'new_price': newPrice, 'buy_price': buyPrice,
    'status': status, 'photos': photos.join('|'),
  };

  factory Motor.fromMap(Map<String, Object?> map) => Motor(
    id: map['id'] as int?,
    brand: map['brand'] as String,
    type: map['type'] as String,
    year: map['year'] as int,
    kilometers: map['kilometers'] as int,
    condition: map['condition'] as String,
    newPrice: map['new_price'] as int,
    buyPrice: map['buy_price'] as int,
    status: map['status'] as String? ?? 'Tersedia',
    photos: (map['photos'] as String? ?? '')
        .split('|').where((e) => e.isNotEmpty).toList(),
  );

  Motor copyWith({int? id, String? status, int? buyPrice, List<String>? photos}) =>
      Motor(id: id ?? this.id, brand: brand, type: type, year: year,
        kilometers: kilometers, condition: condition, newPrice: newPrice,
        buyPrice: buyPrice ?? this.buyPrice, status: status ?? this.status,
        photos: photos ?? this.photos);
}
