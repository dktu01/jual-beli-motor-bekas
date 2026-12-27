# Naskah Demo Loom BIKELY — Versi Singkat

> **Target 4:24** · 1080p · **Screen + microphone** · mulai dari **layar Masuk** · rekam **Full screen** (HP mirror + VS Code)
> Alur: Login → Dasbor → target Vario **20 jt ditolak** → **23 jt** → jual → tambah & hapus Aerox → estimasi → transaksi & laporan → VS Code + unit test → logout → penutup.
> **Patokan keras: pukul 3:16 mulai Alt+Tab ke VS Code.**

## A. Persiapan singkat

1. **HP:** BIKELY.apk final, layar di-mirror portrait besar, **posisi awal layar Masuk**. Kalau masih login: **Lainnya → Keluar dari BIKELY → Keluar**. Pastikan email & kata sandi benar.
2. **Data awal = tampilan semula: 2 unit, 0 terjual.**

| Unit | Detail | Target | Status |
|---|---|---|---|
| **Honda Vario 160** | 2023 · 15.333 km · Baik · baru **Rp26.500.000** · beli **Rp18.500.000** | – (Belum ditetapkan) | Tersedia |
| **Yamaha Nmax All New** | 2023 · 15.000 km · Baik · baru **Rp29.800.000** · beli **Rp20.000.000** | – | Tersedia |

   - Setelah login, Dasbor harus menunjukkan **Rp38.500.000** · **2 unit tersedia** · 0 terjual · laba Rp0.
   - **Aerox belum ada** — ditambahkan lalu dihapus di segmen 6. Kalau HP masih berisi data rekaman lama (Vario Terjual / Aerox sudah tertambah): pulihkan dulu ke data semula (bagian D).
3. **Laptop:** DND aktif, chat ditutup. VS Code terbuka di `jual_beli_motor_bekas`: `lib/logic/valuation.dart` baris 30 (`return (buyPrice * 1.10).ceil();`) dan `test/valuation_test.dart` baris 21–23 (`salePrice: 11000000`; `buyPrice: 10000000` tetap). Terminal sudah pernah menjalankan `flutter test test/valuation_test.dart`.
4. **Loom:** Screen + microphone → Full screen → 1080p → mic ON. Uji rekam 10–15 detik, hapus. Letakkan HP di **layar Masuk**, mulai rekam.

## B. Naskah utama (4:24)

> Teks dalam tanda kutip dibaca; teks miring = aksi, jangan dibaca.

### 1. Pembuka (00:00–00:12)

*Layar: halaman Masuk.*

> "Perkenalkan, saya **I Putu Hendrika Sastra Wiguna**, NIM **2401020093**. Di sini saya akan mendemonstrasikan aplikasi **BIKELY** untuk mengelola stok motor bekas, mencatat pembelian dan penjualan, serta melihat laporan laba."

### 2. Login dan Dasbor (00:12–00:30)

*Aksi: isi **Email kerja** & **Kata sandi** → **Masuk** → tunjuk nilai stok, unit tersedia, unit terjual, laba terealisasi.*

> "Pertama, saya login. Setelah masuk, Dasbor menampilkan nilai stok **Rp38.500.000** dari dua unit tersedia, unit terjual, dan laba terealisasi. Data tersimpan lokal memakai **SQLite**."

### 3. Stok dan Detail Vario (00:30–00:50)

*Aksi: tab **Stok** → tap **Honda Vario 160** → tunjuk spesifikasi & kartu **HARGA & TARGET**.*

> "Saya buka **Honda Vario 160**: tahun 2023, **15.333 kilometer**, kondisi Baik. Harga beli dealer **Rp18.500.000**, harga jual minimum **Rp20.350.000**, dan target harga jual belum ditetapkan."

### 4. Salah Input Target Harga (00:50–01:20)

*Aksi: tap **Atur target harga jual** (kolom kosong) → ketik `20000000` → **Simpan target** (tutup keyboard bila perlu) → error merah **"Target harga jual minimal Rp20.350.000 (110% harga beli dealer)."** → tahan 2 detik → ganti `23000000` → **Simpan target** → tunjuk snackbar **"Target harga jual disimpan: Rp23.000.000."**, badge **Target ditetapkan**, dan kartu stok **Rp23.000.000**.*

