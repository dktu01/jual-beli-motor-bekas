# Alur Mencoba APK BIKELY — Panduan Uji Manual

Panduan langkah demi langkah untuk memasang dan mencoba **APK release BIKELY** di HP Android atau emulator, lengkap dengan hasil yang seharusnya muncul. Cocok untuk uji mandiri sebelum demo/UAS, atau sebagai daftar periksa bila dosen meminta demo langsung.

## 0. Identitas APK

| Item | Nilai |
|---|---|
| Berkas | `BIKELY.apk` (salinan dari `build/app/outputs/flutter-apk/app-release.apk`) |
| Ukuran / SHA-256 | Lihat tabel **Identitas** di [`README.md`](../README.md) (diperbarui setiap build) |
| Nama aplikasi (launcher) | **BIKELY** |
| Package | `com.example.jual_beli_motor_bekas` |
| Versi | `1.0.0` (versionCode 1) |
| Activity utama | `com.example.jual_beli_motor_bekas/.MainActivity` |
| Minimum Android | **Android 7.0 (API 24)** · target API 36 |
| Tanda tangan | debug key template Flutter (cukup untuk UAS) |
| Koneksi | **Tidak butuh internet/backend** — semua data lokal di perangkat |

> Karena ditandatangani debug key, Play Protect / sistem HP bisa menampilkan peringatan “aplikasi tidak dikenal”. Itu normal untuk APK di luar Play Store.

---

## 1. Memasang APK

### A. Lewat emulator / kabel USB (Windows + ADB)

```powershell
$adb = "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe"
& $adb devices
# pastikan emulator/HP muncul, mis. "emulator-5554   device"

& $adb install -r "$env:USERPROFILE\Downloads\BIKELY.apk"
# hasil yang diharapkan: Success

& $adb shell am start -n com.example.jual_beli_motor_bekas/.MainActivity
```

