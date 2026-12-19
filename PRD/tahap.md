Fase 1: Pembuatan PRD (Product Requirements Document)
Tujuan PRD adalah mengunci ruang lingkup agar proyek tidak melebar di tengah jalan. Buat file PRD.md di repositori GitHub dompetku berisi 5 bagian inti ini:

Problem Statement & Target Pengguna

Masalah: Mahasiswa sering lupa ke mana uangnya habis karena malas mencatat pengeluaran di aplikasi yang formnya terlalu panjang.

Target: Mahasiswa yang butuh pencatatan harian super cepat (≤ 3 detik) dan tahu sisa jatah uang makan/tugas minggu ini.

Fitur MVP (Wajib Ada di v1.0)

Autentikasi: Register, Login, Logout.

Quick-Add 3 Detik: Form ringkas (Nominal → Pilih Kategori Ikon → Simpan; tanggal otomatis hari ini).

Daftar & Filter Riwayat Transaksi (pemasukan/pengeluaran, filter per bulan/kategori).

Batas Anggaran Mingguan: Set limit (misal: Rp 150.000/minggu untuk Makan) + indikator warna otomatis (Hijau aman, Kuning ≥ 80%, Merah melebihi limit).

Ringkasan Saldo: Total Pemasukan, Total Pengeluaran, Sisa Saldo saat ini.

Grafik Tren Sederhana (misal: grafik batang pengeluaran 7 hari terakhir atau donat per kategori).

Edit & Hapus Transaksi (CRUD penuh).

Out of Scope (Ditunda ke v2.0)

Jangan kerjakan dulu: integrasi m-banking otomatis, scan struk OCR, fitur split bill teman, atau aplikasi Android native.

Non-Functional Requirements

Responsif: Nyaman dibuka lewat layar HP (mobile-first) maupun laptop.

Keamanan: Password di-hash, setiap query memakai prepared statement, dan pengguna hanya bisa melihat datanya sendiri.

Indikator Sukses (Success Metrics)

Waktu dari klik tombol + Catat sampai tersimpan ≤ 3 detik.

Saldo dan persentase anggaran terhitung akurat 100% tanpa perlu refresh manual.

Fase 2: Perancangan Database & Arsitektur Sistem
Sebelum menulis kode tampilan, rancang fondasi datanya agar tidak sering bongkar-pasang. Kamu bisa langsung merancangnya di DBX (MySQL) menggunakan 4 tabel inti:

users — Menyimpan akun pengguna.

id (PK, INT AUTO_INCREMENT), name, email (UNIQUE), password_hash, created_at

categories — Kategori pemasukan/pengeluaran (bisa bawaan sistem + buatan user).

id (PK), user_id (FK, nullable jika kategori default), name (Makan, Kos, Transport, Tugas, Uang Saku), type (ENUM('income','expense')), icon

transactions — Inti pencatatan kas.

id (PK), user_id (FK), category_id (FK), amount (DECIMAL/BIGINT — jangan pakai FLOAT untuk uang!), type (income/expense), note (VARCHAR pendek, opsional), tx_date (DATE), created_at

weekly_budgets — Batas anggaran per kategori per minggu.

id (PK), user_id (FK), category_id (FK), limit_amount, week_start_date (DATE)

Catatan Arsitektur: Gunakan stack yang paling cepat membuatmu selesai untuk v1—misalnya HTML + Tailwind CSS + JavaScript di frontend, lalu PHP (via FlyEnv) + MySQL (DBX) di backend. Pisahkan logika API/data ke folder terpisah dari file tampilan HTML/CSS agar rapi dan mudah dirawat.

Fase 3: Pembuatan Desain UI/UX (Mobile-First)
Karena aplikasi pencatat keuangan paling sering dibuka saat baru bayar di warung atau kasir, rancang tampilan HP dulu, baru sesuaikan untuk desktop.

Siapkan 4 halaman inti saja:

login.html / register.html — Form bersih tanpa distraksi.

index.html (Dashboard) — Kartu Saldo Utama, Status Budget Mingguan (progress bar berwarna), dan Floating Action Button (+) di kanan bawah untuk Quick-Add.

history.html (Riwayat) — Daftar transaksi dikelompokkan per tanggal, kotak pencarian catatan, dan filter kategori.

