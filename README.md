# 💧 HidroCalc

<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="HidroCalc Logo"/>
</p>

<p align="center">
  <b>Aplikasi Kalkulator Hidrologi berbasis Flutter</b><br/>
  Analisis distribusi frekuensi hujan/debit secara otomatis
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter" />
  <img src="https://img.shields.io/badge/Dart-3.x-blue?logo=dart" />
  <img src="https://img.shields.io/badge/Platform-Android-green?logo=android" />
  <img src="https://img.shields.io/badge/License-MIT-yellow" />
</p>

---

## 📱 Fitur Utama

| Fitur | Keterangan |
|-------|------------|
| **Parameter Statistik** | Hitung X̄, Sd, Cv, Cs, Ck otomatis |
| **Identifikasi Sebaran** | Normal, Log Normal, Gumbel, Log Pearson III |
| **Perhitungan Distribusi** | Tabel kala ulang T = 2, 5, 10, 25, 50, 100 tahun |
| **Uji Chi-Kuadrat** | Uji kecocokan distribusi α = 5% |
| **Riwayat Perhitungan** | Simpan & lihat hasil perhitungan sebelumnya |
| **Dark Mode** | Toggle tema gelap/terang |

---

## 🗂️ Struktur Proyek

```
hidrologi_app/
├── lib/
│   ├── logic/
│   │   ├── hidrologi.dart          # Parameter statistik & identifikasi sebaran
│   │   ├── distribusi_calc.dart    # Perhitungan 4 distribusi frekuensi
│   │   ├── uji_kecocokan.dart      # Uji Chi-Kuadrat
│   │   ├── history_manager.dart    # Manajemen riwayat (SharedPreferences)
│   │   └── theme_manager.dart      # Dark/light mode manager
│   ├── screens/
│   │   ├── home_screen.dart        # Halaman kalkulator utama
│   │   └── history_screen.dart     # Halaman riwayat
│   ├── widget/
│   │   ├── distribusi_card.dart    # Card identifikasi sebaran
│   │   ├── perhitungan_card.dart   # Card tabel distribusi
│   │   └── chi_kuadrat_card.dart   # Card uji chi-kuadrat
│   └── main.dart
├── assets/
│   └── icon/
│       ├── app_icon.png
│       └── app_icon_fg.png
└── pubspec.yaml
```

---

## 🚀 Instalasi & Menjalankan di Android

### Prasyarat

Pastikan sudah terinstal:

| Software | Versi | Link Download |
|----------|-------|---------------|
| Flutter SDK | ≥ 3.11.4 | https://docs.flutter.dev/get-started/install |
| Dart SDK | ≥ 3.11.4 | (sudah termasuk dalam Flutter) |
| Android Studio | Latest | https://developer.android.com/studio |
| Git | Latest | https://git-scm.com |
| JDK | 17+ | https://adoptium.net |

---

### Langkah Instalasi

#### 1. Clone Repository

```bash
git clone https://github.com/USERNAME/hidrologi_app.git
cd hidrologi_app
```

#### 2. Cek Flutter Environment

```bash
flutter doctor
```

Pastikan tidak ada ❌ pada Android toolchain. Jika ada masalah ikuti saran dari output `flutter doctor`.

#### 3. Install Dependencies

```bash
flutter pub get
```

#### 4. (Opsional) Generate App Icon

> Lewati langkah ini jika sudah ada file `assets/icon/app_icon.png`

```bash
dart run flutter_launcher_icons
```

#### 5. Jalankan di Perangkat / Emulator

**Pastikan perangkat Android terhubung** (USB Debugging aktif), atau emulator sudah berjalan.

```bash
# Cek perangkat yang terdeteksi
flutter devices

# Jalankan aplikasi
flutter run
```

#### 6. Build APK (untuk distribusi)

```bash
# Build APK debug
flutter build apk --debug

# Build APK release (ukuran lebih kecil)
flutter build apk --release
```

File APK tersimpan di:
```
build/app/outputs/flutter-apk/app-release.apk
```

---

### Instalasi APK ke Android

1. Salin file `app-release.apk` ke HP Android
2. Buka **File Manager** → cari file APK
3. Tap file APK → izinkan **Install dari sumber tidak dikenal** jika diminta
4. Tap **Install** → **Selesai**

---

## 🔧 Konfigurasi Android (jika diperlukan)

### Aktifkan USB Debugging

1. Buka **Pengaturan** → **Tentang Ponsel**
2. Tap **Nomor Build** 7 kali hingga muncul "Mode Developer aktif"
3. Kembali ke Pengaturan → **Opsi Pengembang**
4. Aktifkan **USB Debugging**
5. Hubungkan HP ke PC via USB → pilih **Transfer File**

### Minimum Requirements Android

| Spesifikasi | Minimum |
|-------------|---------|
| Android Version | 5.0 (API 21) |
| RAM | 2 GB |
| Storage | 50 MB |

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.3.0   # Penyimpanan riwayat & tema

dev_dependencies:
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4  # Generate app icon
```

---

## 📐 Metode Perhitungan

### Distribusi yang Didukung

| Distribusi | Rumus | Sumber |
|-----------|-------|--------|
| **Normal** | Xᴛ = X̄ + Kᴛ · S | Soewarno (1995) |
| **Log Normal** | Yᴛ = Ȳ + Kᴛ · S → Xᴛ = 10^Yᴛ | Soewarno (1995) |
| **Gumbel Tipe I** | Xᴛ = X̄ + (S/Sn)(Yt − Yn) | Soewarno (1995) |
| **Log Pearson III** | log Xᴛ = log x̄ + Kᴛ · S | SNI 2415-2016 |

### Uji Chi-Kuadrat

- Jumlah kelas: **Sturges** → K = 1 + 3.322 · log₁₀(n)
- Derajat kebebasan: dk = K − (p + 1)
- Tingkat signifikansi: **α = 5%**
- Referensi tabel: SNI / Soewarno (1995)

---

## 🤝 Kontribusi

Pull request sangat disambut! Untuk perubahan besar, silakan buka issue terlebih dahulu.

1. Fork repository ini
2. Buat branch baru: `git checkout -b fitur/nama-fitur`
3. Commit perubahan: `git commit -m 'Tambah fitur X'`
4. Push ke branch: `git push origin fitur/nama-fitur`
5. Buat Pull Request

---

## 📄 Lisensi

Proyek ini menggunakan lisensi **MIT** — bebas digunakan, dimodifikasi, dan didistribusikan.

---

## 👨‍💻 Dibuat dengan

- [Flutter](https://flutter.dev) — UI framework
- [Dart](https://dart.dev) — bahasa pemrograman
- Referensi: **Soewarno (1995)** — Hidrologi: Aplikasi Metode Statistik untuk Analisa Data
- Referensi: **SNI 2415-2016** — Tata cara perhitungan debit banjir rancangan
