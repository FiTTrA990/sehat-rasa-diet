# SehatRasa — Aplikasi Diet & Nutrisi Harian

## Deskripsi

**SehatRasa** adalah aplikasi diet dan pemantau gizi harian berbasis Flutter dengan arsitektur **Model-View-Presenter (MVP)**. Aplikasi ini membantu pengguna menghitung kebutuhan kalori dan berat badan ideal, memantau makronutrien dan mikronutrien makanan berdasarkan berat (gram) dan cara pengolahan, menggabungkan beberapa menu sekaligus, serta mendapatkan saran makanan dan olahraga yang sesuai dengan kondisi tubuh.

---

## Fitur Utama

- **Personalisasi Profil Awal (Onboarding 4 Langkah):** Memilih gender (`Laki-laki` / `Perempuan`), berat badan (`kg`), tinggi badan (`cm`), dan usia (`tahun`).
- **Kalkulator Berat Badan Ideal & Status Tubuh:** Menghitung IMT (WHO), rentang berat badan ideal, target berat ideal, serta kebutuhan kalori harian (Mifflin-St Jeor).
- **Saran Diet & Olahraga untuk Berat Badan Berlebih:** Memberikan rekomendasi makanan diet, daftar pantangan, dan memprioritaskan olahraga ramah sendi (*low-impact*).
- **Kalkulator Gizi Per Gram & Metode Masak:** Menghitung kalori, protein, lemak, karbohidrat, serat, vitamin (A, B kompleks, C, D), serta mineral (kalsium, zat besi, kalium, natrium) mulai dari `1 gram` dengan pilihan olahan: *Segar/Mentah, Dikukus, Direbus, Dibakar/Panggang, Dipepes, Ditumis,* dan *Digoreng*.
- **Gabungan Menu Makanan:** Menggabungkan beberapa makanan sekaligus (misalnya nasi + lauk + sayur) untuk melihat total gizinya dan menyimpannya ke Riwayat.
- **Database Makanan Beragam & Menu Buatan Sendiri:** Mencakup makanan daratan, lautan, hewan darat, hewan laut, kategori *Protein, Karbohidrat, Vegan, Snack, Sayur & Buah, Pantangan Diet*, serta tombol **`+ Menu`** untuk menambah makanan sendiri.
- **Tracker Harian:** Memantau asupan kalori hari ini terhadap target harian serta mencatat konsumsi air minum (`8 gelas/hari`).
- **Riwayat, Favorit, & Pengaturan:**
  - **Home:** Motivasi makan sehat, status tubuh, tracker harian, dan eksplorasi makanan.
  - **Olahraga:** Rekomendasi olahraga beserta durasi, estimasi kalori, dan tips aman.
  - **Riwayat:** Daftar menu yang pernah disimpan beserta tombol **Pakai Lagi Menu Ini** dan tombol favorit per bahan.
  - **Favorit:** Akses cepat ke makanan yang difavoritkan tanpa perlu mencari di riwayat.
  - **Setting:** Grafik progres berat badan, ubah profil awal, pengaturan jadwal pengingat harian, dan reset onboarding.

---

## Tampilan Aplikasi

> *Bagian ini disiapkan untuk tangkapan layar (screenshot) aplikasi Anda. Ganti path gambar di bawah sesuai nama file screenshot yang Anda masukkan.*

| Onboarding | Home & Kalkulator | Detail Makanan |
| :---: | :---: | :---: |
| `![Onboarding](screenshots/onboarding.png)` | `![Home](screenshots/home.png)` | `![Detail Makanan](screenshots/detail_makanan.png)` |

| Olahraga | Riwayat & Favorit | Setting & Progres |
| :---: | :---: | :---: |
| `![Olahraga](screenshots/olahraga.png)` | `![Riwayat](screenshots/riwayat_favorit.png)` | `![Setting](screenshots/setting.png)` |

---

## Teknologi yang Digunakan

- **Framework:** Flutter (Material 3)
- **Bahasa Pemrograman:** Dart (`>=3.2.0 <4.0.0`)
- **Arsitektur:** Model-View-Presenter (MVP)
- **Penyimpanan Lokal:** `shared_preferences` (`^2.2.3`)
- **Pengujian & Kualitas Kode:** `flutter_test`, `flutter_lints` (`^3.0.0`)

---

## Cara Instalasi & Menjalankan

Masuk ke folder utama proyek **`D:\Diet`** (bukan ke dalam folder `D:\Diet\flutter`).
Jika `flutter` belum terdaftar di `PATH` Windows, gunakan `.\flutter\bin\flutter.bat`.

### 1. Instalasi Dependensi & Cek Pengujian
```powershell
cd D:\Diet
.\flutter\bin\flutter.bat pub get
.\flutter\bin\flutter.bat analyze
.\flutter\bin\flutter.bat test
```

### 2. Jalankan di Browser Web (Chrome / Edge)
- **Google Chrome (port tetap `8080` agar `localhost` tidak berubah-ubah):**
  ```powershell
  .\flutter\bin\flutter.bat run -d chrome --web-port=8080
  ```
- **Microsoft Edge:**
  ```powershell
  .\flutter\bin\flutter.bat run -d edge --web-port=8080
  ```

### 3. Jalankan sebagai Aplikasi Desktop Windows
```powershell
.\flutter\bin\flutter.bat run -d windows
```

### 4. Jalankan di Android (HP Fisik / Emulator / Build APK)
- **HP Android Fisik:**
  1. Aktifkan **Opsi Pengembang (Developer Options)** dan **USB Debugging** di HP.
  2. Sambungkan HP ke PC via kabel USB, lalu pastikan terdeteksi dengan `.\flutter\bin\flutter.bat devices`.
  3. Jalankan aplikasi:
     ```powershell
     .\flutter\bin\flutter.bat run
     ```
- **Emulator Android:**
  ```powershell
  .\flutter\bin\flutter.bat emulators --create
  .\flutter\bin\flutter.bat emulators --launch <id_emulator>
  .\flutter\bin\flutter.bat run
  ```
- **Build File APK Rilis:**
  ```powershell
  .\flutter\bin\flutter.bat build apk --release
  ```
  File APK akan tersimpan di `build\app\outputs\flutter-apk\app-release.apk`.

### 5. Platform Lain (Linux / macOS / iOS)
Proyek ini sudah memiliki folder runner `linux/`, `macos/`, dan `ios/`:
- **Linux:** `flutter run -d linux`
- **macOS / iOS:** `flutter run -d macos` atau `flutter run -d ios` (memerlukan perangkat Mac dengan Xcode).