budgets.html (Anggaran) — Halaman untuk mengatur batas mingguan per kategori.

Desain Modal Quick-Add 3 Detik:

Fokus utama: input angka besar (numeric keyboard otomatis di HP lewat inputmode="numeric"), deretan tombol chip kategori sekali tap, catatan opsional, dan tombol Simpan.

Fase 4: Pembangunan Backend & Pengamanan Dasar
Kerjakan dari fitur yang paling berisiko ke yang paling mudah dengan urutan berikut:

Koneksi Database & Autentikasi:

Buat file koneksi terpusat (gunakan environment variable atau file config yang masuk .gitignore).

Hash password memakai password_hash($pass, PASSWORD_BCRYPT) atau PASSWORD_ARGON2ID dan verifikasi dengan password_verify().

Simpan sesi login di Session yang aman (HttpOnly, SameSite=Lax).

Endpoint CRUD Transaksi & Kalkulasi Saldo:

POST /transactions → Validasi input (amount > 0, type valid, tx_date valid), simpan ke DB.

GET /transactions → Ambil riwayat dengan filter bulan/kategori.

PUT /transactions/{id} & DELETE /transactions/{id} → Ubah/hapus data.

GET /dashboard/summary → Hitung total income, total expense, balance, serta total pengeluaran minggu ini dibanding weekly_budgets.

Checklist Keamanan Wajib (Latihan Cybersecurity Dasar):

Anti-SQL Injection: 100% query wajib menggunakan Prepared Statements (PDO di PHP).

Anti-IDOR: Pada setiap query SELECT, UPDATE, dan DELETE, selalu tambahkan klausa WHERE user_id = :current_user_id. Jangan percaya user_id yang dikirim dari form/URL.

Anti-XSS: Lakukan escape teks saat menampilkan note atau name ke HTML (htmlspecialchars di PHP atau textContent di JS).

Validasi Server-Side: Jangan hanya mengandalkan validasi required di HTML.

Fase 5: Integrasi Frontend & Interaktivitas
Sambungkan UI yang sudah dibuat dengan backend:

Gunakan fetch() (AJAX) pada modal Quick-Add agar setelah klik Simpan, modal tertutup mulus, saldo langsung ter-update, dan progress bar anggaran mingguan langsung berubah warna tanpa kedip refresh satu halaman penuh.

Tambahkan Chart.js (cukup via CDN) untuk menampilkan grafik tren pengeluaran 7 hari terakhir dan proporsi pengeluaran per kategori.

Buat Empty State yang jelas saat pengguna baru mendaftar dan belum punya transaksi (misal: teks "Belum ada catatan bulan ini. Tekan tombol + untuk mencatat pengeluaran pertamamu.").

Tambahkan toast feedback singkat saat data berhasil ditambah, diubah, atau dihapus.

Fase 6: Pengujian, Deployment & Dokumentasi Portofolio
Jangan berhenti saat aplikasi cuma "jalan di komputer sendiri":

Skenario Uji Manual (Edge Cases):

Coba masukkan nominal negatif, nol, atau huruf.

Buat 2 akun (Akun A dan Akun B), lalu coba akses/hapus ID transaksi Akun A dari sesi Akun B (harus ditolak).

Coba catat pengeluaran yang menembus 80% dan 100% batas mingguan—pastikan indikator Kuning dan Merah muncul akurat.

Uji tampilan di lebar layar HP (360px) dan laptop (1280px+).

Rapikan Repositori GitHub:

Buat commit rapi per fitur (feat: add quick-add transaction modal, fix: prevent negative amount input).

Sertakan file database/schema.sql (hanya struktur tabel + contoh kategori default, tanpa data pribadi) agar orang lain bisa mencoba proyekmu.

Tulis README.md berisi masalah yang diselesaikan, fitur utama, tangkapan layar tampilan HP/desktop, dan cara instalasi lokal.

Deployment (Opsional untuk Demo Publik):

Jika ingin bisa langsung dibuka dari HP di mana saja dan ditaruh sebagai tautan portofolio, kamu bisa deploy ke hosting PHP/MySQL gratis atau VPS murah (atau container Docker saat sudah lebih mahir nanti).
