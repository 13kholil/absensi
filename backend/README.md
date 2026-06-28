# Backend Server - Aplikasi Absensi Kantor

Backend server untuk aplikasi absensi kantor menggunakan Node.js dan Express.

## Setup

1. Install dependensi:
   ```bash
   npm install
   ```

2. Buat file `.env` di root direktori backend dengan konfigurasi berikut:
   ```
   PORT=3000
   DB_HOST=localhost
   DB_USER=postgres
   DB_PASSWORD=postgres
   DB_NAME=attendance_db
   DB_PORT=5432
   JWT_SECRET=your-secret-key
   ```

3. Jalankan server:
   ```bash
   node src/app.js
   ```

## Struktur Direktori

- `src/`: Kode sumber backend.
  - `app.js`: Entry point aplikasi.
  - `routes/`: Definisi route.
  - `models/`: Model database.
  - `config/`: Konfigurasi aplikasi.
  - `utils/`: Utilitas dan helper.