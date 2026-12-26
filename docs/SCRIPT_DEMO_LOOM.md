# Naskah Teleprompter Video Demo Loom — BIKELY

> **Target durasi: 4:30–4:50** (batas video gratis Loom = 5 menit). Resolusi 1080p, **Screen + microphone**.
> Rekam dengan sumber **Full screen** (bukan satu jendela) supaya perpindahan dari emulator ke VS Code/terminal ikut terekam.

## A. Persiapan sebelum menekan Record (5 menit)

1. **Jalankan emulator/HP dengan APK final** (`BIKELY.apk`), sudah login, dan berada di **Dasbor**.
2. Pastikan data contoh masih utuh (jika sudah diubah saat uji coba, lihat bagian F untuk penyesuaian):

   | Unit | Detail | Status |
   |---|---|---|
   | **Honda Vario 160** | 2022 · 25.000 km · Baik · harga baru Rp20 jt · beli Rp15 jt · target **Rp17 jt** | Tersedia |
   | **Yamaha NMAX** | 2021 · 22.000 km · Baik · harga baru Rp30 jt · beli Rp21 jt | Tersedia |
   | **Suzuki Satria F150** | 2020 · 35.000 km · Baik · harga baru Rp24 jt · beli Rp13,5 jt · terjual Rp16 jt ke "Budi Santoso" | Terjual |

   Dasbor: nilai stok berjalan **Rp36 jt**, 2 unit tersedia, 1 terjual, laba terealisasi **Rp2,5 jt**, 4 transaksi.
3. **VS Code** sudah terbuka:
   - Tab 1: `lib/logic/valuation.dart` — terlihat baris 30: `return (buyPrice * 1.10).ceil();`
   - Tab 2: `test/valuation_test.dart` — terlihat baris 21–23:
     ```dart
     test('harga jual tepat pada batas minimum diterima', () {
       expect(Valuation.isSaleAllowed(buyPrice: 10000000, salePrice: 11000000), true);
     });
     ```
4. **Terminal** VS Code sudah berada di folder `jual_beli_motor_bekas` dan pernah menjalankan `flutter test` minimal sekali (agar kompilasi berikutnya cepat).
5. **Loom**: pilih **Screen + camera** (opsional) → **Full screen** → Mic ON. Aktifkan *Do Not Disturb* di Windows agar notifikasi tidak muncul.
6. Lakukan **uji rekam 15–20 detik** (bicara + tunjuk layar), hentikan, pastikan suara dan teks terbaca; hapus rekaman uji.
7. Letakkan kursor di emulator siap di Dasbor. **Mulai rekam.**

## B. Naskah utama (4:45)

> Ucapkan teks dalam tanda kutip **apa adanya** dengan tempo santai. Teks miring = catatan aksi, jangan dibaca.

### 1. Pembuka — 0:00–0:15 (15 detik)

*Di layar: jendela emulator menampilkan Dasbor BIKELY yang sudah login.*

> “Halo, saya **I Putu Hendrika Sastra Wiguna**, NIM **2401020093**. Ini demo aplikasi **BIKELY** untuk UAS Pemrograman Mobile: Flutter dan Dart 3, memakai **Provider** sebagai state management, **sqflite** untuk penyimpanan lokal, dan seluruh kode ada di github.com/dktu01/jual-beli-motor-bekas.”

### 2. Dasbor — 0:15–0:40 (25 detik)

*Aksi: tunjuk kartu NILAI STOK BERJALAN → kartu Unit tersedia / Unit terjual / Laba terealisasi → daftar aktivitas terbaru.*

> “Di Dasbor, nilai stok berjalan **Rp36 juta**, dijumlah dari harga beli unit berstatus Tersedia. Ada dua unit tersedia, satu unit terjual, dan laba terealisasi **Rp2,5 juta**. Akun dan sesi login juga tersimpan lokal, dengan kata sandi di-hash memakai **PBKDF2-HMAC-SHA256**.”

### 3. Stok & Detail unit — 0:40–1:05 (25 detik)

*Aksi: tap tab **Stok** → geser sebentar daftar kartu & chip filter → tap kartu **Honda Vario 160 · 2022** → tampilkan spesifikasi, card **HARGA & TARGET** (harga beli, harga jual minimum, target).*

> “Tab Stok berisi pencarian, filter status, dan kartu unit. Kartu memakai target harga jual jika sudah ditetapkan; jika belum, memakai harga beli. Saya buka **Honda Vario**: ada spesifikasi, harga beli dealer **Rp15 juta**, harga jual minimum **Rp16.500.001**, dan target harga jual **Rp17 juta**.”

### 4. CRUD + validasi form — 1:05–1:50 (45 detik)