> "Saya isi target **Rp20.000.000**. Aplikasi menolak karena minimal **Rp20.350.000**, yaitu **110 persen** dari harga beli dealer. Saya ubah ke **Rp23.000.000**, lalu simpan. Target Vario sekarang **Rp23.000.000**."

### 5. Penjualan Vario (01:20–01:50)

*Aksi: scroll → **Jual unit ini** → harga jual sudah `23000000` → ketik pembeli `Sari Dewi` → tutup keyboard → tunjuk **RINGKASAN UNIT** (Laba kotor **Rp4.500.000** · Margin **19,6%**) → **Simpan penjualan** → dialog → **Simpan penjualan** → detail **Terjual**.*

> "Sekarang Vario saya jual. Harga terisi otomatis **Rp23.000.000**. Saya isi pembeli **Sari Dewi**. Laba kotor **Rp4.500.000**, margin **19,6 persen**. Simpan penjualan. Unit berstatus **Terjual**."

### 6. Tambah dan Hapus Unit (01:50–02:32)

*Aksi (jeda bicara saat mengetik): back ke Stok → **Tambah unit** → Merek `Yamaha` · Tipe `Aerox` · Tahun `2025` · Kilometer `6000` · Kondisi `Baik` · Harga baru `35000000` · Harga beli dealer `25000000` → *(opsional, kalau waktu cukup)* tambah foto → **Simpan pembelian** → dialog **Simpan pembelian** → Stok (3 unit: 2 tersedia, 1 terjual) → tap **yamaha aerox** → scroll → **Hapus unit** → dialog **Hapus unit** → Stok (2 unit: 1 tersedia, 1 terjual).*

> "Saya tambah unit contoh: **Yamaha Aerox** 2025, 6.000 kilometer, kondisi Baik, harga baru **Rp35.000.000**, harga beli dealer **Rp25.000.000**. Simpan. Saya buka unitnya, lalu hapus. Create, Read, Update, Delete sudah lengkap."

### 7. Estimasi Harga (02:32–02:50)

*Aksi: tap Vario → **Hitung estimasi harga** → tunjuk hasil **Rp18.550.000** & 2 baris rincian → back → back.*

> "Estimasi harga Vario **Rp18.550.000**: susut **30 persen** dari harga baru **Rp26.500.000**, kilometer masih wajar, kondisi Baik. Layar ini hanya menghitung, tidak menyimpan."

### 8. Transaksi dan Laporan Laba (02:50–03:16)

*Aksi: tab **Transaksi** → tunjuk 3 kartu (Rp23 jt · Rp38,5 jt · Rp4,5 jt) → ketik `zzz` → **"Tidak ada transaksi yang cocok"** → **Reset filter** → tab **Lainnya** → **Laporan laba** → tunjuk **Laba kotor Rp4,5 jt** (Omzet Rp23 jt · Modal Rp18,5 jt · Margin 19,6%).*

> "Transaksi: penjualan **Rp23 juta**, pembelian **Rp38,5 juta**, laba **Rp4,5 juta**. Pencarian kosong menampilkan pesan. Laporan laba: omzet **Rp23 juta**, modal **Rp18,5 juta**, laba kotor **Rp4,5 juta**, margin **19,6 persen**."

### 9. Aturan Bisnis dan Unit Test (03:16–03:58)

*Aksi (Alt+Tab ke VS Code):*
1. `valuation.dart` baris 30: `1.10` → `1.15` → Ctrl+S.
2. Terminal: `flutter test test/valuation_test.dart` → 1 test gagal.
3. `valuation_test.dart` baris 22: `salePrice: 11000000` → `11500000` (`buyPrice: 10000000` tidak diubah) → Ctrl+S → jalankan lagi → **All tests passed!**
4. Kembalikan `1.15` → `1.10` dan `11500000` → `11000000` → simpan → jalankan lagi → hijau.

> "Aturan harga jual minimum ada di kelas **Valuation**. Saya ubah **1,10** jadi **1,15**; test batas minimum gagal. Saya sesuaikan ekspektasinya, test lulus. Saya kembalikan ke **1,10**, test hijau lagi. Logika terpisah dari tampilan, total **enam puluh dua pengujian**."

### 10. Navigasi dan Logout (03:58–04:10)

*Aksi: Alt+Tab ke HP → back ke **Lainnya** → scroll → **Keluar dari BIKELY** → dialog **Keluar** → layar Masuk.*

