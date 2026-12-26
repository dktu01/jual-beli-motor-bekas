/// Akun dealer yang tersimpan di database autentikasi lokal (`dealer_auth.db`).
///
/// Akun ini tidak berhubungan dengan tabel `motors`/`transactions` di
/// `dealer_motor.db`, sehingga data operasional tetap utuh.
class DealerAccount {
  final int? id;
  final String namaLengkap;
  final String namaDealer;
  final String email;
  final String createdAt;

  const DealerAccount({
    this.id,
    required this.namaLengkap,
    required this.namaDealer,
    required this.email,
    required this.createdAt,
  });

  /// Inisial untuk avatar, mis. "Admin Garasi" → "AG".
  String get inisial {
    final parts = namaLengkap
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'D';
    if (parts.length == 1) {
      final one = parts.first;
      return one.substring(0, one.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'nama_lengkap': namaLengkap,
        'nama_dealer': namaDealer,
        'email': email,
        'created_at': createdAt,
      };

  factory DealerAccount.fromMap(Map<String, Object?> map) => DealerAccount(
        id: map['id'] as int?,
        namaLengkap: map['nama_lengkap'] as String,
        namaDealer: map['nama_dealer'] as String,
        email: map['email'] as String,
        createdAt: map['created_at'] as String? ?? '',
      );

  DealerAccount copyWith({
    int? id,
    String? namaLengkap,
    String? namaDealer,
    String? email,
    String? createdAt,
  }) =>
      DealerAccount(
        id: id ?? this.id,
        namaLengkap: namaLengkap ?? this.namaLengkap,
        namaDealer: namaDealer ?? this.namaDealer,
        email: email ?? this.email,
        createdAt: createdAt ?? this.createdAt,
      );
}
