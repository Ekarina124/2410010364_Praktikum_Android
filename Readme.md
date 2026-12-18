# App Akademik — Flutter & Laravel REST API

Aplikasi mobile berbasis **Flutter** (dengan state management **GetX**) yang terintegrasi dengan backend **Laravel REST API** untuk mengelola data akademik (**Mahasiswa** dan **Mata Kuliah**) serta pembuatan laporan dalam format **PDF**.

---

## Fitur Utama

### 1. Manajemen Data Mahasiswa (Pertemuan I – II)
* **Read:** Menampilkan daftar mahasiswa (`NPM`, `Nama`, `Email`, `Tempat Lahir`, `Tanggal Lahir`, `Jenis Kelamin`).
* **Create:** Menambahkan data mahasiswa baru ke database melalui API.
* **Update:** Mengubah data mahasiswa yang sudah tersimpan.
* **Delete:** Menghapus data mahasiswa beserta pembaruan tampilan secara reaktif.

### 2. Manajemen Data Mata Kuliah & Report PDF (Pertemuan III)
* **CRUD Mata Kuliah:** Tambah, lihat, ubah, dan hapus data mata kuliah (`Kode`, `Nama Mata Kuliah`, `SKS`, `Semester`).
* **Cetak / Simpan Laporan PDF:** Ekspor daftar mata kuliah ke dalam dokumen tabel PDF menggunakan package `pdf` dan `printing`.

---

## Teknologi & Package yang Digunakan

### Frontend (Flutter)
* **Flutter SDK** (`^3.10.7`)
* `get` — State management & navigasi
* `http` & `dio` — Komunikasi HTTP dengan REST API Laravel
* `pdf` & `printing` — Pembuatan dan pratinjau/cetak laporan PDF

### Backend (Laravel)
* **Laravel** (RESTful API Resource)
* **MySQL** (Database `mahasiswa-api`)

---

## Struktur Proyek Flutter (`appakademik`)

```text
lib/
├── controllers/
│   ├── mahasiswa_controller.dart
│   └── matakuliah_controller.dart
├── models/
│   ├── mahasiswa.dart
│   └── mata_kuliah.dart
├── views/
│   ├── mahasiswa_view.dart
│   ├── mahasiswa_view01.dart
│   ├── tambah_mahasiswa.dart
│   ├── ubah_mahasiswa.dart
│   └── matakuliah_view.dart
└── main.dart
```

---

## Panduan Instalasi & Menjalankan Aplikasi

### A. Konfigurasi Backend (Laravel)
1. Masuk ke folder proyek Laravel (`mahasiswa-api`), lalu sesuaikan konfigurasi database pada file `.env`:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=mahasiswa-api
   DB_USERNAME=root
   DB_PASSWORD=
   ```
2. Jalankan migrasi tabel:
   ```bash
   php artisan migrate
   ```
3. Jalankan server Laravel (atau gunakan virtual host Laragon):
   ```bash
   php artisan serve
   ```
4. Endpoint API yang tersedia:
   * `GET / POST /api/mahasiswa` & `GET / PUT / DELETE /api/mahasiswa/{id}`
   * `GET / POST /api/mata-kuliah` & `GET / PUT / DELETE /api/mata-kuliah/{id}`

### B. Konfigurasi Frontend (Flutter)
1. Masuk ke folder proyek Flutter:
   ```bash
   cd appakademik
   ```
2. Install seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Sesuaikan alamat `apiUrl` / `baseUrl` di folder `lib/controllers/`:
   * **Android Emulator:** `http://10.0.2.2:8000/api/...`
   * **Web / Desktop / Localhost:** `http://127.0.0.1:8000/api/...`
4. Jalankan aplikasi di emulator atau perangkat yang terhubung:
   ```bash
   flutter run
   ```

---

## Catatan Troubleshooting
* **Konflik dependency `pdf` / `image` / `archive`:** Jika terjadi error kompilasi pada `png_decoder.dart` (`decodeLazy`), tambahkan `dependency_overrides` pada `pubspec.yaml` lalu jalankan `flutter clean && flutter pub get`.
* **HTTP Cleartext di Android:** Pastikan `android/app/src/main/AndroidManifest.xml` mengizinkan traffic HTTP lokal (`android:usesCleartextTraffic="true"`) saat mengakses `http://10.0.2.2:8000`.