# Arsitektur Sistem — DompetKu (`dompetku-V2`)

Dokumen ini menjelaskan cetak biru teknis aplikasi **DompetKu**: bagaimana antarmuka pengguna (`public/`), API server (`api/`), dan database (`dompetku_v2`) saling terhubung serta aturan keamanan yang wajib diterapkan.

| Atribut | Detail |
|---|---|
| **Nama Proyek** | DompetKu (`dompetku-V2`) |
| **Versi Arsitektur** | v1.0 (MVP) |
| **Frontend** | HTML5, Tailwind CSS, JavaScript (ES6+), Chart.js |
| **Backend** | PHP 8.x (PDO) via FlyEnv |
| **Database** | MySQL (`dompetku_v2`) via DBX |
| **Format Data** | JSON (UTF-8) |

---

## 1. Gambaran Alur Sistem

Browser pengguna **tidak pernah** mengakses database MySQL secara langsung. Seluruh permintaan data melewati endpoint PHP di folder `api/` yang memvalidasi sesi login, memeriksa input, lalu mengembalikan respons dalam format JSON.

```text
[ Browser (HP / Desktop) ]
        │  HTML + Tailwind + JS (`public/`)
        │  fetch() + JSON + Cookie Session
        ▼
[ Web Server & API (FlyEnv) ]
        │  PHP 8.x + PDO (`api/`)
        │  Validasi input • Cek Session • Anti-IDOR
        ▼
[ MySQL Database (DBX) ]
           Database: `dompetku_v2`
           Tabel: users, categories, transactions, weekly_budgets
