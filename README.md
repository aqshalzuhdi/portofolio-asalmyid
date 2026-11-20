# Portfolio Backoffice AsalMyID – Flutter Android

Aplikasi Android untuk mengelola Portfolio Backoffice AsalMyID yang dikembangkan menggunakan Flutter dan Dart.

## 1. Technology Stack

| Komponen | Teknologi |
|---|---|
| Framework | Flutter |
| Programming Language | Dart |
| State Management | GetX, Flutter BLoC |
| HTTP Client | http |
| Secure Storage | flutter_secure_storage |
| Environment Configuration | flutter_dotenv |
| UI & Styling | Google Fonts, Shimmer |
| Date & Localization | intl |
| App Information | package_info_plus |
| Launcher Icon | flutter_launcher_icons |
| Splash Screen | flutter_native_splash |
| Testing | flutter_test |
| Code Quality | flutter_lints |

## 2. Application Information

Konfigurasi aplikasi berdasarkan `pubspec.yaml`.

| Parameter | Nilai |
|---|---|
| Application Name | portofolio_backoffice_asalmyid_flutter |
| Description | Portfolio Backoffice AsalMyID |
| Version | 1.0.0 |
| Build Number | 3 |
| Dart SDK | ^3.13.7 |
| Publish | Private (`publish_to: none`) |

Format versioning:

```yaml
version: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

Contoh:

```yaml
version: 1.0.0+3
```

- `1.0.0` merupakan versi aplikasi (`versionName`).
- `3` merupakan nomor build (`versionCode`).

## 3. Prerequisites

Pastikan perangkat development sudah memiliki software berikut:

| Software | Keterangan |
|---|---|
| Flutter SDK | Versi yang mendukung Dart SDK 3.13.7 |
| Dart SDK | Minimal 3.13.7 |
| Android Studio | Android SDK dan Emulator |
| Android SDK | SDK Platform dan Build Tools |
| JDK | Versi yang kompatibel dengan Android Gradle Plugin |
| Git | Untuk mengambil source code |

### 3.1 Verify Installation

Periksa instalasi Flutter:

```bash
flutter --version
```

Periksa instalasi Dart:

```bash
dart --version
```

Periksa konfigurasi development environment:

```bash
flutter doctor -v
```

Pastikan komponen Android toolchain sudah terdeteksi dengan baik.

Jika Android SDK belum terdeteksi, konfigurasi lokasinya:

```bash
flutter config --android-sdk "PATH_TO_ANDROID_SDK"
```

Kemudian terima lisensi Android SDK:

```bash
flutter doctor --android-licenses
```

## 4. Clone Repository

Clone repository project:

```bash
git clone -b backoffice-flutter --single-branch https://github.com/aqshalzuhdi/portofolio-asalmyid.git backoffice-flutter
```

Masuk ke direktori project:

```bash
cd backoffice-flutter
```

Jika repository sudah tersedia secara lokal, langsung masuk ke root directory project.

## 5. Install Dependencies

Download seluruh dependency yang didefinisikan pada `pubspec.yaml`:

```bash
flutter pub get
```

Periksa dependency yang memiliki versi lebih baru:

```bash
flutter pub outdated
```

Untuk melakukan upgrade dependency berdasarkan batasan versi pada `pubspec.yaml`:

```bash
flutter pub upgrade
```

Untuk upgrade ke major version terbaru (periksa breaking changes terlebih dahulu):

```bash
flutter pub upgrade --major-versions
```

## 6. Environment Configuration

Aplikasi menggunakan `flutter_dotenv` untuk mengelola konfigurasi environment melalui file `.env`.

### 6.1 Create .env File

Buat file `.env` pada root directory project:

```text
portofolio_backoffice_asalmyid_flutter/
├── android/
├── assets/
│   └── images/
├── lib/
├── .env
├── pubspec.yaml
└── README.md
```

### 6.2 Environment Variables

Isi file `.env` dengan konfigurasi berikut:

```env
# Application Environment
ENVIRONMENT=development
DEBUG=true

# API Configuration
API_SCHEME_URL=https
API_BASE_URL=
API_BASE_PATH=

