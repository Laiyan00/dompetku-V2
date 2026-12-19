# Tahapan Pengembangan Aplikasi — DompetKu

Dokumen ini berisi panduan langkah demi langkah (*step-by-step*) untuk membangun aplikasi web pencatat keuangan mahasiswa **DompetKu** dari nol hingga siap digunakan dan dipublikasikan di GitHub.

| Informasi | Detail | 
| ----- | ----- | 
| **Nama Proyek** | DompetKu | 
| **Versi Target** | v2.0 (MVP) | 
| **Tech Stack** | HTML, Tailwind CSS, JavaScript, Chart.js, PHP (FlyEnv), MySQL (DBX) | 
| **Estimasi Waktu** | 3 Minggu | 

## Ringkasan Alur Kerja

1. **Fase 1:** Pembuatan PRD (*Product Requirements Document*)

2. **Fase 2:** Perancangan Database & Arsitektur Sistem

3. **Fase 3:** Pembuatan Desain UI/UX (*Mobile-First*)

4. **Fase 4:** Pembangunan Backend & Pengamanan Dasar

5. **Fase 5:** Integrasi Frontend & Interaktivitas

6. **Fase 6:** Pengujian, Dokumentasi & Publikasi GitHub

## Fase 1: Pembuatan PRD (*Product Requirements Document*)

Tujuan PRD adalah mengunci ruang lingkup agar proyek tidak melebar di tengah jalan. Buat file `PRD.md` di repositori GitHub berisi 5 bagian inti:

* \[ \] **Problem Statement & Target Pengguna**

  * *Masalah:* Mahasiswa sering lupa ke mana uangnya habis karena malas mencatat pengeluaran di aplikasi yang formnya terlalu panjang.

  * *Target:* Mahasiswa yang butuh pencatatan harian super cepat (`≤ 3 detik`) dan tahu sisa jatah uang makan/tugas minggu ini.

* \[ \] **Fitur MVP (Wajib Ada di v1.0)**

  * Autentikasi: Register, Login, Logout.

  * **Quick-Add 3 Detik**: Form ringkas (Nominal → Pilih Kategori Ikon → Simpan; tanggal otomatis hari ini).

  * Daftar & Filter Riwayat Transaksi (pemasukan/pengeluaran, filter per bulan/kategori).

  * **Batas Anggaran Mingguan**: Set limit (misal: Rp 150.000/minggu untuk Makan) + indikator warna otomatis (Hijau aman, Kuning ≥ 80%, Merah melebihi limit).

  * Ringkasan Saldo: Total Pemasukan, Total Pengeluaran, Sisa Saldo saat ini.

  * Grafik Tren Sederhana (pengeluaran 7 hari terakhir dan proporsi per kategori).

  * Edit & Hapus Transaksi (CRUD penuh).

* \[ \] **Out of Scope (Ditunda ke v2.0)**

  * Integrasi m-banking otomatis, scan struk OCR, fitur *split bill* teman, dan aplikasi Android native.

* \[ \] **Non-Functional Requirements**

  * *Responsif:* Nyaman dibuka lewat layar HP (`360px`) maupun laptop (`1280px+`).

  * *Keamanan:* Password di-*hash*, setiap query memakai *prepared statement*, dan pengguna hanya bisa melihat datanya sendiri.

* \[ \] **Indikator Sukses (*Success Metrics*)**

  * Waktu dari klik tombol `+ Catat` sampai tersimpan `≤ 3 detik`.

  * Saldo dan persentase anggaran terhitung akurat 100% tanpa perlu *refresh* manual.

## Fase 2: Perancangan Database & Arsitektur Sistem

Rancang fondasi data terlebih dahulu agar tidak sering bongkar-pasang di tengah pengerjaan. Buat database **`dompetku`** di MySQL (**DBX**) dengan **4 tabel inti**:

### 1. Tabel `users`

Menyimpan akun pengguna.

* `id` (PK, INT AUTO_INCREMENT)

* `name` (VARCHAR)

* `email` (VARCHAR, UNIQUE)

* `password_hash` (VARCHAR)

* `created_at` (TIMESTAMP)

### 2. Tabel `categories`

Kategori pemasukan/pengeluaran (bawaan sistem + buatan user).

* `id` (PK, INT AUTO_INCREMENT)

* `user_id` (FK, nullable untuk kategori default)

* `name` (VARCHAR — contoh: Makan, Kos, Transport, Tugas, Uang Saku)

* `type` (`ENUM('income', 'expense')`)

* `icon` (VARCHAR)

### 3. Tabel `transactions`

Inti pencatatan kas harian.

* `id` (PK, INT AUTO_INCREMENT)

* `user_id` (FK)

* `category_id` (FK)

* `amount` (`BIGINT` / `DECIMAL(12,2)` — **jangan gunakan `FLOAT` untuk uang**)

* `type` (`ENUM('income', 'expense')`)

* `note` (VARCHAR pendek, opsional)

* `tx_date` (DATE)

* `created_at` (TIMESTAMP)

### 4. Tabel `weekly_budgets`

Batas anggaran per kategori per minggu.

* `id` (PK, INT AUTO_INCREMENT)

* `user_id` (FK)

* `category_id` (FK)

* `limit_amount` (`BIGINT` / `DECIMAL(12,2)`)

* `week_start_date` (DATE)

> **Catatan Arsitektur:** Pisahkan file logika backend/API dari file tampilan frontend (HTML/Tailwind/JS) agar kode rapi, mudah dibaca, dan mudah dirawat.

## Fase 3: Pembuatan Desain UI/UX (*Mobile-First*)

