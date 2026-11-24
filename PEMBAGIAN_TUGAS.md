# GEEZUS — DOKUMEN INDUK PROYEK

> **Status dokumen:** v3.4 · **Sumber kebenaran tunggal (single source of truth)**
> **Dibaca oleh:** Orang 1, Orang 2, dan AI agent masing-masing
> **Jangan diubah tanpa kesepakatan kedua pihak.** Kalau ada yang perlu diubah, ubah di sini dulu, baru di file tugas.

---

## 0. CARA MEMBACA DOKUMEN INI

```
Urutan baca untuk AI agent / developer:
  1. Baca file ini sampai selesai  (§1 – §13)
  2. Baca file tugasmu sendiri:
        Orang 1 → TUGAS_ORANG_1.md
        Orang 2 → TUGAS_ORANG_2.md
  3. Jangan baca file tugas orang lain kecuali untuk memahami kontrak (§5)
  4. Kerjakan task SESUAI NOMOR URUT, jangan melompat
  5. Setiap task punya "Kriteria Selesai" — jangan tandai selesai sebelum terpenuhi
```

**Aturan besi:** kalau ada instruksi di file tugas yang **bertentangan** dengan file induk ini,
**file induk yang menang**. Laporkan konfliknya, jangan diputuskan sendiri.

---

## 1. RINGKASAN PROYEK

| Item | Isi |
|---|---|
| **Nama aplikasi** | Geezus |
| **Tagline** | Fitness Tracking Companion |
| **Jenis** | Aplikasi mobile Flutter (Android prioritas) |
| **Tujuan** | Tugas Akhir Praktikum Teknologi dan Pemrograman Mobile |
| **Lokasi repo** | `D:\Kuliah\Sem 7\Prak Mobile\Tugas Akhir\geezus` |
| **Nama package** | `geezus` |
| **Total pengerja** | 2 orang |

### 1.1 Fungsi aplikasi

Aplikasi pencatatan olahraga lari. Pengguna dapat:

1. **Login** dan sesinya tersimpan (tidak perlu login ulang)
2. **Mencatat sesi lari** (jarak, durasi, langkah, jenis latihan) — bisa tambah, lihat, ubah, hapus
3. **Melihat statistik** pribadi (total jarak, total sesi, rata-rata pace, grafik mingguan)
4. **Menjelajah library latihan** dari internet (nama, kategori, otot target, gambar latihan)
5. **Mengecek lokasi** latihan terdekat lewat GPS + mengatur pengingat notifikasi

### 1.2 Struktur tab (FINAL — 4 tab)

```
┌──────────────────────────────────────────────────────────────┐
│  [ Run ]   [ Latihan ]   [ Nearby ]   [ Profile ]            │
└──────────────────────────────────────────────────────────────┘
```

| # | Tab | Screen | Fungsi utama |
|---|---|---|---|
| 0 | Run | `RunScreen` | Dashboard statistik + library latihan lokal + riwayat lari (CRUD) |
| 1 | Latihan | `ExerciseScreen` | List latihan dari API internet + pencarian → detail |
| 2 | Nearby | `NearbyScreen` | GPS, jarak ke lokasi terdekat, set reminder notifikasi |
| 3 | Profile | `ProfileScreen` | Data user, statistik mingguan, pengaturan, logout |

### 1.3 ⛔ YANG SUDAH DIHAPUS — JANGAN DIBUAT

| Yang dihapus | Kategori | Keterangan |
|---|---|---|
| Boss Battle, HP boss, raid mingguan | 🎮 Fitur game | Folder `features/boss_battle/` **dihapus** |
| AI Coach, chat bubble, riwayat chat | 🤖 Fitur AI | Folder `features/ai_coach/` **dihapus** |
| Konsep damage / attack | 🎮 Turunan game | Field `damage` di model **tidak dibuat** |
| Badge achievement ala game | 🎮 Turunan game | Diganti grid statistik mingguan |
| Gemini API / LLM | 🤖 Fitur AI | Tidak ada dependency AI |
| Web3 / NFT / wallet | Di luar modul | — |
| Google Maps / polyline | Di luar modul | Modul VII hanya `geolocator` |
| Firebase / FCM | Di luar modul | Modul VII hanya local notification |

> Kalau AI agent merasa "aplikasi ini butuh fitur game/AI supaya lengkap" — **tidak**. Jangan tambahkan.

---

## 2. TECH STACK — 🔒 TERKUNCI, JANGAN DIUBAH

### 2.1 Environment

| Item | Versi (terverifikasi) |
|---|---|
| Flutter | **3.47.2** (stable) |
| Dart | **3.13.2** |
| Android minSdk | 21 (bawaan Flutter; naikkan ke **23** karena `flutter_local_notifications` butuh ≥ 23) |
| Material | **Material 3** (`useMaterial3: true`) |
| Tema | **Dark only** — tidak ada light mode |

### 2.2 Dependency utama — PIN PERSIS INI

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # --- Modul VI: penyimpanan lokal ---
  shared_preferences: ^2.5.6
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # --- Modul V: HTTP request ---
  http: ^1.6.0

  # --- Modul VII: lokasi & notifikasi ---
  geolocator: ^14.1.2
  flutter_local_notifications: ^23.0.3
  timezone: ^0.11.2

  # --- format tanggal/jarak ---
  intl: ^0.20.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.17.1
  hive_generator: ^2.0.1