# HTTP Configuration
MAX_RETRIES=3
```

| Variable | Description | Example |
|---|---|---|
| `ENVIRONMENT` | Menentukan environment aplikasi | `development` |
| `DEBUG` | Mengaktifkan atau menonaktifkan debug mode aplikasi | `true` |
| `API_SCHEME_URL` | Protokol komunikasi API | `https` |
| `API_BASE_URL` | Domain atau host backend API | `api.example.com` |
| `API_BASE_PATH` | Base path endpoint API | `/api/v1` |
| `MAX_RETRIES` | Maksimal percobaan ulang request | `3` |

### 6.3 Configure API Endpoint

Contoh konfigurasi untuk development:

```env
ENVIRONMENT=development
DEBUG=true

API_SCHEME_URL=https
API_BASE_URL=dev-api.example.com
API_BASE_PATH=/api/v1

MAX_RETRIES=3
```

Contoh konfigurasi untuk production:

```env
ENVIRONMENT=production
DEBUG=false

API_SCHEME_URL=https
API_BASE_URL=api.example.com
API_BASE_PATH=/api/v1

MAX_RETRIES=3
```

Sesuaikan domain dan base path dengan alamat backend yang digunakan.

### 6.4 Register Environment Asset

Pastikan file `.env` sudah didaftarkan pada bagian `flutter.assets` di `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - .env
```

### 6.5 Load Environment Configuration

Pastikan environment diinisialisasi sebelum aplikasi dijalankan.

Contoh implementasi pada `main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}
```

Contoh membaca konfigurasi environment:

```dart
final environment = dotenv.env['ENVIRONMENT'] ?? 'development';
final isDebug = dotenv.env['DEBUG'] == 'true';

final scheme = dotenv.env['API_SCHEME_URL'] ?? 'https';
final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
final basePath = dotenv.env['API_BASE_PATH'] ?? '';

final maxRetries = int.tryParse(
  dotenv.env['MAX_RETRIES'] ?? '3',
) ?? 3;

final apiUrl = '$scheme://$baseUrl$basePath';
```

### 6.6 Environment File Management

Buat `.env.example` sebagai template konfigurasi:

```env
ENVIRONMENT=development
DEBUG=true

API_SCHEME_URL=https
API_BASE_URL=
API_BASE_PATH=

MAX_RETRIES=3
```

Tambahkan `.env` ke `.gitignore` agar konfigurasi lokal tidak ikut ter-push ke repository:

```gitignore
# Environment
.env

