import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/models/dealer_account.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';
import 'package:jual_beli_motor_bekas/providers/auth_provider.dart';
import 'package:jual_beli_motor_bekas/services/password_hasher.dart';

import 'helpers/fakes.dart';

void main() {
  const motorDasar = Motor(
    id: 1,
    brand: 'Honda',
    type: 'Vario 160',
    year: 2022,
    kilometers: 25000,
    condition: 'Baik',
    newPrice: 20000000,
    buyPrice: 12000000,
  );

  group('Motor.targetPrice', () {
    test('toMap/fromMap membawa target_price', () {
      final updated = motorDasar.copyWith(targetPrice: 15500000);
      final map = updated.toMap();
      expect(map['target_price'], 15500000);
      final restored = Motor.fromMap(map);
      expect(restored.targetPrice, 15500000);
    });

    test('data lama tanpa kolom target_price tetap terbaca (null)', () {
      final legacy = motorDasar.toMap()..remove('target_price');
      expect(Motor.fromMap(legacy).targetPrice, isNull);
    });

    test('copyWith mempertahankan target dan bisa menghapusnya', () {
      final withTarget = motorDasar.copyWith(targetPrice: 15000000);
      final renamed = withTarget.copyWith(status: 'Terjual');
      expect(renamed.targetPrice, 15000000);
      expect(renamed.status, 'Terjual');
      expect(withTarget.copyWith(clearTargetPrice: true).targetPrice, isNull);
    });
  });

  group('DealerAccount', () {
    test('inisial dari nama lengkap', () {
      const account = DealerAccount(
        id: 1,
        namaLengkap: 'Admin Garasi Utama',
        namaDealer: 'Garasi Utama',
        email: 'admin@garasi.id',
        createdAt: '',
      );
      expect(account.inisial, 'AU');
      expect(
        const DealerAccount(namaLengkap: 'raka', namaDealer: 'x', email: 'a@b.c', createdAt: '').inisial,
        'RA',
      );
    });
  });

  group('AuthProvider', () {
    late MemoryAuthStore store;
    late AuthProvider auth;

    setUp(() {
      store = MemoryAuthStore();
      auth = AuthProvider(store);
    });

    test('initialize tanpa sesi → guest', () async {
      await auth.initialize();
      expect(auth.status, AuthStatus.guest);
      expect(auth.account, isNull);
      expect(auth.isAuthenticated, isFalse);
    });

    test('register menyimpan hash bersalt, bukan kata sandi asli, lalu authenticated', () async {
      await auth.initialize();
      final err = await auth.register(
        namaLengkap: ' Raka Pratama ',
        namaDealer: ' Garasi Utama ',
        email: 'Admin@Garasi.ID ',
        password: 'rahasia123',
      );
      expect(err, isNull);
      expect(auth.status, AuthStatus.authenticated);
      expect(auth.account!.email, 'admin@garasi.id');
      expect(auth.account!.namaLengkap, 'Raka Pratama');
      expect(auth.account!.namaDealer, 'Garasi Utama');
      final storedHash = store.hashOf('admin@garasi.id')!;
      expect(storedHash, isNot(contains('rahasia123')));
      expect(storedHash, startsWith(r'pbkdf2_sha256$'));
      expect(PasswordHasher.verify('rahasia123', storedHash), isTrue);
      expect(await store.readSessionAccountId(), auth.account!.id);
    });

    test('register dengan email yang sudah terdaftar ditolak', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      await auth.logout();
      final err = await auth.register(
        namaLengkap: 'Orang Lain',
        namaDealer: 'Dealer Lain',
        email: 'ADMIN@garasi.id',
        password: 'sandibaru1',
      );
      expect(err, contains('sudah terdaftar'));
      expect(auth.status, AuthStatus.guest);
    });

    test('sesi tersimpan dipulihkan oleh provider baru', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      final second = AuthProvider(store);
      await second.initialize();
      expect(second.status, AuthStatus.authenticated);
      expect(second.account!.email, 'admin@garasi.id');
    });

    test('login menolak kata sandi salah dan menerima yang benar', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      await auth.logout();
      expect(auth.status, AuthStatus.guest);
      expect(await store.readSessionAccountId(), isNull);

      expect(
        await auth.login(email: 'admin@garasi.id', password: 'salah12345'),
        'Email atau kata sandi salah.',
      );
      expect(
        await auth.login(email: 'tidakada@garasi.id', password: 'rahasia123'),
        'Email atau kata sandi salah.',
      );
      expect(auth.status, AuthStatus.guest);

      expect(
        await auth.login(email: ' ADMIN@garasi.id ', password: 'rahasia123'),
        isNull,
      );
      expect(auth.status, AuthStatus.authenticated);
      expect(auth.account!.namaDealer, 'Garasi');
    });

    test('lupa kata sandi: verifikasi email lalu reset', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      await auth.logout();

      expect(await auth.verifyEmailForReset('lain@garasi.id'), contains('belum terdaftar'));
      expect(await auth.verifyEmailForReset('admin@garasi.id'), isNull);
      expect(await auth.resetPassword(email: 'admin@garasi.id', newPassword: 'sandibaru9'), isNull);

      expect(await auth.login(email: 'admin@garasi.id', password: 'rahasia123'), isNotNull);
      expect(await auth.login(email: 'admin@garasi.id', password: 'sandibaru9'), isNull);
      expect(auth.status, AuthStatus.authenticated);
    });

    test('ubah kata sandi wajib kata sandi saat ini', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      expect(
        await auth.changePassword(currentPassword: 'keliru1234', newPassword: 'sandibaru9'),
        'Kata sandi saat ini tidak sesuai.',
      );
      expect(store.passwordUpdates, 0);

      expect(
        await auth.changePassword(currentPassword: 'rahasia123', newPassword: 'sandibaru9'),
        isNull,
      );
      expect(store.passwordUpdates, 1);
      await auth.logout();
      expect(await auth.login(email: 'admin@garasi.id', password: 'rahasia123'), isNotNull);
      expect(await auth.login(email: 'admin@garasi.id', password: 'sandibaru9'), isNull);
    });

    test('updateProfile memperbarui nama admin & nama dealer', () async {
      await auth.initialize();
      await auth.register(
        namaLengkap: 'Raka',
        namaDealer: 'Garasi',
        email: 'admin@garasi.id',
        password: 'rahasia123',
      );
      expect(
        await auth.updateProfile(namaLengkap: ' Raka Pratama ', namaDealer: ' Garasi Utama '),
        isNull,
      );
      expect(auth.account!.namaLengkap, 'Raka Pratama');
      expect(auth.account!.namaDealer, 'Garasi Utama');
      expect((await store.findAccountByEmail('admin@garasi.id'))!.namaDealer, 'Garasi Utama');
    });
  });
}