```

**Perintah instalasi (jalankan sekali, di Hari 1, oleh Orang 2):**

```powershell
cd "D:\Kuliah\Sem 7\Prak Mobile\Tugas Akhir\geezus"
flutter pub add shared_preferences hive hive_flutter http geolocator flutter_local_notifications timezone intl
flutter pub add --dev build_runner hive_generator
```

Setelah itu **commit `pubspec.lock`**. Aturan: **`flutter pub upgrade` DILARANG** selama proyek berjalan.

### 2.3 ❌ DILARANG MENAMBAH PACKAGE LAIN

Daftar terlarang (kalau muncul keinginan memakainya, **berhenti dan tanya**):

| Package | Kenapa dilarang |
|---|---|
| `provider`, `riverpod`, `bloc`, `get`, `mobx` | Modul III menguji `setState` murni. State management eksternal = nilai hilang |
| `get_it`, `injectable` | Tidak dipakai, over-engineering |
| `dio` | Modul V menguji `http` |
| `go_router`, `auto_route` | Modul IV menguji `Navigator` manual |
| `google_maps_flutter`, `flutter_map` | Bukan bagian Modul VII |
| `firebase_*` | Bukan bagian modul mana pun |
| `google_generative_ai`, `google_ai` | Fitur AI sudah dihapus |
| `freezed`, `json_serializable`, `equatable` | Tidak perlu; `fromJson` ditulis manual (itu yang diuji) |
| `cached_network_image`, `flutter_svg` | `Image.network` biasa sudah cukup |
| `sqflite`, `isar`, `objectbox` | Modul VI menguji `hive` |
| `flutter_bloc`, `stacked` | Sama seperti di atas |
| `url_launcher`, `share_plus`, `image_picker` | Tidak ada di kebutuhan modul |
| `permission_handler` | `geolocator` sudah punya API permission sendiri |

### 2.4 Plugin native yang WAJIB dikonfigurasi

| File | Perubahan |
|---|---|
| `android/app/build.gradle.kts` | `minSdk = 23`, **core library desugaring** |
| `android/app/src/main/AndroidManifest.xml` | Permission lokasi + notifikasi + 3 `<receiver>` |
| `pubspec.yaml` | Blok `flutter: assets:` |

---

## 3. ARSITEKTUR FOLDER — FINAL

Setiap file **hanya boleh dimiliki satu orang**. Tanda `[O1]` = Orang 1, `[O2]` = Orang 2.

```
geezus/
├── pubspec.yaml                                   [O2]
├── assets/
│   ├── images/
│   │   ├── logo_geezus.png                        [O2]  (512×512)
│   │   └── empty_state.png                        [O2]  (400×400)
│   └── data/
│       └── exercises_fallback.json                [O2]  (cadangan kalau API mati)
├── android/
│   ├── app/build.gradle.kts                       [O2]
│   └── app/src/main/AndroidManifest.xml           [O2]
├── lib/
│   ├── main.dart                                  [O1]
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_colors.dart                    [O1]
│   │   │   ├── app_decorations.dart               [O1 · v3.2]
│   │   │   └── app_theme.dart                     [O1]
│   │   └── widgets/
│   │       ├── app_text_field.dart                [O1]
│   │       ├── app_button.dart                    [O1]
│   │       ├── stat_card.dart                     [O1]
│   │       ├── section_header.dart                [O1]
│   │       ├── remote_image.dart                  [O2 · v3.4]
│   │       └── empty_state.dart                   [O2]
│   ├── models/
│   │   ├── user.dart                              [O1]
│   │   ├── workout_run.dart                       [O1]
│   │   ├── workout_run.g.dart                     [O1]  (generated)
│   │   └── exercise.dart                          [O2]
│   ├── services/
│   │   ├── prefs_service.dart                     [O1]
│   │   ├── auth_service.dart                      [O1]
│   │   ├── api_service.dart                       [O2]
│   │   ├── weather_service.dart                   [O2]
│   │   ├── notification_service.dart              [O2]
│   │   └── location_service.dart                  [O2]
│   ├── data/
│   │   └── dummy_locations.dart                   [O2]
│   ├── features/
│   │   ├── auth/views/login_screen.dart           [O1]
│   │   ├── run/
│   │   │   ├── views/run_screen.dart              [O1]
│   │   │   ├── views/add_run_screen.dart          [O1]
│   │   │   └── views/run_detail_screen.dart       [O2]
│   │   ├── exercise/
│   │   │   ├── views/exercise_screen.dart         [O2]
│   │   │   └── views/exercise_detail_screen.dart  [O2]
│   │   ├── lbs/views/nearby_screen.dart           [O2]
│   │   ├── profile/views/profile_screen.dart      [O1]
│   │   └── guide/views/guide_screen.dart          [O2]
│   └── shared/
│       └── root_navigation.dart                   [O1]
└── test/
    └── widget_test.dart                           [O1]
```

**Folder yang HARUS DIHAPUS** (di Hari 1, oleh Orang 2):
`lib/features/boss_battle/` dan `lib/features/ai_coach/`.
`lib/features/tracking/` juga dihapus — isinya `live_run_screen.dart` digantikan `features/run/`.

---

## 4. KONVENSI KODE — WAJIB

| Aspek | Aturan |
|---|---|
| **Bahasa komentar** | Indonesia, singkat, jelaskan **kenapa** bukan **apa** |
| **Bahasa teks UI** | Indonesia (`"Mulai Lari"`, `"Simpan"`) |
| **Nama class/file** | Inggris, `PascalCase` / `snake_case.dart` |
| **Warna** | ❌ **DILARANG** `Color(0xFF...)` di dalam file `features/`. Semua lewat `AppColors` |
| **Angka statis** | ❌ Dilarang hardcode data palsu di UI. Data harus dari Hive / API / konstanta di `data/` |
| **Import** | Urut: `dart:` → `package:flutter/` → `package:<lain>/` → import lokal |
| **Private** | Method/field internal pakai `_` prefix |
| **Dispose** | Setiap `TextEditingController` / `ScrollController` / `StreamSubscription` **wajib** di-`dispose()` |
| **Async** | ❌ Dilarang `await` tanpa `try-catch` di fungsi yang memanggil API/GPS |
| **Null safety** | ❌ Dilarang `!` pada nilai yang bisa null dari API. Pakai `??` atau cek |
| **Error UI** | Setiap kegagalan harus terlihat user: `SnackBar` atau state error, bukan `print()` |
| **`print()`** | Hanya boleh saat debugging; **hapus sebelum commit** |
| **Komentar sampah** | ❌ Dilarang `// WAJIB DI-COMMENT`, `// Comment`, `// TODO` tanpa nama |
| **Baris** | Maksimal ~300 baris per file. Lebih dari itu → pecah widget jadi method/file |

---

## 5. KONTRAK ANTARMUKA — TANDA TANGAN KODE

> **Ini perjanjian mengikat.** Orang 1 menulis file bertanda `[O1]`, Orang 2 boleh langsung
> `import` dan memakainya **sebelum** file itu jadi, asalkan signature-nya persis seperti di bawah.
> Kalau perlu mengubah signature → **bicara dulu**, jangan langsung ubah.

### 5.1 `core/theme/app_colors.dart` [O1]

```dart
import 'package:flutter/material.dart';

abstract class AppColors {
  static const Color primary    = Color(0xFF6C5CE7);
  static const Color bg         = Color(0xFF121212);
  static const Color surface    = Color(0xFF1E1E2C);
  static const Color surfaceAlt = Color(0xFF2D2B55);
  static const Color action     = Color(0xFF00B894);
  static const Color danger     = Color(0xFFFF5252);
  static const Color warning    = Color(0xFFFFB020);
  static const Color textMuted  = Color(0xFF9E9E9E);
  static const Color textMain   = Color(0xFFECECEC);
}
```

> ❗ Warna `#00FFA3` (damage) **tidak ada lagi** — fitur game sudah dihapus.

### 5.2 `models/user.dart` [O1]

```dart
class User {
  final String username;
  final String name;
  final String email;
  final int avatarId;

  const User({
    required this.username,
    required this.name,
    required this.email,
    this.avatarId = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        username: json['username'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        avatarId: json['avatar_id'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'username': username,
        'name': name,
        'email': email,
        'avatar_id': avatarId,
      };
}
```

### 5.3 `models/workout_run.dart` [O1]

