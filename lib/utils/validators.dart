/// Validator form yang dipakai ulang lintas layar.
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static bool isEmailValid(String email) => _emailPattern.hasMatch(email.trim());

  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  static String? email(String? value, {String label = 'Email kerja'}) {
    final empty = required(value, label);
    if (empty != null) return empty;
    if (!isEmailValid(value!)) return 'Format email belum benar. Contoh: admin@dealer.id';
    return null;
  }

  static String? password(String? value, {int minLength = 8, String label = 'Kata sandi'}) {
    if (value == null || value.isEmpty) return '$label wajib diisi.';
    if (value.length < minLength) return '$label minimal $minLength karakter.';
    return null;
  }

  static String? name(String? value, String label, {int minLength = 2}) {
    final empty = required(value, label);
    if (empty != null) return empty;
    if (value!.trim().length < minLength) return '$label minimal $minLength karakter.';
    return null;
  }

  static String? confirmPassword(String? value, String original, {String label = 'Konfirmasi kata sandi'}) {
    if (value == null || value.isEmpty) return '$label wajib diisi.';
    if (value != original) return 'Konfirmasi kata sandi belum sama.';
    return null;
  }

  /// Angka bulat non-negatif dari isian (tanpa pemisah ribuan).
  static String? nonNegativeInt(String? value, String label) {
    final empty = required(value, label);
    if (empty != null) return empty;
    final parsed = int.tryParse(value!.trim());
    if (parsed == null || parsed < 0) return '$label harus berupa angka bulat positif.';
    return null;
  }
}
