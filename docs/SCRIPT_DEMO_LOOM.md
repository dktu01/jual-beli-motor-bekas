# Naskah Video Demo Loom — BIKELY (target 3–5 menit)

Rekam layar emulator/perangkat Android yang sudah terpasang **APK release** (`BIKELY.apk`) sambil merekam suara. Sebelum rekaman, siapkan:

- Aplikasi sudah login dengan data contoh (lihat README: 3 unit motor, 4 transaksi, 1 penjualan).
- Editor kode terbuka di `lib/logic/valuation.dart` dan terminal di folder proyek.
- Jendela Loom: **Screen + Camera** (opsional), resolusi 1080p, maksimal 5 menit.

---

## 0:00–0:25 — Pembukaan & identitas

> “Halo, saya **I Putu Hendrika Sastra Wiguna**, NIM **2401020093**. Ini demo aplikasi **BIKELY — Dealer Motor Bekas** untuk UAS Pemrograman Mobile. Aplikasi dibangun dengan Flutter dan Dart 3, memakai Provider untuk state management, sqflite untuk penyimpanan lokal, dan seluruh logika aturan bisnis dipisahkan dari UI. Repositori ada di `github.com/dktu01/jual-beli-motor-bekas`.”

Tampilkan sebentar layar **Login** (`docs/screenshots/01-login.png`), lalu masuk ke **Dasbor**.

## 0:25–1:05 — Dasbor & penyimpanan lokal

1. Tunjukkan **Dasbor**: nilai stok berjalan **Rp36 jt**, 2 unit tersedia, 1 unit terjual, laba terealisasi **Rp2,5 jt**, aktivitas terbaru 4 transaksi.
   - Jelaskan: “Nilai stok berjalan = jumlah harga beli unit berstatus `Tersedia`; laba = harga jual − harga beli.”
2. Buka tab **Stok**: tunjukkan pencarian/filter `Tersedia`/`Terjual`, kartu unit (Honda Vario menampilkan **target harga jual Rp17 jt**, Yamaha NMAX memakai harga beli).
3. Pilih Honda Vario → **Detail unit**: tunjukkan foto, spesifikasi, harga beli Rp15 jt, harga jual minimum, target harga jual, dan aksi Ubah/Hapus.
   - Sebut singkat: “Data tersimpan di SQLite `dealer_motor.db`; akun dan sesi di `dealer_auth.db` dengan kata sandi ter-hash PBKDF2-HMAC-SHA256.”

## 1:05–1:40 — CRUD + validasi form

1. Dari tab **Stok** tekan **Tambah unit** (atau aksi **Pembelian** di Dasbor).
2. Kosongkan lalu tekan Simpan → tunjukkan pesan validasi per field (merek, tipe, tahun, kilometer, kondisi, harga).
3. Isi cepat satu unit contoh (mis. Yamaha Mio 2020, 30.000 km, Baik, harga baru 18.000.000, harga beli 9.000.000) → tunjukkan **taksiran read-only** muncul di form, lalu **Simpan**.
   - Jelaskan: “Taksiran hanya informasi; harga beli diisi manual dan transaksi `Beli` tercatat otomatis.”
4. Tunjukkan unit baru di daftar Stok → buka **Ubah** → ganti satu nilai → Simpan → lalu **Hapus** dengan dialog konfirmasi.
   - “Ini membuktikan Create, Read, Update, Delete pada entitas utama `Motor`.”

## 1:40–2:15 — Estimasi harga read-only vs target harga jual manual

1. Buka **Lainnya → Estimasi harga → Hitung manual**. Isi contoh: harga baru 20.000.000, tahun 2022, km 47.500, kondisi Sedang → tekan Hitung.
   - Tunjukkan hasil + **Rincian perhitungan**: penyusutan 10%/tahun (maks 70%), km wajar = umur × 10.000, penalti Rp100.000 per 1.000 km berlebih, faktor kondisi Baik/Sedang/Buruk, pembulatan Rp50.000.
   - Tekankan: “Kalkulator ini **tidak menyimpan data** dan tidak mengisi harga beli/jual/target secara otomatis.”
2. Kembali ke Detail Honda Vario → **Atur/Ubah target harga jual**:
   - Masukkan angka di bawah minimum (mis. 16.000.000) → tunjukkan pesan error: *“Target harga jual minimal Rp16.500.001 (110% harga beli dealer).”*
   - Ubah ke **17.000.000** → Simpan → kartu menampilkan `Target ditetapkan: Rp17.000.000`.

## 2:15–2:50 — Penjualan, riwayat & laporan laba

1. Dari Detail Honda Vario tekan **Jual unit** → harga jual terisi dari target (boleh diubah), ringkasan **laba kotor & margin** tampil langsung.
   - Kosongkan harga → muncul *“Harga jual minimal …”*; isi 17.000.000, isi **Nama pembeli** (mis. “Sari Dewi”) → **Simpan penjualan** → status unit menjadi `Terjual`.
2. Buka **Transaksi**: tunjukkan ringkasan total, pencarian, filter jenis, pengelompokan per bulan, dan detail transaksi (petugas, nama pembeli, laba).
3. Buka **Lainnya → Laporan laba**: ganti periode **Bulan ini / 3 bulan terakhir / Tahun ini / Semua waktu**, tunjukkan grafik batang 6 bulan dan rincian penjualan.
   - Sebut: “Semua angka laporan dihitung fungsi murni `buildProfitReport` di `lib/logic/dealer_metrics.dart`, bukan di widget.”

