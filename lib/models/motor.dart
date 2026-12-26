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

  /// Target harga jual yang ditetapkan dealer (opsional).
  ///
  /// Fitur ini terpisah dari fitur estimasi harga: nilainya diisi lewat aksi
  /// "Atur target harga jual" dan tidak pernah dihitung otomatis dari
  /// [newPrice]/[kilometers]. Bila null, kartu unit memakai [buyPrice].
  final int? targetPrice;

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
    this.targetPrice,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'brand': brand,
        'type': type,
        'year': year,
        'kilometers': kilometers,
        'condition': condition,
        'new_price': newPrice,
        'buy_price': buyPrice,
        'status': status,
        'photos': photos.join('|'),
        'target_price': targetPrice,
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
            .split('|')
            .where((e) => e.isNotEmpty)
            .toList(),
        targetPrice: map['target_price'] as int?,
      );

  Motor copyWith({
    int? id,
    String? status,
    int? buyPrice,
    List<String>? photos,
    int? targetPrice,
    bool clearTargetPrice = false,
  }) =>
      Motor(
        id: id ?? this.id,
        brand: brand,
        type: type,
        year: year,
        kilometers: kilometers,
        condition: condition,
        newPrice: newPrice,
        buyPrice: buyPrice ?? this.buyPrice,
        status: status ?? this.status,
        photos: photos ?? this.photos,
        targetPrice: clearTargetPrice ? null : (targetPrice ?? this.targetPrice),
      );
}
