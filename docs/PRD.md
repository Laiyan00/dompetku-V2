# Product Requirements Document (PRD) — DompetKu-V2

| Atribut | Detail |
|---|---|
| **Nama Produk** | DompetKu |
| **Versi** | v2.0 (MVP) |
| **Pemilik Proyek** | Muhammad Mahlayan (NPM: 264311049 / Kelas: 1B/TRPL) |
| **Status** | Draft Siap Eksekusi |
| **Tanggal** | 19 Desember 2026 |
| **Tech Stack** | HTML, Tailwind CSS, JavaScript, Chart.js, PHP (FlyEnv), MySQL (DBX) |

---

## 1. Latar Belakang & Rumusan Masalah
Banyak mahasiswa baru menyadari saldo mereka menipis di akhir bulan tanpa tahu ke mana sebagian besar uangnya terpakai. Penyebab utamanya bukan kurangnya niat mencatat, melainkan **hambatan pencatatan (*friction*)**: *spreadsheet* terasa merepotkan saat dibuka di HP, sementara banyak aplikasi keuangan memuat terlalu banyak kolom dan fitur yang tidak dibutuhkan sehari-hari. Akibatnya, anggaran makan, kos, transport, dan kebutuhan kuliah sering tercampur.

## 2. Tujuan Produk & Indikator Sukses
Tujuan utama DompetKu v1.0 adalah menyediakan alat pencatatan kas harian yang cepat, akurat, dan aman.

**Indikator Sukses (*Success Metrics*):**
- Waktu rata-rata mencatat satu transaksi (*tap* tombol `+` → pilih kategori → simpan) **≤ 3 detik**.
- Kalkulasi total pemasukan, total pengeluaran, sisa saldo, dan persentase anggaran mingguan **akurat 100%** sesuai data database.
- Seluruh fungsi inti (login, CRUD transaksi, filter, budget mingguan) berjalan lancar tanpa *error* di layar HP (`360px`) maupun desktop (`1280px+`).
- Pengguna A tidak dapat membaca, mengubah, atau menghapus data milik pengguna B (lulus uji *anti-IDOR*).

## 3. Target Pengguna
- **Pengguna Utama:** Mahasiswa yang menerima uang saku bulanan/mingguan dan membutuhkan cara praktis memantau sisa jatah pengeluaran harian lewat ponsel maupun laptop.
- **Skenario Utama:** Membuka DompetKu tepat setelah membayar makan siang atau membeli kebutuhan tugas, mencatat nominal dalam beberapa detik, lalu melihat apakah jatah makan minggu ini masih aman.

## 4. Ruang Lingkup Fitur

### 4.1. In-Scope — Fitur MVP (v1.0)
| ID | Fitur | Deskripsi | Prioritas |
|---|---|---|---|
| F-01 | **Autentikasi Akun** | Register, Login, dan Logout berbasis sesi aman (*bcrypt/Argon2id*). | Wajib (P0) |
| F-02 | **Quick-Add 3 Detik** | Modal input ringkas: nominal (`inputmode="numeric"`), jenis (Masuk/Keluar), chip kategori sekali tap, catatan opsional, dan tanggal otomatis hari ini. | Wajib (P0) |
| F-03 | **Ringkasan Saldo (Dashboard)** | Kartu total saldo saat ini, total pemasukan bulan berjalan, dan total pengeluaran bulan berjalan. | Wajib (P0) |
| F-04 | **Riwayat & Filter Transaksi** | Daftar transaksi terkelompok per tanggal dengan fitur pencarian catatan serta filter berdasarkan bulan, jenis, dan kategori. | Wajib (P0) |
| F-05 | **Edit & Hapus Transaksi** | Kemampuan memperbaiki nominal/kategori/catatan atau menghapus transaksi yang salah catat, langsung memperbarui saldo. | Wajib (P0) |
| F-06 | **Batas Anggaran Mingguan** | Pengaturan limit pengeluaran mingguan per kategori dengan *progress bar* berwarna otomatis: **Hijau** (< 80%), **Kuning** (80–99%), **Merah** (≥ 100%). | Wajib (P0) |
| F-07 | **Grafik Tren Pengeluaran** | Visualisasi pengeluaran 7 hari terakhir (grafik batang) dan proporsi per kategori (grafik donat) menggunakan Chart.js. | Tinggi (P1) |

