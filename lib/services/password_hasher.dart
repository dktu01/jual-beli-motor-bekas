import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Hash kata sandi lokal dengan PBKDF2-HMAC-SHA256 + salt acak.
///
/// Format tersimpan: `pbkdf2_sha256$<iterasi>$<saltBase64>$<hashBase64>`.
/// Kata sandi asli tidak pernah disimpan di database.
abstract final class PasswordHasher {
  static const String _scheme = 'pbkdf2_sha256';
  static const int defaultIterations = 10000;
  static const int _keyLength = 32;
  static const int _saltLength = 16;

  static String hash(String password, {int iterations = defaultIterations}) {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final derived = _pbkdf2(utf8.encode(password), salt, iterations);
    return '$_scheme\$$iterations\$${base64Encode(salt)}\$${base64Encode(derived)}';
  }

  static bool verify(String password, String encoded) {
    final parts = encoded.split(r'$');
    if (parts.length != 4 || parts[0] != _scheme) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 1) return false;
    try {
      final salt = base64Decode(parts[2]);
      final expected = base64Decode(parts[3]);
      final derived = _pbkdf2(utf8.encode(password), salt, iterations);
      return _constantTimeEquals(derived, expected);
    } on FormatException {
      return false;
    }
  }

  static List<int> _pbkdf2(List<int> password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, password);
    // Satu blok cukup karena panjang kunci = panjang output SHA-256 (32 byte).
    final input = Uint8List(salt.length + 4)
      ..setRange(0, salt.length, salt)
      ..[salt.length] = 0
      ..[salt.length + 1] = 0
      ..[salt.length + 2] = 0
      ..[salt.length + 3] = 1;
    var u = hmac.convert(input).bytes;
    final result = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result.length == _keyLength ? result : result.sublist(0, _keyLength);
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
