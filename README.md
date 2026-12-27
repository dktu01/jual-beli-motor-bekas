<p align="center">
  <img src="assets/icons/bikely_logo.svg" width="96" alt="Logo BIKELY" />
</p>

# BIKELY (`jual_beli_motor_bekas`)

Aplikasi Flutter Android untuk dealer motor bekas: autentikasi admin lokal, pengelolaan stok unit, kalkulator estimasi harga (read-only), penetapan target harga jual manual, pencatatan pembelian & penjualan, riwayat transaksi, serta laporan laba.

Seluruh data tersimpan lokal di perangkat (SQLite). Tidak ada backend.

## Identitas

| Item | Keterangan |
| :--- | :--- |
| **Nama** | I Putu Hendrika Sastra Wiguna |
| **NIM** | 2401020093 |
| **Mata kuliah** | Pemrograman Mobile — UAS |
| **Judul aplikasi** | BIKELY — Dealer Motor Bekas |
| **Repository GitHub** | <https://github.com/dktu01/jual-beli-motor-bekas> |
| **APK release** | `build/app/outputs/flutter-apk/app-release.apk` (49,7 MB) · SHA-256 `FA322585926BDA6973AFEC89A9F1D4D2DB65ECAC5D2249095041A08D4CB14296` |
| **Video demo Loom** | [Demo Aplikasi BIKELY (4:52)](https://www.loom.com/share/1f2a633d624541368914b29b5d0adc8d) |

## Fitur

### Akun & autentikasi (lokal)
- Registrasi akun dealer: nama lengkap admin, nama dealer, email kerja, kata sandi, konfirmasi.
- Masuk, keluar, lupa kata sandi (verifikasi email terdaftar → reset kata sandi di perangkat).
- Ubah profil (nama lengkap & nama dealer) dan ubah kata sandi (wajib kata sandi saat ini).
- Sesi tersimpan otomatis sehingga akun tetap masuk setelah aplikasi ditutup.
- Kata sandi disimpan sebagai hash bersalt **PBKDF2-HMAC-SHA256** (10.000 iterasi, salt acak 16 byte) di database terpisah `dealer_auth.db`. Data stok & transaksi (`dealer_motor.db`) tidak tersentuh.
- Lupa kata sandi adalah **simulasi lokal** karena aplikasi tidak memakai backend/email server: reset hanya berlaku untuk email yang terdaftar di perangkat tersebut.

### Stok & unit
- Dasbor: nilai stok berjalan (Σ harga beli unit `Tersedia`), jumlah unit tersedia/terjual, laba terealisasi, aksi cepat, dan aktivitas terbaru.
- Daftar stok: pencarian, urutan (terbaru/termurah/termahal/tahun), filter chip `Semua`/`Tersedia`/`Terjual`, kartu/tile dengan foto.
- Form pembelian baru / ubah unit: merek, tipe/model, tahun (1980–tahun berjalan), kilometer, kondisi, harga baru, harga beli dealer, dan foto galeri. Transaksi `Beli` otomatis tercatat saat unit baru disimpan. Ada konfirmasi simpan dan perlindungan draf bila keluar sebelum menyimpan.
- Detail unit: galeri foto, spesifikasi, harga beli, harga jual minimum, target harga jual, aksi jual, estimasi, ubah, hapus (dengan konfirmasi).

### Estimasi harga vs target harga jual (terpisah)
- **Estimasi harga** (`Estimasi harga`): kalkulator read-only. Bisa memakai parameter manual atau mengisi parameter dari unit stok terpilih. Tidak menulis apa pun ke database dan tidak pernah mengisi harga beli, harga jual, maupun target secara otomatis. Jika input belum lengkap, tampil panduan “Hasil estimasi belum tersedia”.
- **Target harga jual**: ditetapkan manual lewat aksi terpisah (`Atur/Ubah target harga jual` di Detail Unit atau layar Estimasi). Nilai minimal = harga jual minimum (110% harga beli). Target disimpan di kolom `target_price` (nullable).
- Kartu stok menampilkan target harga jual bila sudah ditetapkan; selain itu memakai harga beli. Form penjualan boleh terisi dari target harga jual yang sudah ditetapkan, dan tetap bisa diubah.
- Dialog target juga bisa menghapus target (kartu kembali memakai harga beli).

### Penjualan & transaksi
- Layar `Penjualan baru`: hanya unit berstatus `Tersedia`, harga jual minimal 110% harga beli dealer (validasi akhir tetap di `DealerProvider.sellMotor`), nama pembeli opsional disimpan sebagai catatan transaksi, ringkasan laba kotor & margin langsung.
- Riwayat transaksi: ringkasan total penjualan/pembelian/laba, pencarian, filter jenis, dikelompokkan per bulan.
- Detail transaksi: informasi transaksi (unit, tanggal, petugas dari akun yang masuk, catatan/pembeli), ringkasan laba untuk penjualan atau ringkasan pembelian untuk stok masuk.

### Laporan laba
- Periode: `Bulan ini`, `3 bulan terakhir`, `Tahun ini`, `Semua waktu`.
- Laba kotor = omzet penjualan − modal (harga beli unit saat ini); KPI jumlah unit terjual, transaksi pembelian, margin rata-rata.
- Grafik batang laba 6 bulan terakhir dan rincian transaksi penjualan pada periode terpilih. Semua perhitungan read-only dan dihitung oleh `buildProfitReport()` di `lib/logic/dealer_metrics.dart` (bukan di widget).
- Menampilkan `LoadingState` saat data awal dimuat dan `ErrorState` + tombol coba lagi bila pemuatan gagal.

### Tampilan & navigasi
- Tema gelap otomatis (latar `#0B0D10`, permukaan `#14171C`, aksen oranye `#FF6A00`), font Barlow / Barlow Condensed yang dibundel di `assets/fonts/`.
- Responsif: layar sempit memakai `NavigationBar` bawah (Dasbor, Stok, Transaksi, Lainnya); layar ≥ 600dp memakai sidebar (rail ringkas, sidebar penuh ≥ 840dp). Konten multi-kolom di layar lebar.
- Halaman `Lainnya`: ringkasan akun dan pintu masuk Laporan laba, Estimasi harga, Profil admin, Pengaturan, serta Keluar.
- Semua file UI memakai `package:material_ui/material_ui.dart` (Material 3).
- Lokalisasi Indonesia untuk komponen bawaan Material (`locale: id`, mis. tooltip "Kembali" dan tombol "Batal").
- Branding Android: nama launcher `BIKELY`, ikon adaptif (tanda `//` oranye) beserta ikon legacy, serta splash screen gelap `#0B0D10` termasuk Android 12+.

## Screenshot Aplikasi

Semua screenshot diambil dari **APK release** yang berjalan di emulator Android `Medium_Phone_API_37.0` (1080×2400) dengan data contoh. Berkas tersimpan di [`screenshots/`](screenshots).

### A. Halaman Utama

| 1. Halaman Login | 2. Dasbor |
| :---: | :---: |
| ![Halaman Login](screenshots/01-login.png) | ![Dasbor](screenshots/02-dasbor.png) |
| Form **Masuk ke ruang kerja dealer** dengan input email kerja, kata sandi (toggle *lihat*), tautan **Lupa kata sandi?**, tombol **Masuk**, dan tautan **Daftar dealer** untuk membuat akun baru. | Halaman **Ringkasan Hari Ini** menampilkan kartu **Nilai Stok Berjalan** (`Rp36 jt` dari 2 unit tersedia), KPI unit tersedia/terjual/laba terealisasi (`Rp2,5 jt`), aksi cepat **Pembelian**, **Penjualan**, **Estimasi**, serta aktivitas terbaru. |

### B. Bukti Fitur Wajib

| 3. Stok Unit | 4. Detail Unit & Target Harga |
| :---: | :---: |
| ![Stok Unit](screenshots/03-stok-unit.png) | ![Detail Unit & Target Harga](screenshots/04-detail-unit-target.png) |
| Halaman **Inventaris** dengan tombol **+ Tambah unit**, pencarian, pengurutan, filter **Semua/Tersedia/Terjual**, dan kartu unit: Suzuki Satria F150 (`Terjual`), Yamaha NMAX dan Honda Vario 160 (`Tersedia`). | Halaman **Detail unit** Honda Vario 160 dengan status `Tersedia`, kondisi `Baik`, badge `Target ditetapkan`, spesifikasi, harga beli dealer `Rp15.000.000`, harga jual minimum `Rp16.500.001`, target harga jual `Rp17.000.000`, serta aksi ubah target. |

| 5. Validasi Target Harga | 6. Estimasi Harga |
| :---: | :---: |
| ![Validasi Target Harga](screenshots/05-validasi-target-harga.png) | ![Estimasi Harga](screenshots/06-estimasi-harga.png) |
| Dialog **Atur target harga jual** menolak input `Rp16.000.000` dengan pesan `Target harga jual minimal Rp16.500.001 (110% harga beli dealer).` dan menjelaskan bahwa target diisi manual, bukan dari estimasi. | Halaman **Estimasi harga** menampilkan perkiraan `Rp12.000.000` untuk motor baru `Rp20.000.000`, umur 4 tahun (2022), 25.000 km, kondisi Baik — lengkap dengan rincian penyusutan 40%, kilometer wajar, penalti, penyesuaian kondisi, dan pembulatan. Bersifat read-only. |

| 7. Penjualan Baru | 8. Riwayat Transaksi |
| :---: | :---: |
| ![Penjualan Baru](screenshots/07-penjualan-baru.png) | ![Riwayat Transaksi](screenshots/08-riwayat-transaksi.png) |
| Form **Penjualan baru** untuk Honda Vario 160: harga beli `Rp15.000.000`, target `Rp17.000.000`, harga jual minimum `Rp16.500.001`; harga jual terisi dari target dan tetap boleh diubah; nama pembeli opsional disimpan sebagai catatan. | Halaman **Transaksi** dengan ringkasan total penjualan `Rp16 jt`, total pembelian `Rp49,5 jt`, laba terealisasi `Rp2,5 jt`, pencarian, filter jenis, dan daftar transaksi dikelompokkan per bulan. |

| 10. Pembelian Baru (Tambah Unit) | 11. Ubah Unit |
| :---: | :---: |
| ![Pembelian Baru](screenshots/10-pembelian-baru.png) | ![Ubah Unit](screenshots/11-ubah-unit.png) |
| Form **Pembelian baru** dengan data contoh Suzuki Aerox 155 (2023, 12.000 km, kondisi Baik, harga baru `Rp28.000.000`). Saat **Simpan pembelian** ditekan, unit baru berstatus `Tersedia` dan transaksi `Beli` tercatat otomatis; tersedia pula taksiran harga read-only, pilihan foto galeri, dan perlindungan draf. | Form **Ubah unit** untuk Honda Vario 160 yang sudah terisi data sebelumnya: merek Honda, tipe Vario 160, tahun 2022, 25.000 km, kondisi Baik, dan harga baru `Rp20.000.000`. |

| 12. Ubah Unit — Harga & Taksiran | 13. Hapus Unit (Konfirmasi) |
| :---: | :---: |
| ![Ubah Unit — Harga & Taksiran](screenshots/12-ubah-unit-harga.png) | ![Hapus Unit](screenshots/13-hapus-unit.png) |
| Bagian harga form **Ubah unit**: harga beli dealer `Rp15.000.000`, taksiran harga pasar read-only `Rp12.000.000` (tidak mengisi harga beli maupun target), pilihan foto, dan tombol **Simpan perubahan**. | Dialog konfirmasi **Hapus unit Honda Vario 160?** — unit akan dihapus dari stok, tindakan tidak dapat dibatalkan, dan tombol **Batal** tersedia. |

### C. Laporan & Fitur Tambahan

| 9. Laporan Laba | Keterangan |
| :---: | :--- |
| ![Laporan Laba](screenshots/09-laporan-laba.png) | Halaman **Laporan laba dealer** periode **Bulan ini** — laba kotor `Rp2,5 jt` dari omzet `Rp16 jt` dan modal `Rp13,5 jt` (margin `15,6%`), KPI unit terjual, transaksi pembelian, margin rata-rata, serta grafik tren laba 6 bulan terakhir. |

| 14. Form Estimasi Harga | Keterangan |
| :---: | :--- |
| ![Form Estimasi Harga](screenshots/14-estimasi-form.png) | Bagian input **Estimasi harga unit** (read-only): pilih unit stok (opsional) atau hitung manual, isi harga baru, tahun (1980–2026), kilometer, dan kondisi. Sebelum parameter lengkap, tampil state **Hasil estimasi belum tersedia**. |

| 15. Halaman Lainnya | Keterangan |
| :---: | :--- |
| ![Halaman Lainnya](screenshots/15-lainnya.png) | Halaman **Lainnya** berisi ringkasan akun dealer (Admin BIKELY · BIKELY Motor) serta pintu masuk **Laporan laba**, **Estimasi harga**, **Profil admin**, **Pengaturan**, dan tombol **Keluar dari BIKELY**. |

## Cara Menjalankan

Prasyarat: Flutter stable (proyek ini diuji dengan Flutter 3.50.3 / Dart 3.14.3) dan Android SDK/perangkat atau emulator. Proyek hanya menargetkan Android.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Build APK release:

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Catatan build:
- Folder `android/` sudah tersedia di repo (tidak perlu `flutter create` lagi).
- Build release saat ini memakai debug signing key bawaan template `android/app/build.gradle.kts` (cukup untuk UAS; ganti dengan keystore sendiri bila ingin distribusi resmi).
- APK release final: ukuran 52.114.302 byte (49,7 MB), SHA-256 `FA322585926BDA6973AFEC89A9F1D4D2DB65ECAC5D2249095041A08D4CB14296`. Salinan untuk pengumpulan juga disimpan sebagai `BIKELY.apk` di folder Downloads.

## Struktur Kode

```text
lib/
  main.dart                 MultiProvider (DealerProvider, AuthProvider) + MaterialApp tema gelap
  app/
    app_routes.dart         rute terpusat (Navigator.push)
    app_shell.dart          cangkang responsif: NavigationBar / sidebar
    auth_gate.dart          gerbang deklaratif restoring / guest / authenticated
  logic/
    valuation.dart          aturan bisnis UAS (tidak diubah, tanpa widget)
    dealer_metrics.dart     metrik read-only: nilai stok, laba/margin, laporan per periode
    estimation_breakdown.dart rincian langkah estimasi untuk tampilan (nilai akhir dari Valuation.estimate)
  models/
    motor.dart              + targetPrice (kolom target_price)
    dealer_transaction.dart tidak diubah
    dealer_account.dart     akun dealer lokal
  providers/
    dealer_provider.dart    state stok & transaksi (sellMotor + parameter note opsional)
    auth_provider.dart      state autentikasi
  services/
    database_service.dart   SQLite dealer_motor.db (versi 2, migrasi aditif target_price)
    auth_service.dart       AuthStore + SQLite dealer_auth.db
    password_hasher.dart    PBKDF2-HMAC-SHA256 bersalt
  screens/
    auth/                   login, register, lupa kata sandi
    home_screen.dart        Dasbor
    motor_list_screen.dart  Stok
    transactions_screen.dart
    more_screen.dart        Lainnya
    motor_form_screen.dart  Pembelian baru / ubah unit
    motor_detail_screen.dart
    sale_screen.dart        Penjualan baru
    estimation_screen.dart  Estimasi harga (read-only) + panel target terpisah
    transaction_detail_screen.dart
    reports_screen.dart     Laporan laba
    profile_screen.dart
    settings_screen.dart
  theme/                    warna, spacing, radius, tipografi, AppTheme.dark
  utils/                    formatters, validators
  widgets/                  komponen UI reusable (kartu, tombol, dialog, grafik, state views, dll.)
assets/fonts/               Barlow & Barlow Condensed
assets/icons/
  bikely_logo.svg           logo tanda // oranye BIKELY untuk README
screenshots/                15 screenshot dari APK release
test/                       unit test & widget test (62 pengujian)
```

Pemetaan folder terhadap kebutuhan UAS: `models` → `lib/models/`; `services/logic` → `lib/services/` + `lib/logic/` (+ `lib/providers/` untuk state); `screens` → `lib/screens/`; `widgets` → `lib/widgets/`.

## Rumus Perhitungan & Aturan Bisnis

Implementasi aturan bisnis berada di `lib/logic/valuation.dart` dan **tidak diubah** dari spesifikasi UAS (sama dengan commit awal):

- **Penyusutan** = 10% per tahun, maksimal 70% (`min(age × 0,10, 0,70)`).
- **Kilometer wajar** = umur × 10.000 km.
- **Kelebihan kilometer** = `max(0, km − kilometer wajar)`; pengurang = `(kelebihanKm ~/ 1000) × Rp100.000`.
- **Penyesuaian kondisi**: `Baik` 0%, `Sedang` −5%, `Buruk` −15%.
- **Hasil tidak pernah negatif** dan dibulatkan ke kelipatan Rp50.000 terdekat (`(hasil / 50000).round() * 50000`).
- **Harga jual minimum** = `(hargaBeli * 1.10).ceil()` (110% harga beli dealer, dibulatkan ke atas).
- **Target harga jual** ditetapkan manual dan minimal sama dengan harga jual minimum; estimasi tidak pernah mengisi target secara otomatis.
- **Laba kotor** = harga jual − harga beli unit.
- **Nilai stok berjalan** = Σ harga beli unit berstatus `Tersedia`.
- **Margin** = laba kotor ÷ omzet penjualan × 100% (`0` bila omzet nol).
- **Laporan laba per periode**: omzet = Σ harga jual transaksi `Jual` pada periode; modal = Σ harga beli unit saat ini; laba kotor = omzet − modal; margin rata-rata = laba kotor ÷ omzet × 100%.

Contoh uji (sesuai data pada screenshot):
- **Estimasi** Honda Vario 160: harga baru `Rp20.000.000`, umur 4 tahun (2022), `25.000 km`, kondisi `Baik` → penyusutan 40% → nilai setelah penyusutan `Rp12.000.000`; kilometer wajar 40.000 km sehingga kelebihan 0 km dan penalti `Rp0`; kondisi Baik 0% → dibulatkan ke Rp50.000 terdekat = **`Rp12.000.000`**.
- **Harga jual & target** Vario 160: harga beli dealer `Rp15.000.000` → harga jual minimum `(15.000.000 × 1,10).ceil()` = **`Rp16.500.001`**; input target `Rp16.000.000` ditolak; target manual `Rp17.000.000` diterima.
- **Laba penjualan** Suzuki Satria F150: terjual `Rp16.000.000` dengan harga beli `Rp13.500.000` → laba kotor **`Rp2.500.000`**, margin `2.500.000 ÷ 16.000.000 × 100%` = **`15,6%`**.

Catatan perilaku yang dipertahankan:
- Transaksi pembelian tercatat otomatis saat unit baru disimpan (sebesar harga beli).
- Penjualan mengubah status unit menjadi `Terjual`; validasi dan pesan kesalahan tetap berasal dari `DealerProvider.sellMotor`.
- Laba dan laporan memakai harga beli unit saat ini, sehingga mengubah harga beli unit terjual memengaruhi laporan secara retroaktif.
- Menghapus unit ikut menghapus transaksi unit tersebut.

Penempatan logika lain (read-only, tanpa mengubah aturan di atas):
- `lib/logic/estimation_breakdown.dart` — menyusun langkah/rincian perhitungan untuk ditampilkan di layar Estimasi. **Nilai akhir selalu diambil dari `Valuation.estimate`**; konstanta langkah di kelas ini hanya untuk penjelasan dan mengikuti aturan yang sama. Jika aturan di `valuation.dart` diubah (mis. saat tanya jawab dosen), konstanta penjelasan ini dan teks label yang menyebut angka aturan ikut disesuaikan.
- `lib/logic/dealer_metrics.dart` — fungsi murni untuk metrik read-only: nilai stok berjalan, hitung unit per status, laba kotor & margin satu penjualan, serta rekap laporan per periode (`buildProfitReport`). Tidak mengandung aturan bisnis UAS baru; semuanya diturunkan dari data stok/transaksi.

## Pengujian

```bash
flutter test
# 00:18 +62: All tests passed!
```

Total **62 pengujian lulus** (53 unit test + 9 widget test):

- `test/valuation_test.dart` — **7 unit test** aturan bisnis dari spesifikasi UAS (tidak diubah): usia 3 tahun, kelebihan km, kondisi sedang, batas penyusutan 70%, penolakan harga di bawah minimum, penerimaan harga tepat di batas minimum, pembulatan Rp50.000.
- `test/dealer_metrics_test.dart` — **13 unit test**: nilai stok berjalan, hitung unit per status, laba kotor & margin, laporan laba tiap periode (`Bulan ini`, `3 bulan terakhir`, `Tahun ini`, `Semua waktu`), batas periode, tren 6 bulan, data kosong, unit hilang.
- `test/estimation_breakdown_test.dart` — **6 unit test**: rincian langkah estimasi (penyusutan, kilometer wajar, penalti kelebihan km, kondisi Baik/Sedang/Buruk, batas 70%, nilai tidak negatif) dan kesamaan nilai akhir dengan `Valuation.estimate`.
- `test/formatters_test.dart` — **10 unit test**: format rupiah (penuh & ringkas), persen, tanggal/bulan Indonesia, validasi angka.
- `test/models_auth_test.dart` — **12 unit test**: model `Motor.targetPrice` & `DealerAccount`, alur `AuthProvider` (register, login, sesi, lupa sandi, ubah sandi, ubah profil) dengan penyimpanan in-memory.
- `test/password_hasher_test.dart` — **5 unit test**: hash & verifikasi PBKDF2-HMAC-SHA256, salt acak, format hash rusak.
- `test/estimation_target_test.dart` — widget test Estimasi harga (read-only) dan dialog target harga jual (validasi minimum, hapus target).
- `test/sale_screen_test.dart` — widget test Penjualan baru: prefill dari target, tolak harga di bawah minimum, nama pembeli tersimpan di catatan, status unit menjadi `Terjual`, harga kosong bila tanpa target.
- `test/motor_form_test.dart` — widget test form pembelian/ubah unit: taksiran read-only lalu simpan (unit `Tersedia` + transaksi `Beli` otomatis), ubah unit terjual mempertahankan status & target tanpa transaksi baru, konfirmasi buang draf.
- `test/widget_test.dart` — widget test `AuthGate` (tampilan tamu, validasi form login kosong) dan `DealerApp` (tema gelap & lokalisasi Indonesia).
- `test/helpers/fakes.dart` — penyimpanan in-memory untuk pengujian (`MemoryAuthStore`, `FakeDealerDatabase`).

File terlindungi yang **tidak diubah** (diff kosong terhadap commit awal): `lib/logic/valuation.dart`, `test/valuation_test.dart`, `lib/models/dealer_transaction.dart`.

## Kepatuhan terhadap Ketentuan UAS

| No | Ketentuan | Implementasi / bukti |
| :--- | :--- | :--- |
| 1 | Flutter stable terbaru + Dart 3 | Flutter 3.50.3 / Dart 3.14.3; `environment: sdk: ">=3.3.0 <4.0.0"` di `pubspec.yaml` |
| 2 | Minimal 4 layar saling terhubung (Navigator/`go_router`) | 15 layar: login, register, lupa kata sandi, Dasbor, Stok, Transaksi, Lainnya, Pembelian/Ubah unit, Detail unit, Penjualan, Estimasi, Detail transaksi, Laporan laba, Profil, Pengaturan; navigasi terpusat di `lib/app/app_routes.dart` + tab di `AppShell` |
| 3 | Model data utama memiliki `fromMap` / `toMap` | `Motor`, `DealerTransaction`, `DealerAccount` — dipakai langsung oleh `DatabaseService` / `AuthService` (SQLite) |
| 4 | Penyimpanan lokal persisten | `sqflite`: `dealer_motor.db` (versi 2: `motors`, `transactions`; migrasi aditif `target_price`) dan `dealer_auth.db` (versi 1: `accounts`, `session`) |
| 5 | CRUD entitas utama | `Motor`: **Create** lewat form Pembelian baru, **Read** lewat Stok/Detail/Dasbor, **Update** lewat Ubah unit/target harga, **Delete** lewat tombol hapus + dialog konfirmasi. Transaksi pembelian/penjualan tercatat otomatis |
| 6 | Setiap form memiliki validasi + pesan error jelas | Validator bersama `lib/utils/validators.dart` (`Validators`) dipakai di login, register, lupa sandi, form pembelian/ubah unit, penjualan, dialog target harga, ubah profil, ubah kata sandi. Contoh pesan: “Harga jual minimal Rp16.500.001.”, “Target harga jual minimal … (110% harga beli dealer).”, “Konfirmasi kata sandi belum sama.” Kalkulator estimasi menampilkan panduan “Hasil estimasi belum tersedia” bila parameter belum valid |
| 7 | State management Provider/Riverpod/Bloc | **Provider** (`provider: ^6.1.5`): `DealerProvider` (stok, transaksi, loading, error, totalProfit, sellMotor) dan `AuthProvider` (status, akun, sesi), dipasang lewat `MultiProvider` di `main.dart` |
| 8 | Logika dipisah dari UI; minimal folder `models`, `services`/`logic`, `screens`, `widgets` | `lib/models/`, `lib/logic/`, `lib/services/`, `lib/providers/`, `lib/screens/`, `lib/widgets/`, `lib/theme/`, `lib/utils/`, `lib/app/`; widget layar tidak mengandung rumus aturan bisnis (memakai `Valuation`, `EstimationBreakdown`, `buildProfitReport`, `saleProfit`, `marginPercent`, `stockValueOf`) |
| 9 | Aturan bisnis sebagai fungsi/kelas Dart biasa tanpa widget + minimal 5 unit test di `test/` | `Valuation` di `lib/logic/valuation.dart` (murni Dart, tanpa import Flutter). Unit test: `test/valuation_test.dart` (7 test, tidak diubah), `test/dealer_metrics_test.dart` (13), `test/estimation_breakdown_test.dart` (6), ditambah test unit lain — total **62 pengujian lulus** (53 unit test + 9 widget test) |
| 10 | Tampilan kosong, memuat, dan error | `EmptyState`, `LoadingState`, `ErrorState` (dengan tombol “Coba lagi”) di `lib/widgets/state_views.dart`; dipakai di Dasbor, Stok, Transaksi, Laporan, Detail unit, Detail transaksi, Penjualan baru, Profil, dan `AuthGate` (splash memuat sesi). Error muat ulang ditampilkan dengan `InfoBanner` |
| 11 | `flutter analyze` tanpa error | Hasil verifikasi terakhir: **No issues found!** |

## Database & Migrasi

- `dealer_motor.db` versi 2: tabel `motors` (ditambah kolom nullable `target_price`), tabel `transactions`. Database versi 1 yang sudah ada otomatis dimigrasikan dengan `ALTER TABLE motors ADD COLUMN target_price INTEGER`; data lama tidak diubah.
- `dealer_auth.db` versi 1: tabel `accounts` (email unik, `password_hash`) dan `session` (satu baris aktif).
- Berganti perangkat atau menghapus data aplikasi akan menghapus akun lokal; fitur lupa kata sandi hanya mereset kata sandi untuk email yang terdaftar di perangkat tersebut.

## Mengubah Aturan

Aturan bisnis dipusatkan agar mudah diubah saat demo/tanya jawab:

- Ubah rumus penyusutan, kilometer wajar, penalti kilometer, penyesuaian kondisi, atau pembulatan di `Valuation.estimate` (`lib/logic/valuation.dart`).
- Ubah batas harga jual minimum di `Valuation.minimumSalePrice` / `Valuation.isSaleAllowed` (`lib/logic/valuation.dart`); aturan ini dipakai oleh `DealerProvider.sellMotor`, form Penjualan baru, dan dialog target harga (`lib/widgets/target_price_dialog.dart`).
- Jika aturan estimasi diubah, sesuaikan juga `EstimationBreakdown.compute` di `lib/logic/estimation_breakdown.dart` dan teks label yang menyebut angka aturan (mis. "10%/tahun (maks. 70%)", "Rp100.000 / 1.000 km", "110% harga beli dealer") supaya rincian penjelasan tetap konsisten dengan nilai akhir.
- Ubah rumus laba, margin, nilai stok, atau rekap laporan di `lib/logic/dealer_metrics.dart` (`saleProfit`, `marginPercent`, `stockValueOf`, `buildProfitReport`).
- Ubah validasi form di `lib/utils/validators.dart`; pesan validasi khusus layar/dialog berada di file layar atau dialog terkait.
- Setelah mengubah aturan, jalankan ulang `flutter analyze` dan `flutter test`, lalu sesuaikan test yang memang terkait aturan yang diubah (mis. `test/valuation_test.dart`, `test/estimation_breakdown_test.dart`, `test/dealer_metrics_test.dart`).

Catatan: untuk pengumpulan UAS, `lib/logic/valuation.dart` dan `test/valuation_test.dart` dipertahankan sama dengan spesifikasi awal (tidak diubah).

## Asumsi

- Satu perangkat dipakai untuk akun dealer lokal; data disimpan di SQLite lokal (`dealer_motor.db` dan `dealer_auth.db`) tanpa backend/sinkronisasi cloud.
- Lupa kata sandi adalah simulasi lokal: hanya mereset kata sandi untuk email yang terdaftar di perangkat tersebut, bukan mengirim email sungguhan.
- Estimasi harga bersifat indikatif dan read-only — tidak menyimpan data dan tidak pernah mengisi harga beli, harga jual, maupun target harga jual secara otomatis.
- Target harga jual ditetapkan manual oleh dealer dan terpisah dari estimasi; nilai minimal mengikuti harga jual minimum (110% harga beli dealer) dan boleh dihapus.
- Transaksi pembelian tercatat otomatis saat unit baru disimpan; penjualan hanya untuk unit `Tersedia` dan mengubah status menjadi `Terjual`.
- Laba kotor dan laporan memakai harga beli unit saat ini sehingga perubahan harga beli memengaruhi laporan; menghapus unit ikut menghapus transaksi unit tersebut.
- Foto unit dipilih dari galeri (`image_picker`); path foto disimpan di database lokal tanpa unggah ke server.
- Build release memakai debug signing key bawaan template Flutter (cukup untuk kebutuhan UAS).

## Pengembangan Berikutnya

- Ekspor laporan laba dan riwayat transaksi ke PDF atau Excel.
- Backup/restore database lokal serta sinkronisasi cloud/multi-perangkat.
- Peran pengguna (pemilik/admin, sales) dengan hak akses berbeda.
- Notifikasi pengingat unit lama belum terjual atau unit yang belum memiliki target harga.
- Checklist inspeksi unit dan unggah beberapa foto dengan kamera langsung.
- Dukungan platform lain (iOS/web) dan login biometrik/PIN.
- Reset kata sandi melalui email server.

## Catatan Implementasi

- Folder `android/app/src/main/res/` berisi ikon adaptif (`mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_foreground.xml`), ikon legacy PNG, warna splash (`values/colors.xml`), dan tema splash gelap (`values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`). Ikon launcher dibuat dari tanda `//` oranye BIKELY (tanpa aset logo resmi Figma).
- Foto dipilih dengan `image_picker` (kualitas 80); daftar path disimpan pada kolom `photos` dan ditampilkan lewat `MotorPhoto` dengan placeholder bila berkas tidak tersedia.
- Estimasi harga hanya menampilkan rincian perhitungan untuk penjelasan; nilai akhir selalu berasal dari `Valuation.estimate`.
- `Lainnya` dan beberapa penyesuaian visual disusun mengikuti keputusan desain yang disetujui karena frame Figma untuk bagian tersebut tidak tersedia saat implementasi.
- `README.md`, folder `screenshots/`, dan `assets/icons/` tidak memengaruhi APK; APK release di atas adalah build final dari kode di commit terakhir.

## Video Demo

- Video demo Loom (4:52): [Demo Aplikasi BIKELY (4:52)](https://www.loom.com/share/1f2a633d624541368914b29b5d0adc8d) — tertaut juga pada baris **Video demo Loom** di tabel Identitas.