### 4.2. Out-of-Scope (Ditunda ke v2.0+)
- Sinkronisasi otomatis dengan mutasi m-banking atau e-wallet.
- Pemindaian struk belanja otomatis (*OCR*).
- Fitur patungan (*split bill*) antar akun teman.
- Ekspor laporan PDF/Excel otomatis dan notifikasi *push* native.

## 5. User Stories Utama
1. *Sebagai mahasiswa*, saya ingin mendaftar dan masuk dengan akun pribadi agar catatan keuangan saya tidak tercampur dengan orang lain.
2. *Sebagai mahasiswa*, saya ingin mencatat pengeluaran hanya dengan mengetik nominal dan mengetuk satu ikon kategori agar saya tetap konsisten mencatat setiap hari.
3. *Sebagai mahasiswa*, saya ingin menetapkan batas anggaran makan per minggu dan melihat perubahan warna indikator agar saya tahu kapan harus mulai berhemat.
4. *Sebagai mahasiswa*, saya ingin memfilter dan mencari transaksi lama agar saya bisa mengevaluasi pos pengeluaran terbesar bulan ini.
5. *Sebagai mahasiswa*, saya ingin mengedit atau menghapus transaksi yang salah input agar saldo saya selalu sesuai dengan uang asli.

## 6. Struktur Data (Database MySQL — `dompetku`)
- **`users`**: `id` (PK), `name`, `email` (UNIQUE), `password_hash`, `created_at`
- **`categories`**: `id` (PK), `user_id` (FK, nullable untuk kategori bawaan), `name`, `type` (`income`/`expense`), `icon`
- **`transactions`**: `id` (PK), `user_id` (FK), `category_id` (FK), `amount` (`BIGINT` / `DECIMAL(12,2)` — hindari `FLOAT`), `type` (`income`/`expense`), `note` (`VARCHAR(150)`), `tx_date` (`DATE`), `created_at`
- **`weekly_budgets`**: `id` (PK), `user_id` (FK), `category_id` (FK), `limit_amount`, `week_start_date` (`DATE`)

## 7. Kebutuhan Non-Fungsional & Keamanan
1. **Responsivitas (*Mobile-First*):** Tata letak dioptimalkan untuk layar smartphone (`360px`) dengan tombol mengambang (`+`) di kanan bawah, serta tetap rapi di desktop (`1280px+`).
2. **Keamanan Aplikasi:**
   - Seluruh kata sandi disimpan dalam bentuk *hash* (`password_hash()` dengan bcrypt/Argon2id).
   - Semua query SQL wajib menggunakan **Prepared Statements (PDO)** untuk mencegah *SQL Injection*.
   - Setiap query baca/ubah/hapus transaksi dan anggaran wajib memfilter `WHERE user_id = :current_user_id` untuk mencegah **IDOR**.
   - Semua teks input pengguna (`name`, `note`) di-*escape* sebelum dirender untuk mencegah **XSS**.
   - Validasi input (`amount > 0`, tipe valid, tanggal valid) wajib dijalankan di sisi server, bukan hanya di HTML.
3. **Kegunaan & State:** Menampilkan *empty state* yang jelas untuk pengguna baru serta notifikasi *toast* singkat setiap kali data ditambah, diubah, atau dihapus.

## 8. Rencana Tahapan (Milestone 3 Minggu)
- **Minggu 1 (Fondasi & UI):** Finalisasi `PRD.md`, eksekusi skema database `dompetku` di DBX, dan pembuatan 4 halaman UI statis (`login`, `dashboard`, `history`, `budgets`) beserta modal Quick-Add.
- **Minggu 2 (Backend & Keamanan):** Konfigurasi koneksi DB + FlyEnv, autentikasi sesi aman, endpoint CRUD transaksi, filter, serta validasi *prepared statements* & *anti-IDOR*.
- **Minggu 3 (Integrasi & Uji):** Integrasi `fetch()` agar UI ter-update tanpa *refresh*, grafik Chart.js, peringatan warna budget mingguan, pengujian 2 akun berbeda, serta dokumentasi `README.md` di GitHub.