- `-r` memasang ulang dengan **mempertahankan data lama** (akun, stok, transaksi).
- Jika muncul `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: di perangkat sudah ada aplikasi dengan tanda tangan berbeda. Copot dulu versi lama (`& $adb uninstall com.example.jual_beli_motor_bekas`) — **data aplikasi lama ikut terhapus** — lalu pasang lagi.
- Jika `adb` tidak dikenali, gunakan path lengkap seperti di atas (atau tambahkan `platform-tools` ke `PATH`).

### B. Lewat HP Android langsung

1. Kirim `BIKELY.apk` ke HP (kabel USB, Google Drive, atau kirim sebagai dokumen).
2. Buka aplikasi **Files** / pengelola berkas → ketuk `BIKELY.apk`.
3. Izinkan **Install unknown apps** untuk aplikasi Files bila diminta → ketuk **Install**.
4. Jika Play Protect muncul: **More details → Install anyway**.
5. Buka aplikasi **BIKELY** di launcher.

### C. Pembukaan pertama

- Muncul splash gelap “Menyiapkan ruang kerja dealer...” sebentar.
- Jika belum ada sesi → layar **Login** (“Masuk ke ruang kerja dealer.”).
- Jika sebelumnya sudah login → langsung **Dasbor**.

---

## 2. Akun & data awal

### Instalasi baru (HP sendiri)
Belum ada akun dan belum ada data. Mulai dari **Daftar dealer** (langkah 3.1).

### Emulator yang sudah berisi data contoh
| Item | Nilai |
|---|---|
| Email kerja | `admin@bikely.id` |
| Kata sandi | `bikely123` |
| Nama admin / dealer | Admin BIKELY / BIKELY Motor |

| Unit | Spesifikasi | Harga baru | Harga beli | Target | Status / transaksi |
|---|---|---|---|---|---|
| Honda Vario 160 (2022) | 25.000 km · Baik | Rp20.000.000 | Rp15.000.000 | Rp17.000.000 | Tersedia |
| Yamaha NMAX (2021) | 22.000 km · Baik | Rp30.000.000 | Rp21.000.000 | – | Tersedia |
| Suzuki Satria F150 (2020) | 35.000 km · Baik | Rp24.000.000 | Rp13.500.000 | – | Terjual Rp16.000.000 ke “Budi Santoso” |

Yang seharusnya terlihat di emulator tersebut:
- **Dasbor:** Nilai stok berjalan **Rp36 jt** (Rp36.000.000), 2 unit tersedia, 1 unit terjual, laba terealisasi **Rp2,5 jt**, 4 transaksi tercatat.
- **Transaksi:** Total penjualan Rp16 jt (1 trx) · Total pembelian Rp49,5 jt (3 trx) · Laba terealisasi Rp2,5 jt.
- **Laporan laba — Bulan ini:** Omzet Rp16.000.000 · Modal Rp13.500.000 · Laba kotor Rp2.500.000 · Margin 15,6% · 1 penjualan · 3 pembelian · Total nilai pembelian Rp49.500.000. *(Berlaku bila dicoba pada Desember 2026; jika dicoba di bulan lain, pilih **Semua waktu**.)*

> Untuk pengalaman paling bersih di emulator: uji CRUD di bawah memakai **unit contoh baru** (Honda Beat) lalu dihapus lagi, sehingga data contoh utama tidak rusak untuk screenshot/video.

---

## 3. Alur cepat (uji asap ± 10–15 menit)

| # | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Pasang APK, buka aplikasi | Splash → Login / Dasbor (jika sesi ada) |
| 2 | Login, atau daftar akun baru lalu login | Masuk ke Dasbor |
| 3 | Tab **Stok** → **Tambah unit** → **Simpan pembelian** kosong | Pesan validasi muncul di kolom wajib |
| 4 | Isi unit contoh: Honda Beat 2021, 30.000 km, Baik, harga baru 18 jt, harga beli 10 jt → **Simpan pembelian** | Unit muncul di stok; transaksi pembelian bertambah |
| 5 | Buka unit → **Atur target harga jual** → isi `10000000` → **Simpan target** | Error: “Target harga jual minimal Rp11.000.000 (110% harga beli dealer).” |
| 6 | Ubah ke `12000000` → **Simpan target** | Snackbar tersimpan; badge **Target ditetapkan**; kartu stok menampilkan target |
| 7 | Tab **Lainnya** → **Estimasi harga** → pilih unit contoh | Hasil estimasi + rincian muncul; tidak mengubah target/data |
| 8 | Detail unit → **Jual unit ini** → harga terisi 12 jt → isi nama pembeli → **Simpan penjualan** → konfirmasi | Unit jadi **Terjual**; transaksi penjualan bertambah; laba & laporan berubah |
| 9 | Tab **Transaksi** | Ringkasan total & riwayat memuat penjualan baru |
| 10 | **Lainnya** → **Laporan laba** → ganti **Periode laporan** | Angka laba, margin, grafik, rincian berubah sesuai periode |
| 11 | Swipe-away aplikasi dari recents → buka lagi | Tetap login, semua data masih ada |
| 12 | Detail unit contoh → **Hapus unit** → konfirmasi | Unit hilang; transaksi unit itu ikut terhapus |

Uraian rinci tiap langkah ada di bawah.

---

## 4. Alur rinci per fitur

### 4.1 Registrasi, login, keluar, sesi

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Login → **Daftar dealer** → langsung **Daftar dealer** tanpa isi | Error per kolom: “Nama lengkap wajib diisi.”, “Nama dealer wajib diisi.”, “Email kerja wajib diisi.”, “Kata sandi wajib diisi.”, “Konfirmasi kata sandi wajib diisi.” |
| 2 | Isi nama 1 huruf, email `abc`, sandi `1234` | “Nama lengkap minimal 2 karakter.” · “Format email belum benar. Contoh: admin@dealer.id” · “Kata sandi minimal 8 karakter.” |
| 3 | Isi kata sandi `rahasia123`, konfirmasi `rahasia124` | “Konfirmasi kata sandi belum sama.” |
| 4 | Isi benar semua: Nama lengkap admin, Nama dealer, Email kerja (mis. `dealer@contoh.id`), Kata sandi ≥ 8, Konfirmasi sama → **Daftar dealer** | Pendaftaran berhasil dan langsung masuk ke Dasbor (akun otomatis login) |
| 5 | Login → **Daftar dealer** lagi dengan email yang sama | “Email sudah terdaftar. Gunakan email lain atau masuk.” |
| 6 | Login dengan email benar & sandi salah | “Email atau kata sandi salah.” |
| 7 | Tab **Lainnya** → **Keluar dari BIKELY** → dialog **Keluar** | Kembali ke layar Login; data stok/transaksi tetap tersimpan |
| 8 | Login lagi dengan akun tadi, lalu tutup paksa aplikasi (recents → swipe) dan buka ulang | Langsung masuk Dasbor tanpa login ulang (sesi tersimpan) |

Catatan: setiap akun baru di perangkat yang sama memakai database lokal yang sama, sehingga akun kedua akan melihat stok & transaksi yang sama.

### 4.2 Lupa kata sandi (simulasi lokal)

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Login → **Lupa kata sandi?** → isi email tak terdaftar → **Verifikasi email** | “Email belum terdaftar sebagai akun dealer.” |
| 2 | Isi email terdaftar → **Verifikasi email** | Dialog **Periksa email kerja** (penjelasan simulasi lokal) → **Lanjut verifikasi** |
| 3 | — | Banner: “Verifikasi email … berhasil (simulasi lokal).” Muncul kolom **Kata sandi baru** dan **Konfirmasi kata sandi baru** |
| 4 | Isi sandi baru `baru12345` & konfirmasi berbeda → **Simpan kata sandi baru** | “Konfirmasi kata sandi belum sama.” |
| 5 | Samakan konfirmasi → **Simpan kata sandi baru** | Dialog **Kata sandi diperbarui** → kembali ke layar Login |
| 6 | Login dengan sandi lama | “Email atau kata sandi salah.” |
| 7 | Login dengan sandi baru `baru12345` | Berhasil masuk Dasbor |

### 4.3 Profil & pengaturan

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | **Lainnya** → **Profil admin** | Info akun: Nama lengkap, Nama dealer, Email kerja, Bergabung sejak, Metode masuk, versi aplikasi |
| 2 | **Ubah profil** → ganti Nama lengkap / Nama dealer → simpan | Snackbar “Profil berhasil diperbarui.”; sapaan Dasbor (“Selamat pagi/siang/…, <nama>”) ikut berubah |
| 3 | **Ubah kata sandi** → isi kata sandi saat ini yang salah → simpan | “Kata sandi saat ini tidak sesuai.” |
| 4 | Isi kata sandi saat ini benar + sandi baru ≥ 8 + konfirmasi sama → simpan | “Kata sandi berhasil diubah.” |
| 5 | **Lainnya** → **Pengaturan** | Info read-only: Tampilan gelap Aktif, Bahasa Indonesia, Mata uang Rupiah (Rp), Notifikasi Nonaktif, Versi 1.0.0, Penyimpanan lokal; ada pintasan **Ubah kata sandi** dan tombol **Kembali** |

### 4.4 Dasbor & tampilan kosong

- Akun baru (belum ada unit): Dasbor menampilkan angka nol, pesan kosong **“Belum ada aktivitas”** dengan tombol **Catat pembelian**.
- Setelah ada unit & transaksi, Dasbor menampilkan:
  - **Nilai stok berjalan** = Σ `harga beli` seluruh unit berstatus `Tersedia` (bukan target jual).
  - Jumlah unit tersedia, jumlah unit terjual, **laba terealisasi** = Σ (harga jual − harga beli unit) seluruh transaksi penjualan.
  - Aksi cepat: **Pembelian**, **Penjualan**, **Estimasi**; daftar aktivitas terbaru + **Lihat semua**.

### 4.5 Stok: CRUD unit + validasi

Gunakan **unit contoh** agar data contoh tidak rusak:
**Merek** Honda · **Tipe / model** Beat · **Tahun** 2021 · **Kilometer** 30000 · **Kondisi** Baik · **Harga baru (Rp)** 18000000 · **Harga beli dealer (Rp)** 10000000.

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Tab **Stok** → **Tambah unit** → scroll → **Simpan pembelian** tanpa isi | Error: “Merek wajib diisi.”, “Tipe / model wajib diisi.”, “Tahun wajib diisi.”, “Kilometer wajib diisi.”, “Harga baru harus lebih dari 0.”, “Harga beli dealer harus lebih dari 0.” |
| 2 | Tahun `1979` atau `2027` (tahun > tahun berjalan) | “Tahun harus antara 1980 dan 2026.” (angka tahun berjalan menyesuaikan) |
| 3 | Isi lengkap sesuai data contoh di atas | Kartu **taksiran read-only** muncul: pada 2026 = **Rp9.000.000** (umur 5 thn → susut 50% → 9 jt; km wajar 50.000, km aktual 30.000, tanpa penalti; Baik). Kartu ini hanya informasi, tidak mengisi harga beli |
| 4 | Scroll → **Simpan pembelian** | Kembali ke daftar Stok; kartu **Honda Beat** muncul berstatus Tersedia; tab Transaksi bertambah 1 **Pembelian · Honda Beat** Rp10.000.000; Dasbor: nilai stok +Rp10 jt, unit tersedia +1 |
| 5 | Buka kartu Honda Beat | Detail: status Tersedia, Tahun/Km/Kondisi, Harga beli Rp10.000.000, **Harga jual minimum (110%) Rp11.000.000**, Target “Belum ditetapkan”, Harga di kartu stok Rp10.000.000 |
| 6 | **Ubah data unit** (atau ikon pensil) → ubah Kilometer ke `32000` → **Simpan perubahan** | Detail menampilkan 32.000 km; status tetap Tersedia; **tidak** ada transaksi pembelian baru; target (jika ada) tetap |
| 7 | **Hapus unit** → dialog **Hapus unit Honda Beat?** → **Hapus unit** | Snackbar “Honda Beat dihapus dari stok.”; kembali ke Stok; kartu hilang; transaksi **Pembelian · Honda Beat** ikut terhapus; Dasbor & Laporan kembali seperti sebelumnya |
| 8 | Hapus unit berstatus **Terjual** (hati-hati, data contoh hilang!) | Dialog memperingatkan “Unit beserta seluruh riwayat transaksinya akan dihapus permanen.”; seluruh transaksi unit itu ikut terhapus |

Tips: coba juga pencarian yang tidak cocok (mis. `zzz`) → state kosong **“Unit tidak ditemukan”**; filter **Semua / Tersedia / Terjual**; tombol urutkan (terbaru, termurah, termahal, tahun terbaru); tarik layar ke bawah untuk memuat ulang.

### 4.6 Estimasi harga (kalkulator read-only)

Masuk lewat **Lainnya → Estimasi harga** (atau tombol **Hitung estimasi harga** di Detail Unit; jika lewat Detail, unit langsung terpilih dan parameternya terisi).

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Biarkan kosong / pilih **Hitung manual (tanpa unit)** | Kartu “Hasil estimasi belum tersedia” (panduan), tidak ada error crash |
| 2 | Isi **Harga baru** `20000000` · **Tahun** `2022` · **Kilometer** `47500` · **Kondisi unit** `Sedang` | Hasil muncul otomatis (tanpa tombol hitung): **Rp10.750.000** |
| 3 | Lihat **RINCIAN PERHITUNGAN** | Harga motor baru Rp20.000.000 · Umur 4 tahun (2022) · Penyusutan 10%/tahun (maks. 70%) −40% · Nilai setelah penyusutan Rp12.000.000 · Km wajar (4 × 10.000) 40.000 km · Km aktual 47.500 km · Kelebihan 7.500 km · Penalti (−Rp100.000 / 1.000 km) Rp700.000 · Penyesuaian kondisi (Sedang) −5% · Nilai setelah penyesuaian kondisi Rp10.735.000 · Dibulatkan ke Rp50.000 terdekat |
| 4 | Ubah kondisi ke `Baik` | Hasil **Rp11.300.000** · Ubah ke `Buruk` → **Rp9.600.000** |
| 5 | Uji batas (tahun berjalan 2026) | Tabel di bawah |
| 6 | Pilih **Gunakan data unit (opsional)** → **Honda Vario 160 · 2022** | Parameter terisi 20.000.000 / 2022 / 25.000 / Baik dan hasil **Rp12.000.000**; data unit tidak berubah |
| 7 | Kembali ke Detail/Stok | Harga beli, target harga jual, dan data unit **tidak berubah** — kalkulator tidak menyimpan apa pun |

Contoh hasil tambahan (acuan tahun berjalan **2026**):

| Harga baru | Tahun | Km | Kondisi | Estimasi |
|---|---|---|---|---|
| 20.000.000 | 2022 | 25.000 | Baik | Rp12.000.000 |
| 20.000.000 | 2022 | 47.500 | Baik | Rp11.300.000 |
| 20.000.000 | 2022 | 47.500 | Sedang | Rp10.750.000 |
| 20.000.000 | 2022 | 47.500 | Buruk | Rp9.600.000 |
| 20.000.000 | 2016 | 100.000 | Baik | Rp6.000.000 (penyusutan dibatasi 70%) |
| 10.000.000 | 2020 | 500.000 | Buruk | Rp0 (tidak pernah negatif) |

> Jika tahun berjalan sudah berganti, umur = tahun berjalan − tahun motor, jadi hasil bisa berbeda. Itu perilaku yang benar.

### 4.7 Target harga jual manual

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Buka unit **Honda Beat** (harga beli Rp10.000.000) → **Atur target harga jual** | Dialog “Atur target harga jual”: HARGA BELI DEALER Rp10.000.000, TARGET SAAT INI Belum ditetapkan, kolom **Target harga jual (Rp)** dengan teks bantuan “Minimal Rp11.000.000 (110% harga beli dealer).” |
| 2 | Langsung **Simpan target** | “Target harga jual wajib diisi.” |
| 3 | Isi `10000000` → **Simpan target** | “Target harga jual minimal Rp11.000.000 (110% harga beli dealer).” (dialog tetap terbuka) |
| 4 | Isi `12000000` → **Simpan target** | Dialog tertutup; snackbar “Target harga jual disimpan: Rp12.000.000.”; badge **Target ditetapkan**; baris Target harga jual = Rp12.000.000; **Harga di kartu stok** = Rp12.000.000; kartu di tab Stok menampilkan Rp12.000.000 |
| 5 | Buka lagi → tombol jadi **Ubah target harga jual**; kolom sudah terisi `12000000`; ubah ke `13000000` → **Simpan target** | Snackbar “Target harga jual disimpan: Rp13.000.000.”; tampilan mengikuti |
| 6 | Di dialog, tap **Hapus target harga** | Snackbar “Target harga jual dihapus. Kartu unit kembali memakai harga beli.”; badge hilang; Target = “Belum ditetapkan”; Harga di kartu stok kembali Rp10.000.000 |

Contoh nilai uji di emulator data contoh: **Honda Vario** (harga beli Rp15.000.000) → minimum **Rp16.500.001**; isi `16000000` memicu error, `17000000` valid.

Catatan: angka minimum bisa berakhiran `…001` karena rumus resmi `(hargaBeli × 1.10).ceil()` pada bilangan pecahan biner — itu perilaku yang dipertahankan dari spesifikasi, bukan bug. Estimasi harga **tidak pernah** mengisi target ini.

### 4.8 Penjualan baru

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Tab **Transaksi** → **Jual motor**, atau dari Detail unit → **Jual unit ini** | Layar **Penjualan baru** |
| 2 | Buka dropdown **Unit tersedia** (“Pilih unit yang akan dijual”) | Hanya unit berstatus **Tersedia** yang muncul; unit Terjual tidak ada |
| 3 | Pilih unit **tanpa target** (mis. Yamaha NMAX) | Kolom **Harga jual (Rp)** kosong (tidak diisi otomatis dari estimasi); teks bantuan “Minimal Rp… (110% harga beli dealer). Tidak diisi otomatis dari estimasi.”; ringkasan unit tampil |
| 4 | Pilih unit **dengan target** (Honda Beat target Rp12 jt / Vario target Rp17 jt) | Harga jual **terisi dari target** (Rp12.000.000 / Rp17.000.000); teks bantuan menyebut “Terisi dari target harga jual … — boleh diubah.” |
| 5 | Dengan unit terpilih, kosongkan harga → **Simpan penjualan** | “Masukkan harga jual yang valid.” |
| 6 | Isi harga di bawah minimum (Honda Beat: `10500000`) → **Simpan penjualan** | “Harga jual minimal Rp11.000.000.” |
| 7 | Isi `12000000` dan **Nama pembeli (opsional)** `Andi` | Ringkasan langsung: Harga jual Rp12.000.000 · Modal (harga beli dealer) Rp10.000.000 · Laba kotor unit Rp2.000.000 · Margin 16,7% |
| 8 | **Simpan penjualan** | Dialog konfirmasi **Simpan penjualan**: “Honda Beat · 2021 akan ditandai Terjual dengan harga Rp12.000.000. Pembeli: Andi. Laba kotor unit Rp2.000.000 (margin 16,7%).” → tap **Simpan penjualan** |
| 9 | — | Snackbar “Transaksi penjualan berhasil disimpan.”; kembali ke Detail: status **Terjual**, tombol Jual hilang, muncul banner “Unit ini sudah terjual. Riwayat penjualan tersimpan di tab Transaksi.” |
| 10 | Cek tab **Stok**, **Transaksi**, **Dasbor**, **Laporan laba** | Unit berstatus Terjual; transaksi baru **Penjualan · Honda Beat** Rp12.000.000 dengan catatan pembeli; laba terealisasi +Rp2.000.000; nilai stok berjalan turun Rp10.000.000 (karena unit tidak lagi Tersedia); laporan ikut berubah |
| 11 | Buka lagi **Penjualan baru** | Unit yang sudah Terjual tidak muncul di dropdown |

- Pembeli **opsional**; jika diisi, disimpan sebagai catatan transaksi dan tampil di detail transaksi.
- Jika semua unit sudah Terjual, layar **Penjualan baru** menampilkan state kosong **“Tidak ada stok siap dijual”**.
- Mengubah harga beli unit yang sudah Terjual lewat **Ubah data unit** akan mengubah laba/laporan secara retroaktif; form menampilkan peringatan sebelum disimpan.

### 4.9 Riwayat transaksi & detail transaksi

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Tab **Transaksi** | Kartu ringkasan: **Total penjualan · N trx**, **Total pembelian · N trx**, **Laba terealisasi**; pencarian “Cari unit, pembeli, atau catatan”; chip **Semua / Pembelian / Penjualan**; item dikelompokkan per bulan |
| 2 | Ketik nama pembeli (mis. `Andi`) di pencarian | Hanya transaksi yang cocok; jika tidak ada → “Tidak ada transaksi yang cocok” |
| 3 | Tap ikon **Filter transaksi** → pilih jenis → **Terapkan** | Riwayat tersaring sesuai jenis |
| 4 | Tap salah satu transaksi penjualan | Detail transaksi: nominal, tanggal, petugas (nama admin yang login), catatan/pembeli, info unit; ringkasan laba kotor & margin; status unit saat ini |
| 5 | Tap transaksi pembelian | Ringkasan pembelian/stok masuk (tanpa laba penjualan) |
| 6 | Jika unit sudah dihapus | Detail tetap terbuka dengan peringatan bahwa unit terkait sudah tidak ada; laba memakai modal 0 |

Data contoh emulator: Total penjualan **Rp16 jt (1 trx)** · Total pembelian **Rp49,5 jt (3 trx)** · Laba terealisasi **Rp2,5 jt**.

### 4.10 Laporan laba

Masuk lewat **Lainnya → Laporan laba**.

| No | Aksi | Hasil yang diharapkan |
|---|---|---|
| 1 | Amati halaman (default **Bulan ini**) | Hero **LABA KOTOR · BULAN INI**, pil Omzet/Modal/Margin, KPI **Unit terjual**, **Transaksi pembelian**, **Margin rata-rata**, grafik **Tren laba bulanan** (6 bulan terakhir), daftar **Penjualan pada periode**, dan **RINCIAN PERIODE** |
| 2 | Buka dropdown **Periode laporan** | Pilihan: **Bulan ini**, **3 bulan terakhir**, **Tahun ini**, **Semua waktu** |
| 3 | Ganti-ganti periode | Semua angka berubah sesuai periode; grafik 6 bulan tetap dihitung dari seluruh transaksi penjualan |
| 4 | Periode tanpa penjualan (mis. bulan kosong) | Daftar kosong dengan pesan “Belum ada transaksi penjualan pada periode ….”; angka nol, margin 0% |
| 5 | Tap baris penjualan pada daftar | Membuka Detail transaksi |

Rumus yang dipakai (read-only):
- **Laba kotor** = omzet penjualan − modal (jumlah harga beli unit saat ini untuk unit yang terjual pada periode).
- **Margin rata-rata** = laba kotor ÷ omzet × 100% (0% bila omzet 0).
- Transaksi dengan tanggal rusak/tidak valid hanya dihitung pada periode **Semua waktu**.
- Transaksi dengan tanggal setelah hari ini → sesuai rentang periode.
- Data contoh emulator (Bulan ini, Des 2026): Omzet **Rp16.000.000** · Modal **Rp13.500.000** · Laba kotor **Rp2.500.000** · Margin **15,6%** · Jumlah penjualan **1 transaksi** · Jumlah pembelian **3 transaksi** · Total nilai pembelian **Rp49.500.000**.

### 4.11 Persistensi, sesi, dan offline

| Uji | Cara | Hasil |
|---|---|---|
| Sesi bertahan | Setelah login, swipe aplikasi keluar dari recents → buka lagi | Langsung Dasbor; tidak diminta login |
| Data bertahan | Tutup paksa aplikasi (atau restart HP) → buka lagi | Semua unit & transaksi masih ada |
| Tetap login setelah keluar | Lainnya → Keluar dari BIKELY → login lagi | Data utuh |
| Offline | Aktifkan mode pesawat, jalankan semua fitur | Semua fitur tetap berjalan (tanpa backend) |
| Hapus data | Uninstall aplikasi atau Clear data | Akun, stok, transaksi hilang permanen (tidak ada backup) |

### 4.12 Tampilan kosong, memuat, error (yang perlu diketahui penguji)

- **Kosong (EmptyState)** mudah direproduksi:
  - Akun baru: Dasbor “Belum ada aktivitas”; Stok “Belum ada unit di stok”; Transaksi “Belum ada transaksi”; Laporan teks “Belum ada transaksi penjualan pada periode …”.
  - Pencarian tanpa hasil: Stok “Unit tidak ditemukan”; Transaksi “Tidak ada transaksi yang cocok”.
  - Penjualan tanpa stok tersedia: “Tidak ada stok siap dijual”.
  - Estimasi belum lengkap: “Hasil estimasi belum tersedia”.
- **Memuat (LoadingState)** hanya tampil sekejap saat data awal dimuat atau pull-to-refresh: “Memuat data dealer...”, “Memuat stok unit...”, “Memuat transaksi...”, “Memuat laporan...”. Di perangkat cepat, ini nyaris tak terlihat — bukan bug.
- **Error (ErrorState)** dengan tombol “Coba lagi” dirancang untuk kegagalan database saat memuat Dasbor/Stok/Transaksi/Laporan. Pada pemakaian normal hampir tidak muncul. Kegagalan simpan (mis. validasi aturan bisnis) muncul sebagai banner error / pesan inline di form, bukan ErrorState halaman.

---

## 5. Daftar periksa kelulusan

Centang bila semua terpenuhi:

- [ ] APK terpasang dan terbuka tanpa crash (ikon & nama **BIKELY**).
- [ ] Registrasi baru berhasil; validasi form menampilkan pesan jelas.
- [ ] Login benar berhasil; sandi salah ditolak dengan pesan.
- [ ] Keluar & masuk kembali berfungsi; sesi tetap masuk setelah aplikasi ditutup.
- [ ] Lupa kata sandi lokal berhasil mengubah sandi untuk email terdaftar.
- [ ] Tambah unit: validasi berjalan; unit tersimpan; transaksi pembelian otomatis tercatat.
- [ ] Ubah unit: perubahan tersimpan tanpa transaksi baru.
- [ ] Hapus unit: konfirmasi muncul; unit dan transaksi terkait hilang.
- [ ] Estimasi harga menampilkan hasil + rincian, dan tidak mengubah data apa pun.
- [ ] Target harga di bawah minimum ditolak dengan pesan; target valid tersimpan dan tampil di kartu stok.
- [ ] Hapus target mengembalikan kartu ke harga beli.
- [ ] Penjualan: hanya unit Tersedia; harga di bawah minimum ditolak; pembeli tersimpan; unit jadi Terjual.
- [ ] Riwayat transaksi menampilkan total, pencarian, filter, dan detail dengan benar.
- [ ] Laporan laba berubah sesuai periode dan cocok dengan rumus.
- [ ] Data & sesi tetap ada setelah aplikasi ditutup paksa.

---

## 6. Masalah umum & solusinya

| Gejala | Penyebab & solusi |
|---|---|
| Play Protect: “Unsafe app blocked” / “Aplikasi tidak dikenal” | Wajar untuk APK debug di luar Play Store → **More details → Install anyway** |
| `App not installed` / `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Versi lama dengan tanda tangan berbeda → uninstall aplikasi lama dulu (data lama terhapus), lalu pasang lagi |
| `adb` tidak dikenali | Gunakan path lengkap `%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe` atau tambahkan ke `PATH` |
| Perangkat tidak muncul di `adb devices` | Pastikan emulator sudah selesai boot / di HP aktifkan USB debugging & izinkan komputer |
| Angka minimum berakhiran `…001` | Hasil resmi `ceil(hargaBeli × 1.10)` → perilaku benar |
| Hasil estimasi berbeda dari contoh | Umur dihitung dari tahun berjalan; tahun berjalan bisa berbeda dari 2026 |
| “Bulan ini” di Laporan kosong | Data contoh bertanggal Desember 2026; pilih **Semua waktu** atau **Tahun ini** sesuai tanggal perangkat |
| Lupa sandi email tidak ditemukan | Reset hanya untuk email yang terdaftar di perangkat tersebut (simulasi lokal, tanpa server email) |
| Data hilang setelah reinstall/clear data | Semua data lokal di perangkat; tidak ada backup/cloud |
| “Tidak ada stok siap dijual” | Semua unit sudah berstatus Terjual → tambah unit baru dulu |