*Aksi (cepat, jeda narasi saat mengetik):*
1. *Back ke Stok → tap **Tambah unit**.*
2. *Langsung scroll ke bawah → tap **Simpan pembelian**.*
3. *Scroll ke atas perlahan agar pesan error di Merek, Tipe, Tahun, Kilometer, Harga baru, Harga beli terlihat di kamera.*
4. *Isi: Merek `Yamaha` · Tipe / model `Mio` · Tahun `2020` · Kilometer `30000` (Kondisi biarkan **Baik**) → scroll ke Harga → Harga baru `18000000` · Harga beli dealer `9000000` → tunjuk kartu taksiran read-only di bawah harga.*
5. *Scroll → tap **Simpan pembelian** → tunggu kembali ke daftar Stok.*
6. *Tap kartu **Yamaha Mio** → scroll → tap **Hapus unit** → dialog → tap **Hapus unit** lagi.*

> “Untuk CRUD, saya tambah unit lalu langsung Simpan tanpa mengisi apa pun. Muncul pesan validasi di setiap kolom. Saya isi data contoh: Yamaha Mio 2020, tiga puluh ribu kilometer, kondisi Baik, harga baru delapan belas juta, harga beli sembilan juta. Taksiran di form hanya informasi, tidak mengisi harga beli. Simpan. Unit masuk stok dan transaksi pembelian tercatat otomatis. Saya buka unitnya, lalu hapus dengan dialog konfirmasi.”
>
> *(Setelah unit terhapus, sambil kembali ke tab Stok)* “Create, Read, Delete selesai. Update pada data Motor saya lakukan lewat target harga jual.”

### 5. Estimasi harga read-only — 1:50–2:20 (30 detik)

*Aksi: tap tab **Lainnya** → tap **Estimasi harga** → dropdown **Gunakan data unit (opsional)** → pilih **Honda Vario 160 · 2022** → hasil **Rp12.000.000** muncul → scroll ke **RINCIAN PERHITUNGAN** (tunjukkan beberapa baris) → tombol back.*

> “Lainnya, Estimasi harga. Saya pilih Honda Vario dari data unit. Hasil estimasi **Rp12 juta**, lengkap dengan rincian: penyusutan sepuluh persen per tahun, maksimal tujuh puluh persen; kilometer wajar sama dengan umur dikali sepuluh ribu; penalti seratus ribu rupiah per seribu kilometer berlebih; penyesuaian kondisi Baik, Sedang, atau Buruk; lalu dibulatkan ke lima puluh ribu terdekat. Layar ini **read-only**: tidak menyimpan data dan tidak mengisi target secara otomatis.”

### 6. Target harga jual manual — 2:20–2:50 (30 detik)

*Aksi: tap tab **Stok** → tap kartu **Honda Vario 160 · 2022** → di card HARGA & TARGET tap **Ubah target harga jual** (jika belum ada target: **Atur target harga jual**) → dialog terisi `17000000`:*
1. *Hapus isi kolom, ketik `16000000` → tap **Simpan target** → error merah: “Target harga jual minimal Rp16.500.001 (110% harga beli dealer).”*
2. *Hapus isi, ketik `17000000` → tap **Simpan target** → snackbar “Target harga jual disimpan: Rp17.000.000.”, badge **Target ditetapkan** muncul.*

> “Kembali ke Detail Honda. Saya atur target harga jual secara manual. Nilai di bawah minimum ditolak dengan pesan yang jelas: minimal **Rp16.500.001**. Saya isi **Rp17 juta**, lalu simpan. Muncul konfirmasi dan badge **Target ditetapkan**. Kartu stok kini memakai target ini, dan harga beli tidak berubah.”

### 7. Penjualan baru — 2:50–3:20 (30 detik)

*Aksi: scroll ke aksi unit → tap **Jual unit ini** → form **Penjualan baru** terbuka dengan Honda terpilih dan Harga jual terisi `17000000` → scroll ke **Nama pembeli (opsional)**, ketik `Sari Dewi` → tutup keyboard → scroll sampai terlihat **RINGKASAN UNIT** (laba kotor Rp2.000.000 · margin 11,8%) → tap **Simpan penjualan** → dialog konfirmasi **Simpan penjualan** → tap **Simpan penjualan** lagi → kembali ke Detail dengan status **Terjual**.*

> “Jual unit ini. Harga jual terisi dari target dan tetap bisa diubah. Saya isi nama pembeli, **Sari Dewi**. Ringkasan laba kotor langsung terhitung: **dua juta rupiah**, margin **sebelas koma delapan persen**. Simpan penjualan. Unit berubah menjadi Terjual, dan transaksinya tercatat di riwayat.”

### 8. Transaksi & Laporan laba — 3:20–3:50 (30 detik)