Karena aplikasi pencatat keuangan paling sering dibuka dari HP saat baru bertransaksi, **rancang tampilan mobile terlebih dahulu**, baru sesuaikan untuk desktop.

* \[ \] **`login.html` / `register.html`** — Form bersih tanpa distraksi.

* \[ \] **`index.html` (Dashboard)** — Kartu Saldo Utama, Status Budget Mingguan (*progress bar* berwarna), dan **Floating Action Button (`+`)** di kanan bawah untuk *Quick-Add*.

* \[ \] **`history.html` (Riwayat)** — Daftar transaksi dikelompokkan per tanggal, kotak pencarian catatan, dan filter kategori.

* \[ \] **`budgets.html` (Anggaran)** — Halaman untuk mengatur batas mingguan per kategori.

* \[ \] **Modal Quick-Add 3 Detik** — Input angka besar (`inputmode="numeric"` agar keyboard angka otomatis muncul di HP), deretan chip kategori sekali tap, catatan opsional, dan tombol **Simpan**.

## Fase 4: Pembangunan Backend & Pengamanan Dasar

Kerjakan secara berurutan dari fitur yang paling berisiko ke yang paling mudah:

### 1. Koneksi Database & Autentikasi

* \[ \] Buat file koneksi database terpusat (simpan kredensial di file konfigurasi yang masuk `.gitignore`).

* \[ \] *Hash* password memakai `password_hash($pass, PASSWORD_BCRYPT)` atau `PASSWORD_ARGON2ID` dan verifikasi dengan `password_verify()`.

* \[ \] Simpan sesi login di **Session** yang aman (`HttpOnly`, `SameSite=Lax`).

### 2. Endpoint CRUD Transaksi & Kalkulasi Saldo

* \[ \] `POST /transactions` → Validasi input (`amount > 0`, `type` valid, `tx_date` valid), simpan ke database.

* \[ \] `GET /transactions` → Ambil riwayat dengan filter bulan/kategori.

* \[ \] `PUT /transactions/{id}` & `DELETE /transactions/{id}` → Ubah/hapus data transaksi.

* \[ \] `GET /dashboard/summary` → Hitung total `income`, total `expense`, `balance`, serta total pengeluaran minggu ini dibanding `weekly_budgets`.

### 3. Checklist Keamanan Wajib

* \[ \] **Anti-SQL Injection:** 100% query wajib menggunakan *Prepared Statements* (PDO di PHP).

* \[ \] **Anti-IDOR:** Pada setiap query `SELECT`, `UPDATE`, dan `DELETE`, selalu tambahkan klausa `WHERE user_id = :current_user_id`. Jangan percaya `user_id` dari form/URL.

* \[ \] **Anti-XSS:** Lakukan *escape* teks saat menampilkan `note` atau `name` ke HTML (`htmlspecialchars` di PHP atau `textContent` di JS).

* \[ \] **Validasi Server-Side:** Jangan hanya mengandalkan validasi `required` di HTML.

## Fase 5: Integrasi Frontend & Interaktivitas

Sambungkan tampilan UI yang sudah dibuat dengan backend:

* \[ \] Gunakan `fetch()` (AJAX) pada modal **Quick-Add** agar saldo dan *progress bar* anggaran mingguan langsung ter-update tanpa *refresh* satu halaman penuh.

* \[ \] Tambahkan **Chart.js** (via CDN) untuk grafik batang tren pengeluaran 7 hari terakhir dan grafik donat proporsi per kategori.

* \[ \] Buat **Empty State** yang jelas untuk pengguna baru yang belum punya transaksi.

* \[ \] Tambahkan notifikasi **Toast** singkat setiap kali data berhasil ditambah, diubah, atau dihapus.

## Fase 6: Pengujian, Dokumentasi & Publikasi GitHub

### 1. Skenario Uji Manual (*Edge Cases*)

* \[ \] Coba masukkan nominal negatif, nol, atau huruf (harus ditolak).

* \[ \] Buat 2 akun (Akun A dan Akun B), lalu coba akses/hapus ID transaksi Akun A dari sesi Akun B (harus ditolak).

* \[ \] Catat pengeluaran yang menembus 80% dan 100% batas mingguan — pastikan indikator Kuning dan Merah muncul akurat.

* \[ \] Uji tampilan di layar HP (`360px`) dan laptop (`1280px+`).

### 2. Rapikan Repositori GitHub

* \[ \] Gunakan pesan *commit* yang rapi per fitur (contoh: `feat: add quick-add transaction modal`, `fix: prevent negative amount input`).

* \[ \] Sertakan file `database/schema.sql` (struktur tabel + kategori default, **tanpa** data pribadi).

* \[ \] Lengkapi `README.md` berisi masalah yang diselesaikan, fitur utama, tangkapan layar aplikasi, dan cara instalasi lokal.

## Jadwal Eksekusi 3 Minggu

| Minggu | Fokus Utama | Target Selesai | 
| ----- | ----- | ----- | 
| **Minggu 1** | Fondasi & UI | `PRD.md` selesai, tabel `dompetku` dibuat di DBX, dan UI statis 4 halaman + modal Quick-Add siap. | 
| **Minggu 2** | Backend & Keamanan | Koneksi DB, login/register, CRUD transaksi, filter, serta validasi *prepared statements* & *anti-IDOR*. | 
| **Minggu 3** | Integrasi & Rilis | `fetch()` tanpa *refresh*, peringatan budget mingguan, grafik Chart.js, uji 2 akun, dan rapikan `README.md`. | 
