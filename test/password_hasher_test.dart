import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/services/password_hasher.dart';

void main() {
  group('PasswordHasher (PBKDF2-HMAC-SHA256)', () {
    test('hash lalu verify kata sandi yang sama berhasil', () {
      final encoded = PasswordHasher.hash('rahasia123', iterations: 40);
      expect(encoded.startsWith(r'pbkdf2_sha256$40$'), isTrue);
      expect(encoded.contains('rahasia123'), isFalse);
      expect(PasswordHasher.verify('rahasia123', encoded), isTrue);
    });

    test('kata sandi salah ditolak', () {
      final encoded = PasswordHasher.hash('rahasia123', iterations: 40);
      expect(PasswordHasher.verify('rahasia124', encoded), isFalse);
      expect(PasswordHasher.verify('', encoded), isFalse);
    });

    test('salt acak membuat hash berbeda untuk kata sandi sama', () {
      final first = PasswordHasher.hash('sandi-sama', iterations: 20);
      final second = PasswordHasher.hash('sandi-sama', iterations: 20);
      expect(first, isNot(second));
      expect(PasswordHasher.verify('sandi-sama', first), isTrue);
      expect(PasswordHasher.verify('sandi-sama', second), isTrue);
    });

    test('format tersimpan rusak ditolak tanpa exception', () {
      expect(PasswordHasher.verify('apa saja', 'bukan-hash'), isFalse);
      expect(PasswordHasher.verify('apa saja', r'md5$1$abc$def'), isFalse);
      expect(PasswordHasher.verify('apa saja', r'pbkdf2_sha256$0$abc$def'), isFalse);
      expect(PasswordHasher.verify('apa saja', r'pbkdf2_sha256$10$%%%$def'), isFalse);
    });

    test('hash default memakai 10.000 iterasi dan bisa diverifikasi', () {
      final encoded = PasswordHasher.hash('kata-sandi-uji');
      expect(encoded, startsWith(r'pbkdf2_sha256$10000$'));
      expect(PasswordHasher.verify('kata-sandi-uji', encoded), isTrue);
    });
  });
}
