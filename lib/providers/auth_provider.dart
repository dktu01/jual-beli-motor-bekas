import 'package:flutter/foundation.dart';

import '../models/dealer_account.dart';
import '../services/auth_service.dart';
import '../services/password_hasher.dart';

enum AuthStatus { restoring, guest, authenticated }

/// Status autentikasi lokal aplikasi.
///
/// Siklus: [AuthStatus.restoring] saat sesi dibaca → [AuthStatus.guest] bila
/// belum masuk → [AuthStatus.authenticated] setelah login/daftar berhasil.
class AuthProvider extends ChangeNotifier {
  final AuthStore _store;
  AuthProvider(this._store);

  AuthStatus _status = AuthStatus.restoring;
  DealerAccount? _account;
  bool _busy = false;

  AuthStatus get status => _status;
  DealerAccount? get account => _account;
  bool get busy => _busy;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _account != null;

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  /// Pulihkan sesi tersimpan saat aplikasi dibuka.
  Future<void> initialize() async {
    try {
      final accountId = await _store.readSessionAccountId();
      if (accountId != null) {
        final account = await _store.findAccountById(accountId);
        if (account != null) {
          _account = account;
          _status = AuthStatus.authenticated;
          notifyListeners();
          return;
        }
        await _store.clearSession();
      }
    } catch (_) {
      // Sesi rusak / database belum bisa dibaca → perlakukan sebagai tamu.
    }
    _account = null;
    _status = AuthStatus.guest;
    notifyListeners();
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  /// Daftarkan akun dealer baru lalu langsung masuk. Mengembalikan pesan
  /// kesalahan, atau `null` bila berhasil.
  Future<String?> register({
    required String namaLengkap,
    required String namaDealer,
    required String email,
    required String password,
  }) async {
    if (_busy) return 'Proses sebelumnya masih berjalan.';
    _setBusy(true);
    try {
      final normalized = _normalizeEmail(email);
      final existing = await _store.findAccountByEmail(normalized);
      if (existing != null) {
        return 'Email sudah terdaftar. Gunakan email lain atau masuk.';
      }
      final now = DateTime.now().toIso8601String();
      final account = await _store.insertAccount(
        namaLengkap: namaLengkap,
        namaDealer: namaDealer,
        email: normalized,
        passwordHash: PasswordHasher.hash(password),
        createdAt: now,
      );
      await _store.writeSession(account.id!);
      _account = account;
      _status = AuthStatus.authenticated;
      return null;
    } catch (e) {
      return 'Gagal membuat akun dealer. Coba lagi.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Masuk dengan email & kata sandi. Mengembalikan pesan kesalahan atau `null`.
  Future<String?> login({required String email, required String password}) async {
    if (_busy) return 'Proses sebelumnya masih berjalan.';
    _setBusy(true);
    try {
      final account = await _store.findAccountByEmail(_normalizeEmail(email));
      if (account == null) return 'Email atau kata sandi salah.';
      final hash = await _store.readPasswordHash(account.id!);
      if (hash == null || !PasswordHasher.verify(password, hash)) {
        return 'Email atau kata sandi salah.';
      }
      await _store.writeSession(account.id!);
      _account = account;
      _status = AuthStatus.authenticated;
      return null;
    } catch (e) {
      return 'Tidak dapat membuka data akun. Coba lagi.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Langkah verifikasi email pada alur lupa kata sandi.
  /// Mengembalikan pesan kesalahan, atau `null` bila email terdaftar.
  Future<String?> verifyEmailForReset(String email) async {
    final account = await _store.findAccountByEmail(_normalizeEmail(email));
    if (account == null) return 'Email belum terdaftar sebagai akun dealer.';
    return null;
  }

  /// Ganti kata sandi setelah verifikasi email berhasil.
  Future<String?> resetPassword({required String email, required String newPassword}) async {
    if (_busy) return 'Proses sebelumnya masih berjalan.';
    _setBusy(true);
    try {
      final account = await _store.findAccountByEmail(_normalizeEmail(email));
      if (account == null) return 'Email belum terdaftar sebagai akun dealer.';
      await _store.updatePasswordHash(account.id!, PasswordHasher.hash(newPassword));
      return null;
    } catch (e) {
      return 'Gagal menyimpan kata sandi baru. Coba lagi.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Ubah kata sandi dari halaman pengaturan (wajib kata sandi saat ini).
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final account = _account;
    if (account == null) return 'Sesi tidak ditemukan. Silakan masuk kembali.';
    if (_busy) return 'Proses sebelumnya masih berjalan.';
    _setBusy(true);
    try {
      final hash = await _store.readPasswordHash(account.id!);
      if (hash == null || !PasswordHasher.verify(currentPassword, hash)) {
        return 'Kata sandi saat ini tidak sesuai.';
      }
      await _store.updatePasswordHash(account.id!, PasswordHasher.hash(newPassword));
      return null;
    } catch (e) {
      return 'Gagal mengubah kata sandi. Coba lagi.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Perbarui nama admin & nama dealer pada profil.
  Future<String?> updateProfile({required String namaLengkap, required String namaDealer}) async {
    final account = _account;
    if (account == null) return 'Sesi tidak ditemukan. Silakan masuk kembali.';
    if (_busy) return 'Proses sebelumnya masih berjalan.';
    _setBusy(true);
    try {
      final cleanName = namaLengkap.trim();
      final cleanDealer = namaDealer.trim();
      await _store.updateAccount(
        id: account.id!,
        namaLengkap: cleanName,
        namaDealer: cleanDealer,
      );
      _account = account.copyWith(namaLengkap: cleanName, namaDealer: cleanDealer);
      return null;
    } catch (e) {
      return 'Gagal memperbarui profil. Coba lagi.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Keluar dari akun & hapus sesi lokal.
  Future<void> logout() async {
    _setBusy(true);
    try {
      await _store.clearSession();
    } catch (_) {
      // Tetap paksa keluar walau penghapusan sesi gagal.
    } finally {
      _account = null;
      _status = AuthStatus.guest;
      _busy = false;
      notifyListeners();
    }
  }
}