```dart
import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class WorkoutRun extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final DateTime date;
  @HiveField(2) final double distanceKm;
  @HiveField(3) final int durationSec;
  @HiveField(4) final int steps;
  @HiveField(5) final String workoutType;   // 'Easy Run', 'Interval', ...

  WorkoutRun({
    required this.id,
    required this.date,
    required this.distanceKm,
    required this.durationSec,
    required this.steps,
    required this.workoutType,
  });

  /// detik per km. Jaga-jaga kalau jarak 0.
  double get paceSecPerKm => distanceKm <= 0 ? 0 : durationSec / distanceKm;

  /// "5'30\"/km"
  String get paceText { /* implementasi di O1-08 */ }

  /// "5.24 km"
  String get distanceText { /* implementasi di O1-08 */ }
}

const String kRunsBox = 'runs';
```

> ❗ **Tidak ada** field/getter `damage`. Fitur game sudah dihapus.

### 5.4 `models/exercise.dart` [O2]

```dart
class Exercise {
  final int id;
  final String name;          // dari translations[language==2].name, fallback translations[0].name
  final String description;   // HTML sudah dibersihkan jadi teks biasa
  final String category;      // category.name
  final String imageUrl;      // images[0].image — resolusi penuh, BISA 3 MB
  final String thumbnailUrl;  // images[0].thumbnails.small — 200×200, dipakai di daftar
  final String mediumUrl;     // images[0].thumbnails.medium — 400×400, dipakai di detail
  final List<String> muscles; // muscles[].name_en ?? muscles[].name
  final List<String> equipment;

  const Exercise({/* ... */});

  /// true kalau ada gambar yang bisa dimuat (dihitung dari thumbnailUrl).
  bool get hasImage => thumbnailUrl.isNotEmpty;

  factory Exercise.fromJson(Map<String, dynamic> json) { /* O2-05 */ }
}
```

> **Kenapa ada tiga field gambar?** `image` adalah file asli — pada data wger ada yang
> **3,4 MB**. Memuat 20 gambar seperti itu di daftar = puluhan MB, dan di HP lambat
> gambar terlihat "tidak pernah muncul". `thumbnails.small` hanya ±8–25 KB.
> Kalau `thumbnails` tidak ada, isi `thumbnailUrl` dengan `imageUrl`.

### 5.5 `services/prefs_service.dart` [O1]

```dart
class PrefsService {
  static Future<void> setLoggedIn(bool value);
  static Future<bool> isLoggedIn();
  static Future<void> setUsername(String value);
  static Future<String?> getUsername();
  static Future<void> setDistanceUnit(String value);   // 'km' | 'mi'
  static Future<String> getDistanceUnit();
  static Future<void> clear();
}
```

### 5.6 `services/auth_service.dart` [O1]

```dart
class AuthService {
  /// true kalau username & password cocok dengan akun dummy.
  static Future<bool> login(String username, String password);

  /// hapus session di PrefsService.
  static Future<void> logout();

  /// true kalau session masih ada.
  static Future<bool> checkSession();
}
```
Akun dummy yang terdaftar (**wajib ini, jangan diubah** — dipakai untuk demo):
`budi123` / `password123` dan `sari123` / `password123`.

### 5.7 `services/api_service.dart` [O2]

```dart
class ApiService {
  /// GET /exerciseinfo/?format=json&language=2&limit=30
  /// hanya item dengan images tidak kosong, maks 20 item.
  static Future<List<Exercise>> getExercises();

  /// GET /exerciseinfo/{id}/?format=json
  static Future<Exercise> getExerciseDetail(int id);

  /// Baca assets/data/exercises_fallback.json → dipakai kalau internet mati.
  static Future<List<Exercise>> getFallbackExercises();
}
```

### 5.8 `services/notification_service.dart` [O2]

```dart
class NotificationService {
  factory NotificationService();          // singleton

  Future<void> init();
  Future<void> showInstantNotification({required String title, required String body});

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  });

  Future<void> cancelNotification(int id);
}
```

> **Catatan implementasi (v23 API):** `flutter_local_notifications: ^23.x` memakai **named
> parameter** — `show(id:, title:, body:, notificationDetails:)`,
> `zonedSchedule(id:, title:, body:, scheduledDate:, notificationDetails:, androidScheduleMode:)`,
> `cancel(id:)`. Contoh posisional dari tutorial lama tidak akan compile. Detail lengkap +
> tabel perbandingan ada di `TUGAS_ORANG_2.md` § O2-07.

### 5.9 `services/location_service.dart` [O2]

```dart
class LocationService {
  static Future<bool> isServiceEnabled();
  static Future<bool> ensurePermission();       // true kalau granted
  static Future<Position> getCurrentPosition(); // lempar Exception kalau gagal
  static String formatDistance(double meters);  // "84 m" | "1.2 km"
  static double distanceInMeters(double lat1, double lng1, double lat2, double lng2);
}
```

### 5.10 `data/dummy_locations.dart` [O2]

```dart
class LocationData {
  final String name;
  final String type;      // 'Track' | 'Stadion' | 'Taman' | 'Lapangan' | 'GOR' | 'Embung'
  final double lat;
  final double lng;
  final String note;      // keterangan singkat, boleh kosong
  const LocationData({required this.name, required this.type,
                      required this.lat, required this.lng, this.note = ''});
}

/// Titik lari di Yogyakarta — 14 titik, lihat §15.1 untuk daftarnya.
const List<LocationData> dummyLocations = [ /* O2-09 */ ];

/// Jarak (meter) di bawah ini dianggap "sudah di lokasi".
const double kNearbyThresholdMeters = 150;
```

### 5.11 Konstanta bersama

```dart
// dipakai bersama, didefinisikan di file masing-masing
const String kRunsBox = 'runs';   // [O1] models/workout_run.dart
```

---

## 6. SPESIFIKASI API — SUDAH DIVERIFIKASI

### 6.1 Kenapa ambil dari internet, bukan bikin sendiri

| Pertimbangan | Keputusan |
|---|---|
| Modul V menguji konsumsi REST API | **Wajib** pakai API eksternal. Bikin backend sendiri = tidak ada yang diuji |
| Data milik user (riwayat lari, session) | Tetap **lokal** (Hive + SharedPreferences) = Modul VI |
| Konten referensi (library latihan) | **Eksternal** = Modul V |

Pembagian ini persis yang diajarkan modul: **API untuk data referensi, lokal untuk data milik user.**

### 6.2 API UTAMA — wger.de

| Item | Nilai |
|---|---|
| Base URL | `https://wger.de/api/v2` |
| Butuh API key? | **Tidak** |
| Butuh login? | **Tidak** (read-only terbuka) |
| Speed test | ~1.7 detik untuk 30 item (377 KB) |
| Dokumentasi | `https://wger.de/api/v2/` |

**Endpoint 1 — daftar:**

```
GET https://wger.de/api/v2/exerciseinfo/?format=json&language=2&limit=30
```

**Endpoint 2 — detail:**

```
GET https://wger.de/api/v2/exerciseinfo/{id}/?format=json
```

**Bentuk JSON item (hasil observasi nyata):**

