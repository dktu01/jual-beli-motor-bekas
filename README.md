# Dealer Motor Bekas — UAS Pemrograman Mobile

Aplikasi Flutter untuk dealer motor bekas: pencatatan data dan stok motor, taksiran harga, transaksi pembelian/penjualan, foto motor, dan laporan laba.

## Fitur
- CRUD data motor (merek, tipe, tahun, kilometer, kondisi, harga baru, harga beli).
- Kalkulasi taksiran harga otomatis berdasarkan aturan bisnis UAS.
- Penyimpanan lokal SQLite (`sqflite`), data tetap ada setelah aplikasi ditutup.
- Pencatatan stok/pembelian dan transaksi penjualan.
- Validasi harga jual minimum = harga beli + 10%.
- Laporan omzet, modal motor terjual, dan laba kotor.
- Pilih beberapa foto motor dari galeri.
- Provider untuk state management.
- 7 unit test aturan bisnis.

## Menjalankan
1. Instal Flutter stable dan pastikan `flutter doctor` tidak memiliki masalah untuk target perangkat.
2. Ekstrak ZIP, buka terminal pada folder `jual_beli_motor_bekas`.
3. Buat folder platform Android untuk proyek ini (karena ZIP berisi source aplikasi):
   ```bash
   flutter create . --platforms=android
   ```
4. Ambil dependency dan periksa proyek:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```

## Struktur
```text
lib/
  logic/       aturan bisnis dan kalkulasi
  models/      model Motor dan DealerTransaction
  providers/   state management Provider
  screens/     dashboard, stok, form, transaksi, laporan
  services/    SQLite
  widgets/     komponen tampilan reusable
test/
  valuation_test.dart
```

## Catatan implementasi
- Foto dipilih menggunakan `image_picker`; lokasi file disimpan pada kolom `photos` SQLite. Berkas foto tetap berada di penyimpanan perangkat asal.
- Transaksi pembelian otomatis dicatat saat motor baru ditambahkan ke stok.
- Transaksi penjualan mengubah status motor menjadi `Terjual`.
- Laba dihitung dari harga jual dikurangi harga beli motor.

## Konfigurasi Android
Untuk Android, `image_picker` biasanya bekerja tanpa konfigurasi tambahan. Pastikan perangkat/emulator memiliki akses galeri. Jika menargetkan iOS, ikuti konfigurasi permission `image_picker` pada dokumentasi paket.