*Aksi: back ke Stok → tap tab **Transaksi** → tunjuk 3 kartu total & chip filter → ketik `zzz` di kolom pencarian sampai muncul **“Tidak ada transaksi yang cocok”**, lalu hapus lagi (tekan ✕/backspace sampai daftar kembali) → tap tab **Lainnya** → tap **Laporan laba** → tunjuk hero laba kotor + KPI + grafik 6 bulan → buka dropdown **Periode laporan**, pilih **Semua waktu**, lalu kembali ke **Bulan ini** (jika waktu mepet: cukup pilih satu periode lain).*

> “Tab Transaksi menampilkan total penjualan, total pembelian, laba terealisasi, pencarian, dan filter. Pencarian tanpa hasil menampilkan state kosong, sedangkan state memuat dan error memakai komponen bersama di folder widgets. Lalu Lainnya, Laporan laba. Saya bisa ganti periode: Bulan ini, Tiga bulan terakhir, Tahun ini, atau Semua waktu. Semua angka, KPI, grafik enam bulan, dan rincian dihitung oleh fungsi murni **buildProfitReport** di folder logic, bukan di widget.”

### 9. Demo ubah satu aturan + unit test — 3:50–4:30 (40 detik)

*Aksi (Alt+Tab ke VS Code):*
1. *Fokus ke `valuation.dart`, ubah `1.10` → `1.15` (baris 30). Simpan (Ctrl+S).*
2. *Fokus terminal, jalankan:*
   ```powershell
   flutter test test/valuation_test.dart
   ```
   *Tunggu sampai muncul **1 test gagal**: “harga jual tepat pada batas minimum diterima”.*
3. *Fokus ke `valuation_test.dart`, ubah `11000000` → `11500000` (baris 22). Simpan.*
4. *Jalankan lagi `flutter test test/valuation_test.dart` → **All tests passed!**.*
5. *Kembalikan: `1.15` → `1.10` di `valuation.dart`, dan `11500000` → `11000000` di `valuation_test.dart`. Simpan keduanya.*
6. *Jalankan sekali lagi `flutter test test/valuation_test.dart` → hijau.*

> “Terakhir, simulasi pertanyaan dosen: saya ubah aturan harga jual minimum di `valuation.dart` dari satu koma sepuluh menjadi **satu koma lima belas**. Saya jalankan flutter test untuk valuation test. Test batas minimum gagal. Saya sesuaikan ekspektasinya ke **sebelas koma lima juta**, jalankan ulang, dan lulus. Saya kembalikan ke satu koma sepuluh, dan test hijau kembali. Aturan bisnis terisolasi di kelas Valuation, dan UI memakai fungsi yang sama.”

### 10. Penutup — 4:30–4:45 (15 detik)

*Aksi: Alt+Tab kembali ke emulator (Dasbor) lalu tersenyum ke kamera.*

> “Semua fitur wajib sudah didemonstrasikan: lebih dari empat layar yang saling terhubung, model fromMap dan toMap, SQLite, CRUD dengan validasi, Provider, logika yang terpisah dari UI, tampilan kosong, memuat, dan error, serta **enam puluh dua pengujian** yang lulus. Terima kasih.”

**Total: 4 menit 45 detik** (buffer 15 detik sebelum batas 5 menit Loom).

## C. Jika waktu mepet / terlewat

- **Patokan keras:** pukul **3:50** harus sudah mulai Alt+Tab ke VS Code. Jika belum, lewati penggantian periode di Laporan (cukup tunjuk halaman Laporan laba ±5 detik) dan langsung Alt+Tab.
- Jangan melewati: simpan unit + hapus, estimasi read-only, validasi target, simpan penjualan, Laporan laba, dan demo ubah aturan + test.
- Jika setelah selesai ternyata durasi > 5:00 dan Loom memotong: rekam ulang dengan bagian 4 (pengetikan data unit) dipercepat — isi dulu 2 kolom sebelum mulai merekam tidak disarankan; lebih baik potong penjelasan Dasbor.
- Jangan hentikan rekaman di tengah; hentikan setelah penutup.

## D. Setelah rekaman

1. Di Loom, tunggu video selesai diunggah → klik **Copy link** (bentuknya `https://www.loom.com/share/...`).
2. Kirim tautan ke saya untuk ditempel ke `README.md`, atau edit sendiri baris **Video demo Loom** di tabel Identitas README lalu:
   ```powershell
   git add README.md
   git commit -m "Tambah link video demo Loom"
   git push
   ```
3. **Pastikan file terlindungi kembali seperti semula** sebelum commit:
   ```powershell
   git diff --stat -- lib/logic/valuation.dart test/valuation_test.dart
   ```
   Output harus **kosong**. Jika ada perubahan tertinggal, kembalikan manual (`1.15` → `1.10`, `11500000` → `11000000`).
4. Cek ulang: `flutter test test/valuation_test.dart` → 7 test lulus.

## E. Kalau ingin rekam ulang (take 2)

