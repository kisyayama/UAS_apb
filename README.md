# FoodieGo 🍽️

Aplikasi Flutter untuk mencari & reservasi restoran se-Jabodetabek (Jakarta, Bogor, Depok, Tangerang, Bekasi).

## ✨ Fitur

- **Beranda**: rekomendasi restoran populer, terdekat (berdasarkan lokasi GPS), dan rating terbaik.
- **Cari (Explore)**: search nama/kategori/kota, filter kategori & kota, sort berdasarkan rating/terdekat/nama, filter "hanya yang buka sekarang".
- **Detail Restoran**: info lengkap, jam operasional, hari buka (kalender hari), jarak dari lokasi Anda, menu, dan status buka/tutup real-time.
- **Reservasi**: pilih tanggal via kalender (otomatis cek apakah restoran buka di hari itu), pilih jam, jumlah tamu, data pemesan.
- **Reservasi Saya**: daftar riwayat reservasi dengan status, bisa dibatalkan.
- **Profil**: edit nama/email/telepon/kota, lihat statistik favorit & reservasi, daftar restoran favorit.

## 🛠️ Setup di VSCode

### 1. Prasyarat
- Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (channel stable)
- Install ekstensi VSCode: **Flutter** dan **Dart** (dari Dart-Code)
- Pastikan ada emulator Android (via Android Studio) atau Chrome untuk web

Cek instalasi:
```powershell
flutter doctor
```

### 2. Buka Project
1. Extract/copy folder `foodiego_app` ke lokasi pilihan Anda
2. Buka VSCode → `File > Open Folder` → pilih folder `foodiego_app`

### 3. Install Dependencies
Buka terminal di VSCode (PowerShell), jalankan:
```powershell
flutter pub get
```

### 4. Jalankan Aplikasi
- Pilih device di pojok kanan bawah VSCode (emulator/Chrome/device fisik)
- Tekan `F5` atau jalankan:
```powershell
flutter run
```

## 📱 Build APK (Android)
```powershell
flutter build apk --release
```
Hasil APK ada di `build\app\outputs\flutter-apk\app-release.apk`

## 📂 Struktur Project

```
lib/
├── main.dart                    # Entry point
├── models/
│   ├── restaurant.dart          # Model data restoran
│   └── reservation.dart         # Model data reservasi
├── providers/
│   ├── restaurant_provider.dart # State: search, filter, sort, lokasi
│   ├── reservation_provider.dart# State: daftar reservasi
│   └── user_provider.dart       # State: profil user
├── screens/
│   ├── main_navigation.dart      # Bottom nav (Beranda/Cari/Reservasi/Profil)
│   ├── home_screen.dart          # Beranda
│   ├── explore_screen.dart       # Cari & filter
│   ├── restaurant_detail_screen.dart
│   ├── reservation_form_screen.dart
│   ├── reservation_success_screen.dart
│   ├── reservation_list_screen.dart
│   ├── favorites_screen.dart
│   ├── profile_screen.dart
│   └── edit_profile_screen.dart
├── widgets/
│   └── restaurant_card.dart      # Card restoran (besar & mini)
└── utils/
    ├── app_theme.dart             # Warna & tema
    └── formatters.dart            # Format rupiah, tanggal, jarak

assets/data/restaurants.json       # Dataset 15 restoran Jabodetabek
```

## 🔧 Catatan

- **Lokasi**: aplikasi minta izin lokasi (GPS) untuk fitur "terdekat" & jarak. Jika ditolak, fitur sort "Terdekat" akan fallback ke sort by rating.
- **Dataset**: data restoran disimpan di `assets/data/restaurants.json`. Anda bisa menambah/edit data restoran di file ini (tambahkan objek baru dengan format yang sama).
- **Permission Android**: jika build untuk Android, tambahkan permission lokasi di `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
```
- **Permission iOS**: tambahkan di `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Aplikasi memerlukan lokasi untuk menampilkan restoran terdekat</string>
```

## 📦 Dependencies Utama
- `provider` — state management
- `google_fonts` — font Poppins
- `table_calendar` — kalender untuk pilih tanggal reservasi
- `geolocator` — lokasi GPS untuk fitur terdekat
- `intl` — format mata uang & tanggal Indonesia