```json
{
  "id": 12,
  "category": { "id": 12, "name": "Legs" },
  "muscles": [
    { "id": 9, "name": "Oberschenkel", "name_en": "Quadriceps", "is_front": true }
  ],
  "equipment": [ { "id": 3, "name": "Machine" } ],
  "images": [
    {
      "id": 5,
      "image": "https://wger.de/media/exercise-images/12/xxx.webp",
      "is_main": true,
      "thumbnails": {
        "small": "https://wger.de/media/exercise-images/12/xxx.webp.200x200_q85.png",
        "medium": "https://wger.de/media/exercise-images/12/xxx.webp.400x400_q85.png"
      }
    }
  ],
  "translations": [
    { "id": 1, "language": 12, "name": "Adduction de hanche assise", "description": "<p>...</p>" },
    { "id": 2, "language": 2,  "name": "Seated Hip Adduction",       "description": "<p>...</p>" }
  ]
}
```

**Catatan penting yang WAJIB ditangani:**

| Jebakan | Penanganan |
|---|---|
| Nama **tidak** ada di root, harus dari `translations` | Ambil elemen dengan `language == 2` (Inggris). Kalau tidak ada → `translations[0]` |
| Hanya **~48 dari 100** latihan punya gambar | Filter: hanya ambil yang `images` tidak kosong |
| **Gambar asli bisa 3 MB** (`.png` resolusi penuh) | **Jangan** pakai `images[0].image` di daftar. Pakai `images[0].thumbnails.small` (200×200, ±8–25 KB). Detail pakai `thumbnails.medium` (400×400). Tambah `cacheWidth` supaya dekode hemat memori |
| Bentuk thumbnail bisa `.png.200x200_q85.jpg` | Jangan menebak ekstensi dari nama file — pakai URL apa adanya dari JSON |
| Gambar berformat **`.webp`** | Flutter mendukung `webp` — aman, tidak perlu konversi |
| `wger.de` **tidak** mengirim header CORS di `/media/` | Di web, `Image.network` gagal. Pasang `webHtmlElementStrategy: WebHtmlElementStrategy.fallback` → Flutter jatuh ke tag `<img>` dan gambar tetap tampil. Tidak berpengaruh di Android |
| `description` berisi **HTML** (`<p>`, `<br>`, `<b>`) | Bersihkan dengan regex `RegExp(r'<[^>]*>')` lalu rapikan spasi |
| Respons 377 KB untuk 30 item | Ambil `limit=30`, filter, batasi tampil **maks 20 item** |
| `404` kalau id tidak ada | Lempar `Exception('Latihan tidak ditemukan')` |

### 6.3 API PENDUKUNG (OPSIONAL) — Open-Meteo

Dipakai untuk kartu **"Cuaca Saat Lari"** di tab Nearby. Relevan karena memakai koordinat GPS yang sudah didapat.

```
GET https://api.open-meteo.com/v1/forecast
    ?latitude={lat}&longitude={lng}
    &current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code
    &timezone=Asia%2FJakarta
```

Respons:
```json
{ "current": { "temperature_2m": 28.4, "relative_humidity_2m": 79,
               "wind_speed_10m": 6.1, "weather_code": 3 } }
```

| Item | Nilai |
|---|---|
| API key | Tidak perlu |
| Speed | < 300 ms |
| Status | **OPSIONAL** — kalau waktu mepet, lewati. Jangan sampai mengorbankan Modul VII |

### 6.4 Rencana cadangan (WAJIB ADA)

Kalau internet mati saat demo, aplikasi **tidak boleh** kosong. Karena itu:

1. `assets/data/exercises_fallback.json` berisi 10 latihan (bentuk JSON sama seperti wger)
2. `ApiService.getFallbackExercises()` membaca file itu
3. Di `ExerciseScreen`: kalau API gagal **dan** tidak ada cache → tampilkan error + tombol
   **"Muat Data Cadangan"** yang memanggil `getFallbackExercises()`

Ini bukan curang — ini *graceful degradation*, dan bisa dijual sebagai nilai tambah saat presentasi.

---

## 7. URUTAN EKSEKUSI — IKUTI NOMOR

### 7.1 Grafik ketergantungan

```
[S0] Bootstrap  ──┬──> O1-01..O1-08 (pondasi, O1) ──> O1-09..O1-17 (fitur O1)
                  └──> O2-00..O2-09 (stub+konfigurasi, O2) ──> O2-10..O2-17 (fitur O2)
                        │
                        └── O2 wajib kirim STUB (O2-00) di S0 agar O1 bisa compile
```

### 7.2 Tabel urutan

| Tahap | Orang 1 | Orang 2 | Syarat mulai |
|---|---|---|---|
| **S0 · Bootstrap** (Hari 1 pagi) | `O1-01` `O1-02` `O1-03` `O1-04` `O1-05` `O1-06` `O1-07` `O1-08` | `O2-00` **(stub, paling awal)** `O2-01` `O2-02` `O2-03` `O2-04` `O2-05` `O2-06` | — |
| **S1** (Hari 1 sore) | `O1-09` `O1-10` `O1-11` `O1-12` | `O2-07` `O2-08` `O2-09` | S0 selesai |
| **S2** (Hari 2) | `O1-13` Login | `O2-10` ExerciseScreen | S1 selesai |
| **S3** (Hari 3) | `O1-14` RunScreen | `O2-11` ExerciseDetail | S2 selesai |
| **S4** (Hari 4) | `O1-15` AddRun | `O2-12` NearbyScreen | S3 selesai |
| **S5** (Hari 5) | `O1-16` Profile | `O2-13` `O2-14` | S4 selesai |
| **S6 · Merge** (Hari 6) | bantu integrasi | perbaikan integrasi | semua task inti selesai |
| **S7 · Polish** (Hari 7) | `O1-17` test + README | `O2-15` (opsional) `O2-16` `O2-17` uji device | S6 selesai |

### 7.4 Keseimbangan beban

| | Orang 1 | Orang 2 |
|---|---|---|
| Jumlah file | 18 | 16 |
| Est. baris kode | ~1555 | ~1560 |
| Jumlah screen | 4 (Login, Run, AddRun, Profile) | 5 (Exercise, ExerciseDetail, Nearby, Guide, RunDetail) |
| File pendukung | 14 (tema, 4 widget, 3 model, 2 service, main, root_nav, test) | 11 (3 native/config, 2 model+data, 4 service, 2 pendukung) |
| Task | 17 (`O1-01` … `O1-17`) | 18 (`O2-00` … `O2-17`) |
| Modul dipegang | I, III, IV, VI | II, III, V, VII |
| Jenis kesulitan | **Banyak**, tapi berpola & berulang | **Sedikit**, tapi konfigurasi native rawan |
| Risiko utama | Generate adapter Hive gagal | Notifikasi terjadwal & permission GPS |

**Selisih beban: 0,3%.** Seimbang.

> Pembagian ini bukan sembarang bagi. Orang 1 memegang semua yang **lokal dan berpola**
> (form, list, CRUD). Orang 2 memegang semua yang **eksternal dan rawan** (internet, GPS, OS).
> Karena risiko Orang 2 lebih tinggi per baris, jumlah barisnya dibuat sedikit lebih sedikit.