## 7. Mengulang dari data bersih (opsional)

> **Peringatan:** langkah berikut menghapus seluruh akun, stok, dan transaksi di dalam aplikasi dan tidak dapat dibatalkan. Jangan lakukan di emulator yang datanya masih dipakai untuk screenshot/video.

- Dari HP: **Setelan → Aplikasi → BIKELY → Penyimpanan → Hapus data** (atau uninstall).
- Dari komputer (emulator):
  ```powershell
  $adb = "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe"
  & $adb shell pm clear com.example.jual_beli_motor_bekas
  ```
- Setelah bersih, aplikasi kembali ke layar Login tanpa akun; mulai lagi dari langkah 4.1 atau siapkan data seperti di bagian 2.

## 8. Mengisi data contoh untuk latihan/video (opsional)

1. **Daftar dealer** akun baru (mis. Admin BIKELY / BIKELY Motor / email Anda / sandi ≥ 8).
2. Tambah **Honda Vario 160**: 2022, 25.000 km, Baik, harga baru 20.000.000, harga beli 15.000.000 → simpan; lalu di Detail atur target harga jual `17000000`.
3. Tambah **Yamaha NMAX**: 2021, 22.000 km, Baik, harga baru 30.000.000, harga beli 21.000.000 → simpan.
4. Tambah **Suzuki Satria F150**: 2020, 35.000 km, Baik, harga baru 24.000.000, harga beli 13.500.000 → simpan; lalu **Jual unit ini** harga `16000000`, nama pembeli `Budi Santoso`.
5. Hasil akhir seharusnya sama dengan data contoh emulator di bagian 2 (Dasbor Rp36 jt, 2 tersedia, 1 terjual, laba Rp2,5 jt, 4 transaksi). Catat: tanggal transaksi mengikuti tanggal perangkat saat dibuat; jika bukan Desember 2026, gunakan periode **Semua waktu** di Laporan.