## 2:50–3:30 — Tampilan kosong, memuat, error + arsitektur

1. (Opsional cepat) Tunjukkan kode `lib/widgets/state_views.dart`: `EmptyState`, `LoadingState`, `ErrorState`; dipakai di Dasbor, Stok, Transaksi, Laporan, Detail, Penjualan, Profil.
2. Tunjukkan struktur folder `lib/`: `models/`, `logic/`, `services/`, `providers/`, `screens/`, `widgets/`, `theme/`, `utils/`.
   - “Aturan bisnis murni ada di `lib/logic/valuation.dart` tanpa import Flutter; Provider memisahkan state dari layar.”

## 3:30–4:30 — Demonstrasi mengubah satu aturan bisnis + unit test (antisipasi tanya jawab dosen)

Layar dibagi: editor + terminal.

1. Buka `lib/logic/valuation.dart`, tunjukkan baris 30:
   ```dart
   return (buyPrice * 1.10).ceil();
   ```
   > “Misal dosen meminta margin minimum harga jual diubah dari 10% menjadi 15%, cukup ubah satu konstanta ini menjadi `1.15`.”
2. Ubah `1.10` → `1.15`, simpan.
3. Jalankan:
   ```bash
   flutter test test/valuation_test.dart
   ```
   - Tunjukkan test **“harga jual tepat pada batas minimum diterima”** gagal karena `11.000.000` sekarang di bawah minimum `11.500.000`.
   - (Bila menjalankan `flutter test` penuh, `sale_screen_test` juga gagal pada pesan minimal.)
4. Perbarui ekspektasi di test (mis. `salePrice: 11500000` / pesan minimal), jalankan ulang → **semua lulus**.
   - “Artinya aturan bisnis terisolasi di `Valuation`, mudah diuji dan diubah; UI memanggil `Valuation.minimumSalePrice`, jadi validasi form ikut berubah otomatis.”
5. **Kembalikan** perubahan `1.15` → `1.10` dan ekspektasi test ke semula, lalu jalankan `flutter test test/valuation_test.dart` → hijau kembali.
   - Catatan: format rincian Estimasi (`lib/logic/estimation_breakdown.dart`) sengaja menyalin konstanta untuk penjelasan tampilan; jika aturan benar-benar diubah permanen, sesuaikan juga label/konstanta di sana (bukan bagian demo ubah-cepat).

## 4:30–4:50 — Penutup

> “Semua fitur wajib UAS sudah didemonstrasikan: lebih dari 4 layar saling terhubung, model `fromMap`/`toMap`, sqflite, CRUD dengan validasi, Provider, logika terpisah, tampilan kosong/memuat/error, dan 62 pengujian lulus. Kode, APK, screenshot, dan README ada di repositori GitHub. Terima kasih.”

---

## Daftar fitur wajib yang tampil di video

| Ketentuan | Ditunjukkan pada |
|---|---|
| Flutter stable + Dart 3 | Pembukaan + `flutter test` |
| ≥4 layar saling terhubung (Navigator) | Login → Dasbor → Stok → Detail → Penjualan → Transaksi → Laporan |
| Model data `fromMap`/`toMap` | Narasi Dasbor/Stok + kode `lib/models/motor.dart` (opsional ditampilkan) |
| Penyimpanan lokal persisten | Data tetap ada setelah login ulang di `dealer_motor.db` |
| CRUD entitas utama | Tambah unit → Ubah → Hapus di tab Stok |
| Validasi form + pesan error | Form unit, dialog target harga, form penjualan |
| State management Provider | `DealerProvider`, `AuthProvider`, `MultiProvider` |
| Logika dipisah dari UI | Struktur `lib/` + `Valuation`, `buildProfitReport` |
| Aturan bisnis tanpa widget + ≥5 unit test | `test/valuation_test.dart` (7 test), total 62 pengujian |
| Tampilan kosong, memuat, error | `state_views.dart` + guard di layar data |
| `flutter analyze` bersih | Sebutkan & tunjukkan hasil “No issues found!” (opsional) |

## Antisipasi tanya jawab singkat

- **Kenapa lupa kata sandi bisa reset tanpa email?** Aplikasi tanpa backend; reset adalah simulasi lokal yang memverifikasi email terdaftar di perangkat, lalu mengganti hash sandi.
- **Kenapa target harga terpisah dari estimasi?** Estimasi bersifat read-only (kalkulator); target harga adalah keputusan manual dealer dan disimpan di kolom `target_price` (nullable).
- **Kenapa `targetPrice` nullable?** Unit lama dan unit baru boleh belum punya target; kartu memakai `targetPrice ?? buyPrice`.
- **Di mana validasi akhir penjualan?** `DealerProvider.sellMotor` memanggil `Valuation.isSaleAllowed`; form hanya validasi awal.
- **Bagaimana migrasi database?** `dealer_motor.db` naik dari versi 1 ke 2 dengan `ALTER TABLE motors ADD COLUMN target_price INTEGER` (aditif, data lama aman).
- **Jika harga beli unit terjual diubah?** Laporan laba dihitung read-only dari harga beli saat ini (perilaku dipertahankan sesuai spesifikasi).
- **Mengapa ada dua file logic baru?** `dealer_metrics.dart` dan `estimation_breakdown.dart` memisahkan perhitungan tampilan dari widget; nilai estimasi akhir tetap dari `Valuation.estimate`.