### 7.3 ⚠️ STUB WAJIB DI HARI 1

`root_navigation.dart` (milik Orang 1) meng-`import` screen milik Orang 2. Supaya Orang 1 bisa
`flutter run` di Hari 1, **Orang 2 wajib membuat 4 file stub ini paling lambat sebelum S1**:

```
lib/features/exercise/views/exercise_screen.dart        → class ExerciseScreen extends StatelessWidget
lib/features/exercise/views/exercise_detail_screen.dart → class ExerciseDetailScreen extends StatefulWidget
lib/features/lbs/views/nearby_screen.dart               → class NearbyScreen extends StatefulWidget
lib/features/run/views/run_detail_screen.dart           → class RunDetailScreen extends StatefulWidget
lib/services/notification_service.dart                  → class NotificationService { init() kosong }
```

Isi stub cukup: `Scaffold(appBar: AppBar(title: Text('...')), body: Center(child: Text('segera hadir')))`.
**Stub harus compile.** Ini tugas paling awal Orang 2.

---

## 8. PETA CAKUPAN MODUL I–VII

Ini bukti bahwa **semua** materi modul terpakai. Dipakai saat presentasi.

| Modul | Materi | Diwujudkan di | PIC |
|---|---|---|---|
| **I** | Setup, run emulator/device | `flutter run` jalan, `flutter doctor` bersih | O1 |
| **II** | 23 widget (lihat §9) | Seluruh UI | O1 + O2 |
| **III** | State, controller, conditional, model, SnackBar, styling dinamis, widget reusable | Login (O1), AddRun (O1), ExerciseScreen 4-state (O2) | O1 + O2 |
| **IV** | `push` `pop` `pushReplacement` `pushAndRemoveUntil`, passing data, BottomNavigationBar | Semua navigasi | O1 |
| **V** | `http` GET, `jsonDecode`, async, `initState`, loading, try-catch, `static` service, `fromJson`, detail by id | `ExerciseScreen` + `ExerciseDetailScreen` | O2 |
| **VI** | SharedPreferences (session) + Hive CRUD + `ValueListenableBuilder` | Login session (O1), riwayat lari (O1) | O1 |
| **VII** | Local notification immediate + scheduled, geolocator permission/posisi/jarak | `NearbyScreen` | O2 |

---

## 9. CHECKLIST WIDGET MODUL II

Cari dengan `grep` saat verifikasi. Semua harus ketemu di kode **dan tampil di layar**.

| # | Widget | File penanggung jawab | PIC |
|---|---|---|---|
| 1 | `MaterialApp` | `main.dart` | O1 |
| 2 | `Scaffold` + `AppBar` (`leading`/`title`/`actions`) | `login_screen` (O1), `exercise_detail_screen` pakai `actions` (O2) | O1+O2 |
| 3 | `Container` | `stat_card.dart` (O1), kartu lokasi `nearby_screen` (O2) | O1+O2 |
| 4 | `SizedBox` | semua screen | O1+O2 |
| 5 | `Center` / `Align` | `login_screen` (O1), `empty_state.dart` (O2) | O1+O2 |
| 6 | `Column` | semua screen | O1+O2 |
| 7 | `Row` | `stat_card.dart` (O1), item lokasi (O2) | O1+O2 |
| 8 | `Stack` | `profile_screen.dart` — avatar + `Positioned` badge kamera | **O1** |
| 9 | `Text` | semua | O1+O2 |
| 10 | `TextButton` | `login_screen` "Lupa password?" (O1), `exercise_detail_screen` `actions` (O2) | O1+O2 |
| 11 | `OutlinedButton` | `login_screen` tombol biometrik | **O1** |
| 12 | `ElevatedButton` | semua aksi utama | O1+O2 |
| 13 | `Icon` | semua | O1+O2 |
| 14 | `Image.asset` | `empty_state.dart` (O2), `login_screen` logo (O1) | O1+O2 |
| 15 | `Image.network` | `exercise_screen` thumbnail, `exercise_detail_screen` gambar besar | **O2** |
| 16 | `TextField` | `exercise_screen` kolom pencarian | **O2** |
| 17 | `TextFormField` | `login_screen` + `add_run_screen` (validator) | **O1** |
| 18 | `ListView` | `guide_screen.dart` daftar statis | **O2** |
| 19 | `ListView.builder` | `run_screen` riwayat (O1), `exercise_screen` list (O2) | O1+O2 |
| 20 | `ListTile` | `run_screen` (O1), `exercise_screen` (O2) | O1+O2 |
| 21 | `GridView` | `profile_screen` grid 7 hari statistik | **O1** |
| 22 | `GridView.builder` | `run_screen` workout library 6 kartu | **O1** |
| 23 | `SingleChildScrollView` | `login_screen` (O1), `nearby_screen` + `exercise_detail_screen` (O2) | O1+O2 |

---

## 10. ATURAN GIT & KOORDINASI

### 10.1 Branch

```
main                      ← stabil, harus selalu bisa di-run
├── feat/core-auth-run    ← ORANG 1
└── feat/api-lbs-native   ← ORANG 2
```

### 10.2 Aturan commit

```
format : <tipe>(<area>): <ringkasan>
contoh : feat(auth): validasi form login + border merah saat gagal
         fix(run): pace salah hitung kalau jarak 0
         chore(native): tambah permission lokasi ke manifest
tipe   : feat | fix | chore | docs | test | refactor
```

- ❌ Jangan `push` langsung ke `main`
- ✅ Sebelum mulai kerja: `git pull origin main && git rebase main`
- ✅ Merge ke `main` hanya kalau `flutter analyze` **0 error**

### 10.3 Larangan konflik

| Aturan | Alasan |
|---|---|
| Satu file = satu pemilik (§3) | Tidak ada dua orang edit file sama |
| File di luar §3 → **tanya dulu** | Cegah file nyasar |
| Jangan `git push --force` | Riwayat aman |
| Jangan revert perubahan orang lain | Hormati pekerjaan |

### 10.4 Titik sambung (hanya 1 arah: O2 → O1)

| File milik O1 | O2 butuh apa | Cara |
|---|---|---|
| — | — | **Tidak ada.** O2 tidak butuh mengubah file O1 |

`root_navigation.dart` (O1) meng-import screen O2 → sudah diatasi dengan **stub** (§7.3).

---

## 11. DEFINITION OF DONE — GLOBAL

Proyek dianggap selesai kalau **semua** baris ini ✅:

### Build & kualitas
- [ ] `flutter analyze` → **0 error, 0 warning**
- [ ] `flutter test` → **semua lulus**
- [ ] `flutter build apk --debug` → sukses
- [ ] `flutter run` jalan di emulator **dan** HP fisik
- [ ] `grep -r "Color(0xFF" lib/features/` → **kosong** (semua lewat `AppColors`)
- [ ] `grep -r "print(" lib/` → **kosong**
- [ ] `grep -r "WAJIB DI-COMMENT\|// Comment\|TODO" lib/` → **kosong**
- [ ] Folder `boss_battle/`, `ai_coach/`, `tracking/` **sudah tidak ada**