- Jika salah bicara di tengah: berhenti, hapus rekaman, ulangi dari awal (lebih rapi daripada menambal).
- Jika lupa langkah: lihat ringkasan urutan di bawah ini.

**Ringkasan alur layar:**
`Dasbor → Stok → Detail Honda → [Tambah unit → validasi → isi → Simpan → buka Yamaha Mio → Hapus] → Lainnya → Estimasi harga (pilih Honda) → Stok → Detail Honda → Ubah target (16 jt → error → 17 jt → simpan) → Jual unit ini → isi nama pembeli → Simpan penjualan → Transaksi → Lainnya → Laporan laba → VS Code (1.10→1.15, test, 11000000→11500000, test, kembalikan, test) → Dasbor → selesai.`

## F. Jika data awal berbeda

- **Honda Vario sudah terjual / tidak ada:** gunakan **Yamaha NMAX** sebagai unit demo. Di Detail, catat harga beli dan harga jual minimum yang tertera, lalu sesuaikan angka yang diucapkan. Untuk target, isi angka di bawah teks bantuan “Minimal Rp… (110% harga beli dealer)” agar memicu error, lalu simpan target ≥ batas tersebut (mis. `23500000`).
- **Data kosong / instalasi baru:** siapkan dulu data mengikuti `docs/ALUR_UJI_APK.md` bagian E–G (daftar akun, tambah Honda Vario dengan harga beli `15000000`, jual Suzuki Satria Rp16.000.000 ke “Budi Santoso”, pasang target Honda `17000000`), baru mulai merekam.
- **Tahun berjalan bukan 2026:** angka taksiran di form bisa berbeda; narasi tidak menyebut angka taksiran sehingga tetap aman. Teks error target tetap mengikuti harga beli Honda.

## G. Daftar fitur wajib yang ditunjukkan di video

| Ketentuan UAS | Segmen |
|---|---|
| Flutter stable + Dart 3 | 1 & 9 |
| ≥ 4 layar saling terhubung (Navigator) | Login (kondisi awal) → Dasbor → Stok → Detail → Pembelian → Estimasi → Penjualan → Transaksi → Laporan |
| Model data `fromMap`/`toMap` | 1 (disebut) & kode `lib/models/` |
| Penyimpanan lokal persisten (sqflite) | 2 (SQLite, data tetap setelah aplikasi ditutup) |
| CRUD entitas utama | 4 (Create, Read, Delete) + 6 (Update target harga jual via Detail Unit) |
| Validasi form + pesan error | 4 (form pembelian) & 6 (dialog target) |
| State management Provider | 1 |
| Logika dipisah dari UI (`models`, `logic`/`services`, `screens`, `widgets`) | 8 & 9 |
| Aturan bisnis sebagai kelas Dart biasa + ≥ 5 unit test | 5 & 9 |
| Tampilan kosong, memuat, error | 10 (disebut); komponen `state_views.dart` |
| `flutter analyze` bersih | Disebut di penutup bila ingin menambah |

## H. Antisipasi tanya jawab tatap muka

| Pertanyaan | Jawaban singkat |
|---|---|
| Kenapa lupa kata sandi bisa reset tanpa email? | Aplikasi tanpa backend; reset adalah simulasi lokal yang memverifikasi email terdaftar di perangkat lalu mengganti hash sandi. |
| Kenapa target harga terpisah dari estimasi? | Estimasi bersifat read-only (kalkulator); target harga adalah keputusan manual dealer, disimpan di kolom `target_price` (nullable). |
| Kenapa `targetPrice` nullable? | Unit lama/baru boleh belum punya target; kartu memakai `targetPrice ?? buyPrice`. |
| Di mana validasi akhir penjualan? | `DealerProvider.sellMotor` memanggil `Valuation.isSaleAllowed`; form hanya validasi awal. |
| Bagaimana migrasi database? | `dealer_motor.db` v1 → v2 dengan `ALTER TABLE motors ADD COLUMN target_price INTEGER` (aditif; data lama aman). |
| Kalau harga beli unit terjual diubah? | Laporan dihitung read-only dari harga beli saat ini, sehingga laba berubah retroaktif (ada peringatan di form ubah unit). |
| Kenapa ada `dealer_metrics.dart` dan `estimation_breakdown.dart`? | Memisahkan perhitungan tampilan dari widget; nilai estimasi akhir tetap dari `Valuation.estimate`. |
| Apakah `valuation.dart` diubah dari spesifikasi? | Tidak; file dilindungi, masih sama dengan commit awal. Demo perubahan tadi hanya sementara lalu dikembalikan. |
| Bagaimana kata sandi disimpan? | Hash PBKDF2-HMAC-SHA256 (10.000 iterasi) dengan salt acak 16 byte di `dealer_auth.db`. |