> "Semua halaman terhubung lewat navigasi. Terakhir, saya logout. Data stok dan transaksi tetap tersimpan."

### 11. Penutup (04:10–04:24)

*Layar: halaman Masuk.*

> "Demikian demonstrasi aplikasi **BIKELY** yang saya buat untuk memenuhi tugas UAS Pemrograman Mobile. Aplikasi ini memakai **Flutter, Provider, SQLite**, dan **enam puluh dua pengujian** yang lulus. Terima kasih."

**Total 4:24** (buffer 36 detik). **Patokan keras: 3:16 Alt+Tab ke VS Code.**

## C. Kalau waktu mepet

- Pukul **3:16** harus sudah Alt+Tab. Kalau lewat: cukup tunjuk hasil estimasi (lewati rincian) dan lewati ketikan `zzz` (langsung ke Laporan laba).
- Jangan dilewati: error target → 23 jt, penjualan, tambah + hapus unit, Laporan laba, demo test, logout, penutup UAS.
- **Tanpa VS Code** (hanya jika dosen tidak meminta): isi 3:16–3:58 dengan membuka detail **Yamaha Nmax All New** (min Rp22 jt, estimasi Rp20.850.000), lalu logout 3:58–4:10 dan penutup 4:10–4:24.

## D. Reset cepat (take 2 / data lama)

- **Akhir rekaman:** Vario Terjual (Sari Dewi, Rp23 jt), Aerox sudah ditambah lalu dihapus, HP di layar Masuk. Sisa: 1 tersedia (Nmax), 1 terjual.
- **Reset (data kosong):** Setelan → Aplikasi → BIKELY → Penyimpanan → **Hapus data** → buka aplikasi → **Daftar dealer** → login → isi 2 unit:
  1. **Vario:** Merek `Honda` · Tipe `Vario 160` · 2023 · `15333` km · Baik · baru `26500000` · beli `18500000` → **Simpan pembelian**. Jangan atur target (biarkan **Belum ditetapkan**).
  2. **Nmax:** Merek `Yamaha` · Tipe `Nmax All New` · 2023 · `15000` km · Baik · baru `29800000` · beli `20000000` → **Simpan pembelian**.
  3. **Lainnya → Keluar dari BIKELY → Keluar** agar mulai dari layar Masuk.

## E. Setelah rekaman

1. Copy link Loom → kirim ke saya untuk ditempel di `README.md` baris 17, atau edit sendiri lalu `git add README.md && git commit -m "Tambah link video demo Loom" && git push`.
2. Pastikan file terlindungi kembali: `git diff --stat -- lib/logic/valuation.dart test/valuation_test.dart` → **harus kosong**.
3. `flutter test test/valuation_test.dart` → 7 test lulus. Rapikan deskripsi Loom (nama **BIKELY**, **Vario**, **Nmax**, minimum **Rp20.350.000**).

## F. Angka cadangan & tanya jawab singkat

| Item | Nilai |
|---|---|
| Stok awal (2 unit) | Rp38.500.000 (Vario 18,5 jt + Nmax 20 jt) |
| Harga jual minimum Vario | 110% × Rp18.500.000 = **Rp20.350.000** |
| Laba / margin Vario di Rp23 jt | **Rp4.500.000 / 19,6%** (22 jt: Rp3,5 jt / 15,9% · 24 jt: Rp5,5 jt / 22,9%) |
| Estimasi Vario (2026) | 70% × Rp26.500.000 = **Rp18.550.000** (2027: Rp15.900.000) |
| Aerox 2025 (baru 35 jt, 6.000 km, Baik) | estimasi di form ±Rp31.000.000; beli 25 jt → min 27,5 jt |
| Setelah Aerox dihapus | 1 penjualan Rp23 jt · 2 pembelian Rp38,5 jt · laba Rp4,5 jt |

| Pertanyaan | Jawaban |
|---|---|
| Di mana aturan 110% dan testnya? | `Valuation.minimumSalePrice` di `lib/logic/valuation.dart`; 7 test di `test/valuation_test.dart`; total 62 pengujian. |
| Kenapa target beda dengan estimasi? | Target = keputusan manual dealer (kolom `target_price`); estimasi = kalkulator read-only. |
| Data hilang setelah logout? | Tidak; hanya sesi login yang dihapus. |