### Modul I — Setup
- [ ] `flutter doctor` tidak ada tanda merah untuk Android
- [ ] Hot reload berfungsi

### Modul II — Widget
- [ ] Ke-23 widget §9 ketemu semua lewat `grep`
- [ ] Tidak ada `RenderFlex overflow` (uji layar 4.7" + landscape)
- [ ] `Image.network` punya `errorBuilder` dan `loadingBuilder`
- [ ] `Image.asset` tidak ada yang merah/blank

### Modul III — State & Data
- [ ] Login `StatefulWidget` + `TextEditingController` + `setState` + `dispose()`
- [ ] Password salah → `SnackBar` **dan** border merah
- [ ] Model `User` dipakai (bukan string literal)
- [ ] `AppTextField` dipakai ≥ 2 tempat (login + add_run)
- [ ] `ExerciseScreen` punya **4 state**: loading / error / empty / loaded
- [ ] Form `AddRun` menolak input kosong via `validator`

### Modul IV — Navigation
- [ ] `Navigator.push` ✅ `pop` ✅ `pushReplacement` ✅ `pushAndRemoveUntil` ✅ (dibuktikan di demo)
- [ ] Passing data via constructor: `User`, `WorkoutRun`, `Exercise` (minimal 2)
- [ ] `BottomNavigationBar` 4 tab, index di `setState`
- [ ] Setelah login → back **tidak** kembali ke login
- [ ] Setelah logout → back **tidak** kembali ke home

### Modul V — HTTP
- [ ] Data list dari API `wger.de` **bukan** dummy lokal
- [ ] `CircularProgressIndicator` tampil saat loading
- [ ] Mode pesawat → muncul error + tombol retry, **tidak crash**
- [ ] `ApiService` memakai `static` method
- [ ] `factory fromJson` ada di `Exercise`
- [ ] Detail page memanggil endpoint **berbeda** (`/exerciseinfo/{id}/`)
- [ ] `Image.network` menampilkan gambar dari wger

### Modul VI — Local Storage
- [ ] Tutup app → buka lagi → **masih login**
- [ ] Logout → session hilang
- [ ] Riwayat run tetap ada setelah app ditutup
- [ ] CRUD Hive 4/4: **C**reate, **R**ead, **U**pdate, **D**elete — bisa didemo
- [ ] Pakai `ValueListenableBuilder`, bukan `setState` manual
- [ ] `@HiveType` + `@HiveField` + `WorkoutRunAdapter` ada di `workout_run.g.dart`
- [ ] Distance unit ('km'/'mi') bertahan setelah app ditutup

### Modul VII — Notification & LBS
- [ ] Notifikasi **instant** muncul saat tombol ditekan
- [ ] Notifikasi **scheduled** muncul walau app ditutup (di HP fisik)
- [ ] Permission notifikasi diminta saat pertama buka
- [ ] GPS mati → `SnackBar` "GPS tidak aktif"
- [ ] Permission ditolak → ditangani (`denied` + `deniedForever`)
- [ ] Jarak dihitung & **diurutkan** dari terdekat
- [ ] Lokasi < 150 m di-highlight hijau
- [ ] Reminder berisi nama lokasi yang dipilih

---

## 12. TROUBLESHOOTING

| Gejala | Penyebab | Solusi |
|---|---|---|
| `hive_generator` gagal / adapter tidak terbentuk | `build_runner` versi terlalu baru | `flutter clean` → turunkan `build_runner: ^2.4.13` → `dart run build_runner build --delete-conflicting-outputs` |
| `MissingPluginException` di SharedPreferences | Belum hot restart | Stop app → `flutter run` ulang (bukan hot reload) |
| Notifikasi scheduled tidak muncul | Emulator membatasi exact alarm | Uji di **HP fisik**; cek `SCHEDULE_EXACT_ALARM` & `USE_EXACT_ALARM` sudah ada |
| Build gagal: `desugaring` | `build.gradle.kts` belum diisi | `O2-02` belum selesai |
| App force close saat buka Nearby | Permission lokasi belum di manifest | `O2-03` belum selesai |
| `Image.network` kosong semua | Latihan yang difilter tidak punya gambar | Cek filter `images.isNotEmpty` |
| API lambat > 5 detik | wger sedang lambat | Naikkan timeout ke 20 detik; sediakan tombol "Muat Data Cadangan" |
| `RenderFlex overflowed` | `Column` tanpa scroll + keyboard | Bungkus `SingleChildScrollView` |
| Gradle build lambat pertama kali | Normal | Sabar; build kedua lebih cepat |

---

## 13. CHANGELOG

| Versi | Tanggal | Perubahan |
|---|---|---|
| v1.0 | 21 Nov 2026 | Dokumen awal — 5 tab, termasuk Boss Battle & AI Coach |
| v2.0 | 21 Nov 2026 | Hapus fitur **game** (Boss Battle) & **AI** (AI Coach). Tab jadi 4 |
| **v3.0** | **21 Nov 2026** | **Pecah jadi 3 file (induk + 2 tugas). API ditetapkan: `wger.de` (diverifikasi) + Open-Meteo opsional. Tech stack dikunci dengan versi. Pembagian beban disamakan (O1 1555 baris / O2 1560 baris). Tab "Community" → "Latihan". |
| v3.1 | 23 Nov 2026 | Audit hasil kerja Orang 1 (commit `8e752a7`) — 3 penyimpangan diperbaiki: (1) `EmptyState` tidak sesuai kontrak §5.3, (2) `GridView.builder` di `profile_screen` melanggar Modul II-21, (3) aset `logo_geezus.png` & `empty_state.png` belum ada. Ditambah catatan API v23 (`named parameter`) di §5.8. |
| v3.2 | 23 Nov 2026 | **Rombak UI jadi modern.** Design token baru (`app_decorations.dart`), tema global ditulis ulang, 5 komponen di-restyle, semua layar di-restyle. **Tidak ada perubahan logika/fitur** — peta Modul I–VII tetap 100%. Detail di §14. |
| v3.3 | 23 Nov 2026 | **Perbaikan gambar latihan yang tidak muncul.** Akar masalah: (1) daftar memakai `images[0].image` yang bisa **3,4 MB** sehingga lambat/terlihat kosong, (2) `exercises_fallback.json` berisi URL gambar **karangan** yang semuanya 404, (3) di web wger tidak mengirim CORS. Perbaikan: pakai `thumbnails.small`/`medium` + `cacheWidth` + `webHtmlElementStrategy`, dan data cadangan digenerate ulang dari API asli. |
| v3.4 | 23 Nov 2026 | **LBS jadi fungsional + gambar dibuat tahan gagal.** (1) `dummy_locations.dart` naik dari 5 → **14 titik lari** di Sleman/Kota/Bantul, tiap titik punya `note`. (2) `nearby_screen` dirombak: daftar titik **langsung tampil** walau GPS belum diukur, titik bisa **dipilih**, ada kartu **jarak + estimasi jalan kaki**, status `DIPILIH` / `DEKAT` (<150 m) di tiap baris. (3) Widget baru `core/widgets/remote_image.dart`: skeleton, retry otomatis sekali, tap-untuk-coba-lagi. (4) `prefer` (web) / `fallback` (Android) untuk CORS. Detail di §15. |

---

## 13.1 CATATAN AUDIT ORANG 1 (v3.1)

Ketiga hal di bawah **sudah diperbaiki** sebelum Orang 2 mulai. Tidak perlu dikerjakan ulang,
tapi dicatat supaya kalian tidak mengulangi pola yang sama.

| # | File | Masalah | Perbaikan |
|---|---|---|---|
| 1 | `lib/core/widgets/empty_state.dart` | Field hanya `message`, tidak ada `Image.asset`, tidak ada tombol aksi — melanggar kontrak §5.3 | Ditulis ulang: `title`, `subtitle`, `actionLabel`, `onAction`; `Image.asset('assets/images/empty_state.png', height: 140)` + `errorBuilder` → `Icon(Icons.inbox_outlined)`; tombol `AppButton` hanya muncul kalau `actionLabel != null` |
| 2 | `lib/features/profile/views/profile_screen.dart` | `GridView.builder` — Modul II-21 mensyaratkan widget `GridView` biasa | Diganti `GridView` + `List<Widget>.generate(7, ...)` dengan `shrinkWrap: true` dan `NeverScrollableScrollPhysics()` |
| 3 | `assets/images/*.png` | `flutter analyze` gagal: aset dideklarasikan di `pubspec.yaml` tapi file tidak ada | Dibuat lewat skrip Python/PIL: `logo_geezus.png` 512×512 dan `empty_state.png` 400×400 |

**Pelajaran untuk kalian berdua:**

1. Kalau dokumen induk menulis signature lengkap, **copy signature-nya apa adanya** — jangan
   improvisasi nama field.
2. Modul II punya hitungan widget. **Widget dasar yang diminta modul harus muncul dalam bentuk
   dasarnya** (`GridView`, bukan `GridView.builder`), meski `.builder` lebih efisien.
   `ListView.builder` **boleh** dipakai di tempat lain — daftar lengkap ada di §9.
3. Setelah `flutter pub get` / deklarasi aset, langsung jalankan `flutter analyze`. Jangan
   menunda sampai akhir.

---

## 14. DESIGN SYSTEM (v3.2) — WAJIB DIPATUHI

UI sudah dirombak ke gaya **"athletic dark"**: latar hampir hitam, permukaan berlapis,
garis rambut (hairline) sebagai pengganti bayangan tebal, radius besar, dan satu warna aksen
gradien. Tujuannya bukan sekadar cantik — tujuannya supaya **layar baru otomatis konsisten**.

### 14.1 Tiga aturan yang tidak boleh dilanggar

1. **Jangan menulis `Color(0xFF...)` di dalam `lib/features/`.** Ambil dari `AppColors`.
   Satu-satunya pengecualian: `Colors.transparent` dan `Colors.white` untuk teks di atas
   gradien.
2. **Jangan menulis `BoxDecoration` manual untuk kartu.** Pakai
   `AppDecorations.card()`, `.hero()`, `.iconChip()`, atau `.pill()`.
3. **Jangan mengatur border/radius/padding input sendiri.** `AppTextField` dan
   `theme.inputDecorationTheme` sudah mengurus semuanya.

### 14.2 Token warna (`lib/core/theme/app_colors.dart`)

| Token | Nilai | Dipakai untuk |
|---|---|---|
| `bg` | `#0A0A0F` | latar paling belakang, `scaffoldBackgroundColor` |
| `surface` | `#14141C` | kartu, AppBar, bottom bar, kolom input |
| `surfaceAlt` | `#1E1D2B` | sel grid, kotak sorotan, dialog |
| `surfaceHigh` | `#272633` | chip, badge, SnackBar |
| `border` | putih 8% | garis rambut kartu |
| `borderStrong` | putih 15% | garis input & tombol outlined |
| `primary` | `#6C5CE7` | warna merek, isi tombol, FAB |
| `primaryLight` | `#8B7CFF` | **teks & ikon aksen** (kontras aman) |
| `action` | `#00D2A8` | status "dekat", metrik positif |
| `info` | `#4DD4FF` | metrik durasi |
| `warning` | `#FFC14D` | mode offline, peringatan |
| `danger` | `#FF5C7A` | hapus, error |
| `dangerDeep` | `#8C1F3D` | latar SnackBar error (teks putih) |
| `textMain` | `#F3F4F9` | teks utama |
| `textMuted` | `#9DA2B5` | teks sekunder |
| `textDim` | `#6B6F82` | label kecil, ikon pasif |

Gradien: `brandGradient` (tombol/aksen), `heroGradient` (panel hero),
`cardGradient` (kartu), `activeGradient` (sel aktif).

> **Catatan kontras:** `primary` di atas `bg` hanya ±3.9:1 — **jangan** dipakai untuk teks
> kecil. Untuk teks pakai `primaryLight` (±6.2:1) atau `textMain`.

### 14.3 Dekorasi (`lib/core/theme/app_decorations.dart`)

```dart
AppDecorations.card(radius: 18)              // kartu standar
AppDecorations.card(radius: 14, elevated: true) // + bayangan ungu
AppDecorations.hero()                        // panel gradien (beranda, panduan)
AppDecorations.iconChip(color: AppColors.action) // kotak ikon 14% warna
AppDecorations.pill()                        // chip label bulat
AppDecorations.glowCircle(AppColors.primary) // lingkaran cahaya latar
AppDecorations.glowFor(color)                // bayangan berwarna
```

Radius standar: `radiusSm` 12, `radiusMd` 18, `radiusLg` 24. Tombol = 16.

### 14.4 Skala teks (dari `theme.textTheme`)

| Gaya | Ukuran | Berat | Dipakai |
|---|---|---|---|
| `displayLarge` | 46 | 800 | angka raksasa (hero) |
| `headlineSmall` | 20 | 700 | judul layar |
| `titleLarge` | 17 | 700 | judul kartu |
| `bodyLarge` | 15 | 400 | isi |
| `bodyMedium` | 13.5 | 400 | isi sekunder |
| `bodySmall` | 12 | 400 | keterangan |
| `labelSmall` | 10.5 | 700 · ls 1.0 | label kapital ("TOTAL JARAK") |

Angka statistik memakai `FontFeature.tabularFigures()` supaya lebarnya stabil saat nilai
berubah (9.9 → 10.1 tidak menggeser layout).

### 14.5 Komponen (`lib/core/widgets/`)

| Komponen | Perubahan v3.2 |
|---|---|
| `AppButton` | gradien + bayangan aksen + `OutlinedButton` varian sekunder; tetap memakai `ElevatedButton` di dalamnya (**Modul II-12**) |
| `AppTextField` | radius 18, border selalu terlihat, fokus `primaryLight` 1.6px, `errorBorder` merah |
| `StatCard` | chip ikon + angka tabular + label kapital |
| `SectionHeader` | garis gradien 3.5px + pil aksi; `actionLabel` tanpa `onAction` jadi pil statis |
| `EmptyState` | lingkaran cahaya di belakang ilustrasi |

### 14.6 Yang **tidak** boleh berubah

Restyle v3.2 **tidak** mengubah logika apa pun. Hal-hal berikut tetap wajib ada:

- `GridView` polos di `profile_screen` (Modul II-21) dan `GridView.builder` di `run_screen`
- `ListView` polos di `guide_screen` (Modul II-18), `ListView.builder` di layar lain
- `ListView.builder` di `run_screen` tetap memakai `ListTile` (Modul II-15)
- `TextField` di `exercise_screen` (Modul II-17)
- `OutlinedButton` (Modul II-11), `ElevatedButton` (Modul II-12), `TextButton` (Modul II-13)
- `Image.asset` (Modul II-14) dan `Image.network` + `errorBuilder` (Modul V)
- `BottomNavigationBar` (Modul IV) — **bukan** `NavigationBar` Material 3
- Semua `setState`, validator, Hive, HTTP, notifikasi, dan GPS **tidak disentuh**

### 14.7 Cara memeriksa UI tanpa HP

```bash
flutter build web --release
py -3 -m http.server 8099 --directory build/web   # buka http://localhost:8099
```
Login demo: `budi123` / `password123`. Ini cukup untuk memeriksa layout & warna; GPS dan
notifikasi tetap harus diuji di HP fisik.

---

## 15. LBS + GAMBAR TAHAN GAGAL (v3.4)

### 15.1 Titik lari: 5 → 14

`data/dummy_locations.dart` sekarang memuat **14 titik lari nyata** di Yogyakarta, semuanya
punya koordinat asli (bukan karangan) dan bisa dipakai untuk mengukur jarak:

| Wilayah | Titik |
|---|---|
| Sleman (8) | Track Lari UPN, Jogging Track Babarsari, Stadion Maguwoharjo, Embung Tambakboyo, Lapangan Denggung, Taman Sinduadi, GOR UNY, Lapangan Pancasila UGM |
| Kota (5) | Stadion Mandala Krida, GOR Among Rogo, Stadion Kridosono, Taman Pelangi, Alun-Alun Kidul |
| Bantul (1) | Stadion Sultan Agung |

`LocationData` dapat field baru `note` (keterangan singkat, mis. "Track tartan 400 m, 6 lintasan").

**Untuk menambah titik:** cukup tambah satu entri di list — semua layar ikut otomatis karena
jumlah, urutan, dan jarak dihitung dari list ini (`kNearbyThresholdMeters = 150`).

### 15.2 Alur layar Nearby

```
buka tab Nearby
   ├─ daftar 14 titik LANGSUNG tampil (jarak = "belum diukur")
   ├─ titik pertama otomatis terpilih
   └─ kalau izin GPS sudah pernah diberikan → jarak diukur diam-diam (_autoMeasure)
         kalau belum → user menekan "Cek Lokasi Saya" (tidak memaksa dialog izin)

pilih titik lain → kartu "Lokasi Dipilih" + SnackBar memperbarui jarak
tombol berubah jadi "Ukur Ulang Jarak" setelah jarak terukur
```

Tiga keadaan baris di daftar:

| Keadaan | Tampilan |
|---|---|
| `DIPILIH` | gradien ungu + `Icons.check_circle` + border 1.4 |
| `DEKAT` (< 150 m) | gradien hijau + `Icons.near_me` |
| biasa | kartu standar |

Kartu "Lokasi Dipilih" menampilkan angka besar (`m` kalau < 1 km, `km` 1 desimal),
label `JARAK DARI POSISIMU`, estimasi jalan kaki (`jarak / 80 m per menit`), dan pil hijau
"Kamu sudah di area ini — siap mulai lari." bila < 150 m.

### 15.3 `_NearbyEntry.distanceMeters` bertipe **nullable**

Sebelum GPS diukur, jarak **tidak ada** — bukan 0. Karena itu `distanceMeters` adalah
`double?` dan turunannya (`isMeasured`, `isVeryClose`, `walkingEstimate`) menjaga nilai null.
Jangan diganti jadi `0.0`: nanti titik terjauh terlihat "sudah sampai".

Pengurutan `terdekat dulu` hanya dilakukan kalau posisi ada; tanpa posisi urutannya tetap
seperti di file data.

### 15.4 `core/widgets/remote_image.dart`

Satu-satunya cara menampilkan gambar dari internet. Jangan pakai `Image.network` langsung.

```dart
RemoteImage(
  url: exercise.thumbnailUrl,   // thumbnails.small 200×200, BUKAN images[0].image
  width: 58, height: 58,
  cacheWidth: 116,              // 58 dp × 2 untuk layar retina
  fallbackIcon: Icons.fitness_center,
)
```

Yang ditangani widget ini:

1. **Skeleton** gradien selama memuat, lalu fade-in — tidak ada kotak kosong.
2. **Retry otomatis satu kali** lewat `addPostFrameCallback` saat gagal.
3. Kalau tetap gagal → ikon + tulisan "Coba lagi" yang bisa ditekan.
4. `url` kosong → ikon biasa tanpa tombol (memang tidak ada gambar, bukan gagal).
5. `webHtmlElementStrategy`:
   - web → `prefer` (server wger tidak mengirim CORS untuk `/media/`, jadi elemen `<img>`
     HTML yang diunduh browser dipakai lebih dulu)
   - Android → `fallback` (tidak ada CORS di Android)

### 15.5 Prefetch thumbnail, 2 per giliran

`exercise_screen` memanggil `_prefetchThumbnails()` yang melakukan `precacheImage` **dua
gambar sekaligus** supaya tidak menembak 18 permintaan berbarengan. Jangan naikkan tanpa
mengukur — wger membatasi laju permintaan.

### 15.6 Kenapa ada baris yang gambarnya "kosong"

Sebagian ilustrasi wger adalah **gambar garis hitam di atas latar putih** (contoh:
`Bench-press-1.png` — hanya 14% piksel yang berisi tinta). Di ukuran 58×58 di atas tema
gelap, gambar seperti itu terlihat seperti kotak kosong padahal **berhasil dimuat**.

Cara memastikan sebuah gambar benar-benar gagal, jangan menebak dari tampilan:

```js
// di console browser
[...document.querySelectorAll('img')].map(i => [i.naturalWidth, i.currentSrc])
// naturalWidth > 0  → gambar BERHASIL diunduh dan didekode
```

Latihan yang **tidak punya foto sama sekali** di wger (±40% dari 979 latihan) memakai
`_NoPhotoBadge` — kotak abu-abu berisi huruf pertama nama latihan, supaya beda dengan
"gagal dimuat" yang menampilkan ikon + tombol "Coba lagi".

---

*Dokumen induk v3.4 — jangan diubah tanpa kesepakatan. Perubahan wajib masuk §13.*
