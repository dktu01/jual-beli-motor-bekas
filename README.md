# BIKELY — Aplikasi Dealer Motor Bekas

Proyek **UAS Pemrograman Mobile (IF23P1903)** — aplikasi Flutter Android untuk dealer motor bekas: autentikasi admin lokal, pengelolaan stok unit, kalkulator estimasi harga (read-only), penetapan target harga jual manual, pencatatan pembelian & penjualan, riwayat transaksi, serta laporan laba.

Seluruh data tersimpan lokal di perangkat (SQLite). Tidak ada backend.

## Identitas

| Item | Keterangan |
|---|---|
| **Nama** | I Putu Hendrika Sastra Wiguna |
| **NIM** | 2401020093 |
| **Mata kuliah** | Pemrograman Mobile — UAS |
| **Judul aplikasi** | BIKELY — Dealer Motor Bekas |
| **Repository GitHub** | <https://github.com/dktu01/jual-beli-motor-bekas> |
| **APK release** | `build/app/outputs/flutter-apk/app-release.apk` (49,7 MB) · SHA-256 `FA322585926BDA6973AFEC89A9F1D4D2DB65ECAC5D2249095041A08D4CB14296` |
| **Video demo Loom** | [Demo Aplikasi BIKELY (4:52)](https://www.loom.com/share/1f2a633d624541368914b29b5d0adc8d) · Naskah teleprompter & panduan rekaman: [`docs/SCRIPT_DEMO_LOOM.md`](docs/SCRIPT_DEMO_LOOM.md) |
| **Panduan mencoba APK** | [`docs/ALUR_UJI_APK.md`](docs/ALUR_UJI_APK.md) — cara pasang APK + alur uji langkah demi langkah beserta hasil yang diharapkan |

## Screenshot aplikasi

Semua screenshot diambil dari **APK release** yang berjalan di emulator Android `Medium_Phone_API_37.0` (1080×2400) dengan data contoh. Berkas tersimpan di [`docs/screenshots/`](docs/screenshots).

| Login | Dasbor | Stok unit |
|---|---|---|
| <img src="docs/screenshots/01-login.png" alt="Layar login" width="260"> | <img src="docs/screenshots/02-dasbor.png" alt="Dasbor" width="260"> | <img src="docs/screenshots/03-stok-unit.png" alt="Daftar stok unit" width="260"> |
| Masuk dengan akun dealer lokal | Ringkasan stok, laba, aksi cepat, aktivitas | Pencarian, filter, kartu menampilkan target/harga beli |

| Detail unit & target harga | Validasi form target harga | Estimasi harga (read-only) |
|---|---|---|
| <img src="docs/screenshots/04-detail-unit-target.png" alt="Detail unit dengan target harga" width="260"> | <img src="docs/screenshots/05-validasi-target-harga.png" alt="Pesan validasi target harga minimum" width="260"> | <img src="docs/screenshots/06-estimasi-harga.png" alt="Hasil estimasi harga dan rinciannya" width="260"> |
| Target manual tersimpan terpisah dari estimasi | Nilai di bawah minimum ditolak dengan pesan jelas | Perkiraan + rincian langkah; tidak menyimpan data |

| Penjualan baru | Riwayat transaksi | Laporan laba |
|---|---|---|
| <img src="docs/screenshots/07-penjualan-baru.png" alt="Form penjualan baru" width="260"> | <img src="docs/screenshots/08-riwayat-transaksi.png" alt="Riwayat transaksi" width="260"> | <img src="docs/screenshots/09-laporan-laba.png" alt="Laporan laba" width="260"> |
| Prefill dari target (boleh diubah), validasi minimum, ringkasan laba | Ringkasan total, pencarian, filter jenis, per bulan | Laba kotor per periode, KPI, grafik 6 bulan, rincian |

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

### Tampilan
- Tema gelap otomatis (latar `#0B0D10`, permukaan `#14171C`, aksen oranye `#FF6A00`), font Barlow / Barlow Condensed yang dibundel di `assets/fonts/`.
- Responsif: layar sempit memakai `NavigationBar` bawah (Dasbor, Stok, Transaksi, Lainnya); layar ≥ 600dp memakai sidebar (rail ringkas, sidebar penuh ≥ 840dp). Konten multi-kolom di layar lebar.
- Halaman `Lainnya`: ringkasan akun dan pintu masuk Laporan laba, Estimasi harga, Profil admin, Pengaturan, serta Keluar.
- Semua file UI memakai `package:material_ui/material_ui.dart` (Material 3).
- Lokalisasi Indonesia untuk komponen bawaan Material (`locale: id`, mis. tooltip "Kembali" dan tombol "Batal").
- Branding Android: nama launcher `BIKELY`, ikon adaptif (tanda `//` oranye) beserta ikon legacy, serta splash screen gelap `#0B0D10` termasuk Android 12+.

## Aturan bisnis (tidak diubah dari spesifikasi UAS)

Implementasi aturan bisnis berada di `lib/logic/valuation.dart` dan **tidak diubah** dari spesifikasi UAS (sama dengan commit awal):

- Penyusutan 10% per tahun, maksimal 70%.
- Kilometer wajar = umur × 10.000.
- Kelebihan kilometer: `(kelebihanKm ~/ 1000) × Rp100.000` pengurang.
- Penyesuaian kondisi: `Baik` 0%, `Sedang` −5%, `Buruk` −15%.
- Hasil tidak pernah negatif; dibulatkan ke kelipatan Rp50.000 terdekat (`(hasil / 50000).round() * 50000`).
- Harga jual minimum = `(hargaBeli * 1.10).ceil()`.
- Laba kotor = harga jual − harga beli unit.

Catatan perilaku yang dipertahankan:
- Transaksi pembelian tercatat otomatis saat unit baru disimpan (sebesar harga beli).
- Penjualan mengubah status unit menjadi `Terjual`; validasi dan pesan kesalahan tetap berasal dari `DealerProvider.sellMotor`.
- Laba dan laporan memakai harga beli unit saat ini, sehingga mengubah harga beli unit terjual memengaruhi laporan secara retroaktif.
- Menghapus unit ikut menghapus transaksi unit tersebut.

Penempatan logika lain (read-only, tanpa mengubah aturan di atas):
- `lib/logic/estimation_breakdown.dart` — menyusun langkah/rincian perhitungan untuk ditampilkan di layar Estimasi. **Nilai akhir selalu diambil dari `Valuation.estimate`**; konstanta langkah di kelas ini hanya untuk penjelasan dan mengikuti aturan yang sama. Jika aturan di `valuation.dart` diubah (mis. saat tanya jawab dosen), konstanta penjelasan ini dan teks label yang menyebut angka aturan ikut disesuaikan.
- `lib/logic/dealer_metrics.dart` — fungsi murni untuk metrik read-only: nilai stok berjalan, hitung unit per status, laba kotor & margin satu penjualan, serta rekap laporan per periode (`buildProfitReport`). Tidak mengandung aturan bisnis UAS baru; semuanya diturunkan dari data stok/transaksi.

## Kepatuhan terhadap ketentuan UAS

| No | Ketentuan | Implementasi / bukti |
|---|---|---|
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

## Menjalankan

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

**Mencoba APK di HP/emulator:** ikuti panduan langkah demi langkah di [`docs/ALUR_UJI_APK.md`](docs/ALUR_UJI_APK.md) — cara memasang lewat ADB atau file manager, akun & data contoh, alur uji cepat 10–15 menit, rincian hasil yang diharapkan untuk setiap fitur, daftar periksa kelulusan, dan solusi masalah umum.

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

## Struktur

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
docs/
  screenshots/              9 screenshot dari APK release
  SCRIPT_DEMO_LOOM.md       naskah teleprompter video demo 3–5 menit + antisipasi tanya jawab
  ALUR_UJI_APK.md           panduan pasang & uji manual APK langkah demi langkah
test/                       unit test & widget test (62 pengujian)
```

## Database & migrasi

- `dealer_motor.db` versi 2: tabel `motors` (ditambah kolom nullable `target_price`), tabel `transactions`. Database versi 1 yang sudah ada otomatis dimigrasikan dengan `ALTER TABLE motors ADD COLUMN target_price INTEGER`; data lama tidak diubah.
- `dealer_auth.db` versi 1: tabel `accounts` (email unik, `password_hash`) dan `session` (satu baris aktif).
- Berganti perangkat atau menghapus data aplikasi akan menghapus akun lokal; fitur lupa kata sandi hanya mereset kata sandi untuk email yang terdaftar di perangkat tersebut.

## Catatan implementasi
- Folder `android/app/src/main/res/` berisi ikon adaptif (`mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_foreground.xml`), ikon legacy PNG, warna splash (`values/colors.xml`), dan tema splash gelap (`values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`). Ikon launcher dibuat dari tanda `//` oranye BIKELY (tanpa aset logo resmi Figma).
- Foto dipilih dengan `image_picker` (kualitas 80); daftar path disimpan pada kolom `photos` dan ditampilkan lewat `MotorPhoto` dengan placeholder bila berkas tidak tersedia.
- Estimasi harga hanya menampilkan rincian perhitungan untuk penjelasan; nilai akhir selalu berasal dari `Valuation.estimate`.
- `Lainnya` dan beberapa penyesuaian visual disusun mengikuti keputusan desain yang disetujui karena frame Figma untuk bagian tersebut tidak tersedia saat implementasi.
- `README.md` dan folder `docs/` tidak memengaruhi APK; APK release di atas adalah build final dari kode di commit terakhir.

## Video demo & tanya jawab

- Naskah & ringkasan video demo Loom (timecode per chapter, alur yang direkam, angka cadangan, dan langkah demo aturan bisnis + unit test opsional): [`docs/SCRIPT_DEMO_LOOM.md`](docs/SCRIPT_DEMO_LOOM.md) · [`docs/SCRIPT_DEMO_LOOM.pdf`](docs/SCRIPT_DEMO_LOOM.pdf).
- Panduan mencoba APK (instalasi ADB/HP, akun & data contoh, uji cepat, uji rinci tiap fitur, daftar periksa): [`docs/ALUR_UJI_APK.md`](docs/ALUR_UJI_APK.md).
- Video demo Loom (4:52) sudah tertaut pada baris **Video demo Loom** di tabel Identitas di atas; chapter dan deskripsi di Loom mengikuti alur di naskah.