# Android Signing
android/key.properties
android/app/*.jks
android/app/*.keystore
```

**Important:**
- File `.env` wajib tersedia sebelum menjalankan aplikasi.
- Setiap developer harus menyesuaikan konfigurasi API dengan environment masing-masing.
- `.env.example` dapat di-commit sebagai template.
- Jangan menyimpan API secret, password, private key, atau credential sensitif di dalam `.env`, karena asset Flutter dapat diekstrak dari APK.
- Perubahan konfigurasi `.env` memerlukan restart aplikasi agar konfigurasi dimuat ulang.

## 7. App Icon & Native Splash Screen

Project menggunakan dua package untuk mengatur identitas visual aplikasi:

- `flutter_launcher_icons`: Generate launcher icon aplikasi Android dan iOS.
- `flutter_native_splash`: Generate native splash screen aplikasi Android dan iOS.

### 7.1 Asset Preparation

Pastikan file gambar berikut tersedia pada direktori `assets/images/`:

```text
assets/
└── images/
    ├── launcher-icon-asalmyid.png
    └── splash-asalmyid.png
```

| Asset | Fungsi |
|---|---|
| `launcher-icon-asalmyid.png` | Icon aplikasi pada launcher perangkat |
| `splash-asalmyid.png` | Logo yang ditampilkan pada native splash screen |

Pastikan nama file dan lokasi asset sesuai dengan konfigurasi pada `pubspec.yaml`.

### 7.2 Flutter Launcher Icons Configuration

Tambahkan konfigurasi berikut pada root `pubspec.yaml`:

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/launcher-icon-asalmyid.png"
  min_sdk_android: 21
  adaptive_icon_background: "#FFFFFF"
  adaptive_icon_foreground: "assets/images/launcher-icon-asalmyid.png"
```

Keterangan konfigurasi:

| Parameter | Fungsi |
|---|---|
| `android` | Mengaktifkan generate launcher icon Android |
| `ios` | Mengaktifkan generate launcher icon iOS |
| `image_path` | Lokasi gambar sumber launcher icon |
| `min_sdk_android` | Minimum Android SDK untuk adaptive icon |
| `adaptive_icon_background` | Warna background adaptive icon |
| `adaptive_icon_foreground` | Gambar foreground adaptive icon |

**Generate Launcher Icons:**

Jalankan perintah berikut dari root directory project:

```bash
dart run flutter_launcher_icons
```

Package akan menghasilkan launcher icon berdasarkan konfigurasi yang sudah ditentukan.

### 7.3 Flutter Native Splash Configuration

Tambahkan konfigurasi berikut pada root `pubspec.yaml`:

```yaml
flutter_native_splash:
  color: "#FFFFFF"
  image: assets/images/splash-asalmyid.png

  color_dark: "#FFFFFF"
  image_dark: assets/images/splash-asalmyid.png

  android: true
  ios: true

  android_12:
    color: "#FFFFFF"
    image: assets/images/splash-asalmyid.png
    icon_background_color: "#FFFFFF"

    color_dark: "#FFFFFF"
    image_dark: assets/images/splash-asalmyid.png
    icon_background_color_dark: "#FFFFFF"
```

Keterangan konfigurasi:

| Parameter | Fungsi |
|---|---|
| `color` | Background splash screen untuk light mode |
| `image` | Gambar splash screen untuk light mode |
| `color_dark` | Background splash screen untuk dark mode |
| `image_dark` | Gambar splash screen untuk dark mode |
| `android` | Mengaktifkan native splash Android |
| `ios` | Mengaktifkan native splash iOS |
| `android_12.color` | Background splash screen Android 12+ |
| `android_12.image` | Gambar splash screen Android 12+ |
| `android_12.icon_background_color` | Background icon pada Android 12+ |
| `android_12.color_dark` | Background splash screen dark mode Android 12+ |
| `android_12.image_dark` | Gambar splash screen dark mode Android 12+ |
| `android_12.icon_background_color_dark` | Background icon dark mode Android 12+ |

**Generate Native Splash Screen:**

Jalankan perintah berikut:

```bash
dart run flutter_native_splash:create
```

Untuk menghapus konfigurasi splash screen yang sudah dihasilkan:

```bash
dart run flutter_native_splash:remove
```

### 7.4 Regenerate App Icon & Splash Screen

Jika terdapat perubahan pada gambar atau konfigurasi YAML, jalankan kembali seluruh generator:

```bash
flutter pub get

dart run flutter_launcher_icons

dart run flutter_native_splash:create
```

Setelah proses generate selesai, jalankan aplikasi:

```bash
flutter run
```

**Important:**
- Konfigurasi `flutter_launcher_icons` dan `flutter_native_splash` diletakkan pada root `pubspec.yaml`, sejajar dengan bagian `flutter`, `dependencies`, dan `dev_dependencies`.
- Pastikan seluruh asset gambar tersedia sebelum menjalankan generator.
- Jalankan kembali generator apabila terdapat perubahan pada asset maupun konfigurasi.
- Native splash screen ditampilkan sebelum Flutter UI selesai diinisialisasi.
- Pengaturan dark mode pada konfigurasi splash screen tetap menggunakan warna putih sesuai konfigurasi yang ditentukan.

## 8. Android Configuration

### 8.1 Android SDK

Buka project melalui Android Studio atau gunakan Android SDK yang sudah terinstal.

Pastikan konfigurasi berikut tersedia:
- Android SDK Platform.
- Android SDK Build-Tools.
- Android SDK Command-line Tools.
- Android Emulator (opsional).

### 8.2 Application ID

Periksa konfigurasi Application ID pada:

```text
android/app/build.gradle
```

atau:

```text
android/app/build.gradle.kts
```

Pastikan `applicationId` sudah sesuai dengan identitas aplikasi.

Contoh:

```kotlin
defaultConfig {
    applicationId = "com.example.portofolio_backoffice_asalmyid"
}
```

Nilai di atas hanya contoh. Gunakan Application ID yang sebenarnya untuk project.

### 8.3 Android Permissions

Jika aplikasi membutuhkan akses internet untuk berkomunikasi dengan backend, pastikan permission berikut tersedia pada:

`android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Permission harus diletakkan di dalam elemen `<manifest>` dan di luar `<application>`.

## 9. Run Application

### 9.1 Check Available Devices

Periksa perangkat Android yang tersedia:

```bash
flutter devices
```

### 9.2 Run on Android Emulator

Jalankan emulator melalui Android Studio, kemudian:

```bash
flutter run
```

### 9.3 Run on Physical Device

Aktifkan Developer Options dan USB Debugging pada perangkat Android.

Hubungkan perangkat menggunakan USB, kemudian periksa:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

Jika terdapat lebih dari satu perangkat:

```bash
flutter run -d DEVICE_ID
```

### 9.4 Run in Release Mode

Untuk menjalankan aplikasi dalam mode release:

```bash
flutter run --release
```

## 10. Development & Debugging

### Hot Reload

Saat aplikasi berjalan dalam mode debug, gunakan:

```text
r
```

Untuk melakukan hot reload.

Gunakan:

```text
R
```

Untuk melakukan hot restart.

### Analyze Source Code

Periksa potensi error dan pelanggaran lint:

```bash
flutter analyze
```

### Run Unit Tests

Jalankan seluruh unit test:

```bash
flutter test
```

### Clean Build

Jika terjadi masalah pada hasil build atau dependency cache:

```bash
flutter clean
flutter pub get
```

Kemudian jalankan kembali aplikasi:

```bash
flutter run
```

## 11. Build Android Release

Flutter menyediakan dua format distribusi utama untuk Android:

- APK: Untuk instalasi langsung atau distribusi manual.
- AAB: Untuk publikasi melalui Google Play Console.

### 11.1 Update Application Version

Sebelum melakukan release, perbarui versi pada `pubspec.yaml`.

Contoh:

```yaml
version: 1.0.1+4
```

Pastikan build number selalu meningkat untuk setiap build yang akan dipublikasikan.

### 11.2 Build APK

Build APK release:

```bash
flutter build apk --release
```

Untuk menghasilkan APK berdasarkan arsitektur perangkat:

```bash
flutter build apk --release --split-per-abi
```

Output:

```text
build/app/outputs/flutter-apk/
```

File hasil build:
- `app-release.apk`
- `app-armeabi-v7a-release.apk`
- `app-arm64-v8a-release.apk`
- `app-x86_64-release.apk`

Nama file dapat berbeda sesuai opsi build yang digunakan.

### 11.3 Build Android App Bundle

Build AAB untuk Google Play Console:

```bash
flutter build appbundle --release
```

Output:

```text
build/app/outputs/bundle/release/app-release.aab
```

### 11.4 Build with Custom Version

Versi dan build number juga dapat ditentukan melalui command:

```bash
flutter build apk --release \
  --build-name=1.0.1 \
  --build-number=4
```

Untuk AAB:

```bash
flutter build appbundle --release \
  --build-name=1.0.1 \
  --build-number=4
```

## 12. Android Release Signing

Untuk mendistribusikan aplikasi secara resmi, APK/AAB release harus ditandatangani menggunakan Android signing key.

### 12.1 Generate Upload Keystore

Jalankan perintah berikut menggunakan Java `keytool`:

```bash
keytool -genkey -v \
  -keystore upload-keystore.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

Simpan keystore di lokasi yang aman dan jangan memasukkannya ke repository publik.

### 12.2 Create key.properties

Buat file:

```text
android/key.properties
```

Isi dengan konfigurasi:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=app/upload-keystore.jks
```

Sesuaikan lokasi `storeFile` dengan lokasi aktual keystore.

### 12.3 Configure Gradle Signing

Untuk project yang menggunakan Kotlin DSL (`build.gradle.kts`), konfigurasi signing dapat ditambahkan pada `android/app/build.gradle.kts`.

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

Jika project menggunakan Groovy DSL (`build.gradle`), sesuaikan sintaks konfigurasi signing dengan format Groovy.

**Important:**
- Jangan commit `key.properties`.
- Jangan commit file `.jks` atau `.keystore`.
- Simpan backup keystore dan password secara aman.
- Kehilangan signing key dapat mempersulit proses pembaruan aplikasi.

Setelah signing dikonfigurasi, jalankan kembali build APK atau AAB.

## 13. Output Directory

Struktur direktori hasil build:

```text
build/
└── app/
    └── outputs/
        ├── flutter-apk/
        │   └── app-release.apk
        │
        └── bundle/
            └── release/
                └── app-release.aab
```

## 14. Troubleshooting

| Kendala | Solusi |
|---|---|
| Flutter SDK version incompatible | Periksa versi Flutter dan Dart menggunakan `flutter --version`. |
| Dependency resolution failed | Jalankan `flutter pub get` dan periksa constraint pada `pubspec.yaml`. |
| Android SDK not found | Periksa konfigurasi Android SDK menggunakan `flutter doctor -v`. |
| Device not detected | Aktifkan USB Debugging dan periksa koneksi menggunakan `flutter devices`. |
| Missing `.env` | Pastikan `.env` tersedia pada root directory dan terdaftar di `pubspec.yaml`. |
| Asset not found | Periksa path asset dan jalankan `flutter pub get`. |
| Launcher icon not updated | Jalankan kembali `dart run flutter_launcher_icons`. |
| Splash screen not updated | Jalankan kembali `dart run flutter_native_splash:create`. |
| Gradle build failed | Periksa kompatibilitas Gradle, Android Gradle Plugin, JDK, dan konfigurasi Android. |
| Signing configuration failed | Periksa lokasi keystore, `key.properties`, alias, dan password. |
| App cannot connect to API | Periksa `API_BASE_URL`, koneksi internet, DNS, dan konfigurasi HTTPS backend. |

## 15. Useful Commands

Ringkasan perintah Flutter yang sering digunakan:

| Command | Fungsi |
|---|---|
| `flutter doctor -v` | Memeriksa environment |
| `flutter devices` | Melihat perangkat tersedia |
| `flutter pub get` | Install dependency |
| `flutter pub outdated` | Memeriksa dependency terbaru |
| `flutter analyze` | Analisis source code |
| `flutter test` | Menjalankan unit test |
| `flutter clean` | Membersihkan build cache |
| `flutter run` | Menjalankan aplikasi |
| `flutter run --release` | Menjalankan release mode |
| `dart run flutter_launcher_icons` | Generate launcher icon |
| `dart run flutter_native_splash:create` | Generate native splash screen |
| `dart run flutter_native_splash:remove` | Menghapus native splash screen |
| `flutter build apk --release` | Build APK |
| `flutter build appbundle --release` | Build Android App Bundle |

## 16. Release Checklist

Sebelum mendistribusikan aplikasi, pastikan seluruh proses berikut telah dilakukan:

- [ ] Environment Flutter dan Android SDK sudah siap.
- [ ] Seluruh dependency berhasil di-install.
- [ ] File `.env` sudah dikonfigurasi.
- [ ] Application ID sudah benar.
- [ ] Launcher icon sudah di-generate.
- [ ] Native splash screen sudah di-generate.
- [ ] Aplikasi berhasil dijalankan pada Android.
- [ ] `flutter analyze` tidak memiliki error.
- [ ] Unit test berhasil dijalankan.
- [ ] Version dan build number sudah diperbarui.
- [ ] Android release signing sudah dikonfigurasi.
- [ ] APK/AAB berhasil di-build.
- [ ] Instalasi dan pengujian release build berhasil dilakukan.
- [ ] Keystore dan password sudah di-backup.

---

**Project:** Portfolio Backoffice AsalMyID  
**Platform:** Android  
**Framework:** Flutter  
**License:** Private / Not Published to pub.dev