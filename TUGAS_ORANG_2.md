# TUGAS ORANG 2 — API, LBS, Notifikasi, Konfigurasi Native

> **Baca `PEMBAGIAN_TUGAS.md` (dokumen induk) lebih dulu.** Dokumen ini hanya berisi daftar kerjaanmu.
> Kalau ada pertentangan, dokumen induk yang menang.
>
> **Punya kamu:** 16 file · ±1560 baris · 5 screen
> **Tema tugas:** integrasi eksternal (internet, GPS, sistem notifikasi) + konfigurasi platform (Modul II, III, V, VII)

---

## RINGKASAN TUGASMU

| ID | Task | File | Modul | Estimasi |
|---|---|---|---|---|
| **O2-00** | **STUB 5 file (PALING AWAL)** | 5 file | — | 20 mnt |
| O2-01 | Dependency + assets | `pubspec.yaml` | — | 20 mnt |
| O2-02 | Desugaring Gradle | `android/app/build.gradle.kts` | VII | 20 mnt |
| O2-03 | Permission Manifest | `AndroidManifest.xml` | VII | 30 mnt |
| O2-04 | Aset gambar + EmptyState | `assets/`, `core/widgets/empty_state.dart` | II | 40 mnt |
| O2-05 | Model latihan | `models/exercise.dart` | V | 50 mnt |
| O2-06 | Service API | `services/api_service.dart` | V | 70 mnt |
| O2-07 | Service notifikasi | `services/notification_service.dart` | VII | 100 mnt |
| O2-08 | Service lokasi | `services/location_service.dart` | VII | 75 mnt |
| O2-09 | Data lokasi dummy | `data/dummy_locations.dart` | VII | 25 mnt |
| O2-10 | Layar Latihan | `features/exercise/views/exercise_screen.dart` | II, III, V | 110 mnt |
| O2-11 | Detail latihan | `features/exercise/views/exercise_detail_screen.dart` | II, IV, V | 75 mnt |
| O2-12 | Layar Nearby | `features/lbs/views/nearby_screen.dart` | II, VII | 150 mnt |
| O2-13 | Panduan | `features/guide/views/guide_screen.dart` | II | 40 mnt |
| O2-14 | Detail riwayat lari | `features/run/views/run_detail_screen.dart` | II, IV, VI | 65 mnt |
| O2-15 | Cuaca (OPSIONAL) | `services/weather_service.dart` | V | 40 mnt |
| O2-16 | Uji di HP fisik | — | VII | 45 mnt |
| O2-17 | Polish + analyze | — | — | 40 mnt |

---

## ⚠️ SEBELUM MULAI — BACA 6 HAL INI

1. **`O2-00` dikerjakan paling pertama.** Tanpa stub, Orang 1 tidak bisa `flutter run`.
2. **Warna hanya lewat `AppColors`** (import dari `core/theme/app_colors.dart`). Jangan tulis `Color(0xFF...)`.
3. **Jangan sentuh file Orang 1.** Daftar file kamu di bawah.
4. **`geolocator` akan crash kalau `O2-03` belum selesai.** Urutannya: O2-03 → O2-08 → O2-12.
5. **Notifikasi `zonedSchedule` hanya bisa diuji di HP fisik.** Emulator sering menolak exact alarm.
6. **API wajib punya fallback.** Internet mati saat demo = nilai hancur. `O2-04` menyiapkan JSON cadangan.

---

## FILE MILIKMU (jangan lewat)

```
pubspec.yaml
android/app/build.gradle.kts
android/app/src/main/AndroidManifest.xml
assets/images/logo_geezus.png
assets/images/empty_state.png
assets/data/exercises_fallback.json
lib/core/widgets/empty_state.dart
lib/models/exercise.dart
lib/services/api_service.dart
lib/services/weather_service.dart
lib/services/notification_service.dart
lib/services/location_service.dart
lib/data/dummy_locations.dart
lib/features/exercise/views/exercise_screen.dart
lib/features/exercise/views/exercise_detail_screen.dart
lib/features/lbs/views/nearby_screen.dart
lib/features/guide/views/guide_screen.dart
lib/features/run/views/run_detail_screen.dart
```

---

## O2-00 · STUB — KERJAKAN PALING PERTAMA ⚡

**Tujuan:** supaya Orang 1 bisa compile & run di Hari 1. **Ini prioritas tertinggi.**

Buat 5 file ini dengan isi **seminimal mungkin tapi compile**:

```dart
// lib/features/exercise/views/exercise_screen.dart
import 'package:flutter/material.dart';
class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Latihan — segera hadir')),
      );
}
```

```dart
// lib/features/lbs/views/nearby_screen.dart
import 'package:flutter/material.dart';
class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Nearby — segera hadir')),
      );
}
```

```dart
// lib/features/exercise/views/exercise_detail_screen.dart
import 'package:flutter/material.dart';
class ExerciseDetailScreen extends StatelessWidget {
  final int exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Detail — segera hadir')),
      );
}
```

```dart
// lib/features/run/views/run_detail_screen.dart
import 'package:flutter/material.dart';
import '../../../models/workout_run.dart';
class RunDetailScreen extends StatelessWidget {
  final WorkoutRun run;
  const RunDetailScreen({super.key, required this.run});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Detail lari — segera hadir')),
      );
}
```

```dart
// lib/services/notification_service.dart
class NotificationService {
  factory NotificationService() => _instance;
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  Future<void> init() async {}
}
```

**Kriteria selesai:**
- [ ] `flutter analyze` bersih setelah 5 file ini dibuat
- [ ] Nama class **persis** seperti di atas — Orang 1 sudah meng-`import` nama itu
- [ ] Sudah di-push ke branch `feat/api-lbs-native`

> Kalau stub tidak ada, Orang 1 memblokir semua orang. **Kerjakan ini dulu, commit, baru yang lain.**

---

# TAHAP S0 — KONFIGURASI (Hari 1 pagi)

## O2-01 · `pubspec.yaml`

**Isi:** tambahkan dependency persis seperti dokumen induk §2.2. **Jangan tambah yang lain.**

```powershell
cd "D:\Kuliah\Sem 7\Prak Mobile\Tugas Akhir\geezus"
flutter pub add shared_preferences hive hive_flutter http geolocator flutter_local_notifications timezone intl
flutter pub add --dev build_runner hive_generator
```

Tambahkan juga blok aset:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/data/
```

Ubah deskripsi:
```yaml
description: "Geezus — aplikasi pencatatan olahraga lari."
```

**Kriteria selesai:**
- [ ] `flutter pub get` sukses
- [ ] `pubspec.lock` di-commit
- [ ] `flutter analyze` tidak error karena dependency

---

## O2-02 · `android/app/build.gradle.kts`

**Tujuan:** mengaktifkan **core library desugaring** — syarat mutlak `flutter_local_notifications` (Modul VII).

**Isi wajib (3 tempat):**

1. Di dalam blok `android { ... }`, pastikan `defaultConfig`:
```kotlin
minSdk = 23
```

2. Di dalam blok `android { ... }`:
```kotlin
compileOptions {
    isCoreLibraryDesugaringEnabled = true
    sourceCompatibility = JavaVersion.VERSION_11
    targetCompatibility = JavaVersion.VERSION_11
}
```

3. Di luar blok `android`, bagian `dependencies { ... }`:
```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

**Kriteria selesai:**
- [ ] `flutter build apk --debug` sukses
- [ ] Tidak ada error `desugaring` di log Gradle

---

## O2-03 · `android/app/src/main/AndroidManifest.xml`

**Tujuan:** permission lokasi & notifikasi (Modul VII). **Tanpa ini app force close.**

**Tambahkan di dalam `<manifest>` (sebelum `<application>`):**
```xml
<!-- Internet — Modul V. WAJIB di manifest UTAMA, bukan hanya src/debug.
     Tanpa ini APK release tidak bisa request wger.de (SocketException). -->
<uses-permission android:name="android.permission.INTERNET" />

<!-- Lokasi (Modul VII) -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<!-- Notifikasi (Modul VII) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

> **Kenapa `INTERNET` ditaruh di manifest utama?** Flutter hanya menaruh permission
> `INTERNET` di `android/app/src/debug/AndroidManifest.xml` (untuk hot reload). APK yang
> kamu `flutter build apk --release` **tidak** mendapatkannya, sehingga semua panggilan
> `http` gagal. Selalu tambahkan juga di `src/main/AndroidManifest.xml`.

**Tambahkan di dalam `<application>` (sebagai child, sejajar `<activity>`):**
```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
    </intent-filter>
</receiver>
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
```

**Kriteria selesai:**
- [ ] `flutter build apk --debug` sukses
- [ ] App install & dibuka → tidak ada crash permission

---

## O2-04 · Aset gambar + `core/widgets/empty_state.dart`

### A. Aset gambar

| File | Ukuran | Isi |
|---|---|---|
| `assets/images/logo_geezus.png` | 512×512, latar transparan | Ikon lari/sepatu berwarna `#6C5CE7` di atas lingkaran |
| `assets/images/empty_state.png` | 400×400 | Ilustrasi sederhana "belum ada data" (garis tipis, warna ungu) |

Boleh dibuat dengan Python/PIL, Figma, atau Canva. **Jangan file kosong/rusak.**
Uji dengan `Image.asset` — harus tampil, bukan kotak merah.

### B. `empty_state.dart`

**Signature wajib:**
```dart
class EmptyState extends StatelessWidget {
  final String title;        // "Belum ada riwayat lari"
  final String? subtitle;    // "Tekan tombol + untuk mencatat"
  final String? actionLabel; // "Muat Data Cadangan"
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.title, this.subtitle,
                    this.actionLabel, this.onAction});
}
```

**Isi wajib:**
- `Center` → `Column(mainAxisSize: min)`
- `Image.asset('assets/images/empty_state.png', height: 140, errorBuilder: ...)` ← **Modul II-14**
- `Text` judul bold, `Text` subtitle `textMuted`
- `AppButton` kalau `actionLabel != null`

**Kriteria selesai:**
- [ ] `Center` + `Image.asset` + `Column` ada (Modul II-5, 6, 14)
- [ ] `errorBuilder` mencegah kotak merah kalau aset hilang

### C. `assets/data/exercises_fallback.json`

**Tujuan:** data cadangan saat internet mati (dokumen induk §6.4).

Isi: array **10 latihan** dengan bentuk JSON **sama persis** seperti respons wger:

```json
[
  {
    "id": 9001,
    "category": { "name": "Legs" },
    "muscles": [ { "name_en": "Quadriceps" } ],
    "equipment": [ { "name": "Bodyweight" } ],
    "images": [],
    "translations": [
      { "language": 2, "name": "Bodyweight Squat",
        "description": "Berdiri tegak, turunkan pinggul, kembali ke posisi awal." }
    ]
  }
]
```

Isi 10 latihan: Squat, Push Up, Plank, Lunge, Jumping Jack, Burpee, Sit Up,
Mountain Climber, Glute Bridge, High Knees. `images: []` boleh kosong.

**Kriteria selesai:**
- [ ] JSON valid (bisa di-parse `jsonDecode`)
- [ ] 10 item
- [ ] `ApiService.getFallbackExercises()` bisa membacanya

---

## O2-05 · `models/exercise.dart`

**Tujuan:** model + `fromJson` manual (Modul V-G). Bentuk data dari wger — lihat dokumen induk §6.2.

**Isi wajib:** persis dokumen induk §5.4.

**Logika `fromJson` yang WAJIB benar:**

```dart
factory Exercise.fromJson(Map<String, dynamic> json) {
  // 1. NAMA: cari translations dengan language == 2 (Inggris)
  final translations = (json['translations'] as List?) ?? const [];
  Map<String, dynamic>? en;
  for (final t in translations) {
    if (t is Map<String, dynamic> && t['language'] == 2) { en = t; break; }
  }
  // fallback ke translations[0] kalau tidak ada Inggris
  final pick = en ?? (translations.isNotEmpty
      ? translations[0] as Map<String, dynamic> : null);

  final name = (pick?['name'] as String?)?.trim() ?? 'Tanpa Nama';

  // 2. DESKRIPSI: HTML dibersihkan
  final rawDesc = (pick?['description'] as String?) ?? '';
  final description = rawDesc
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // 3. KATEGORI
  final category = (json['category'] as Map<String, dynamic>?)?
      ['name'] as String? ?? 'Umum';

  // 4. GAMBAR: item pertama
  final images = (json['images'] as List?) ?? const [];
  final imageUrl = images.isNotEmpty
      ? (images[0] as Map<String, dynamic>)['image'] as String? ?? ''
      : '';

  // 5. OTOT: name_en diutamakan
  final muscles = ((json['muscles'] as List?) ?? const [])
      .whereType<Map<String, dynamic>>()
      .map((m) => (m['name_en'] ?? m['name'] ?? '').toString())
      .where((s) => s.isNotEmpty)
      .toList();

  // 6. ALAT
  final equipment = ((json['equipment'] as List?) ?? const [])
      .whereType<Map<String, dynamic>>()
      .map((e) => (e['name'] ?? '').toString())
      .where((s) => s.isNotEmpty)
      .toList();

  return Exercise(
    id: json['id'] as int? ?? 0,
    name: name,
    description: description.isEmpty ? 'Tidak ada deskripsi.' : description,
    category: category,
    imageUrl: imageUrl,
    muscles: muscles,
    equipment: equipment,
    hasImage: imageUrl.isNotEmpty,
  );
}
```

**Kriteria selesai:**
- [ ] `language == 2` diutamakan → `Seated Hip Adduction`, bukan `Adduction de hanche assise`
- [ ] HTML `<p>` hilang dari `description`
- [ ] `muscles` berisi `Quadriceps`, bukan `Oberschenkel`
- [ ] Tidak crash kalau `images` kosong atau `translations` kosong
- [ ] Tidak ada `!` pada field yang bisa null

---

## O2-06 · `services/api_service.dart`

**Tujuan:** sumber data internet (Modul V). **Static method**, `http`, `jsonDecode`, `try-catch`.

**Isi wajib:** persis dokumen induk §5.7.

**Endpoint (sudah diverifikasi bekerja):**
```dart
static const String _base = 'https://wger.de/api/v2';
// list  : GET $_base/exerciseinfo/?format=json&language=2&limit=30
// detail: GET $_base/exerciseinfo/$id/?format=json
```

**Logika `getExercises()`:**
```
1. http.get(Uri.parse(url)).timeout(Duration(seconds: 20))
2. kalau statusCode != 200 → throw Exception('Gagal memuat latihan (${r.statusCode})')
3. jsonDecode(r.body) → Map
4. ambil ['results'] as List
5. whereType<Map<String,dynamic>>
6. filter: (images as List).isNotEmpty      ← hanya yang punya gambar
7. map ke Exercise.fromJson
8. .take(20).toList()
9. semua dibungkus try-catch → lempar ulang Exception dengan pesan jelas
```

**Logika `getExerciseDetail(id)`:** sama, tapi langsung satu objek `Map`, tidak ada filter gambar,
dan `404` → `throw Exception('Latihan tidak ditemukan')`.

**`getFallbackExercises()`:** baca `assets/data/exercises_fallback.json` via
`rootBundle.loadString`, `jsonDecode`, map ke `Exercise`. Return `[]` kalau gagal.

**Kriteria selesai:**
- [ ] Data berasal dari `wger.de` (bukan hardcode) — buktikan dengan log sementara lalu hapus
- [ ] Mengembalikan ±18–20 item yang semuanya punya `imageUrl` tidak kosong
- [ ] Cabut internet → melempar `Exception`, **tidak** crash
- [ ] `getFallbackExercises()` mengembalikan 10 item tanpa internet
- [ ] Tidak ada `print()` tersisa

---

# TAHAP S1 — SERVICE NATIVE (Hari 1 sore)

## O2-07 · `services/notification_service.dart`

**Tujuan:** notifikasi lokal (Modul VII). **Singleton pattern.**

**Isi wajib:** persis dokumen induk §5.8.

> ### ⚠️ WAJIB DIBACA — versi 23 memakai **NAMED PARAMETER**
> `flutter_local_notifications: ^23.x` **sudah tidak memakai positional parameter**.
> Contoh lama di Stack Overflow / tutorial YouTube (`plugin.show(1, 'a', 'b', details)`)
> akan **gagal compile**. Semua argumen wajib ditulis sebagai named argument.
> Tabel perbandingan ada di akhir bagian ini.

**`init()` — urutan yang benar (jangan dibalik):**
```dart
1. tzdata.initializeTimeZones();                       // import 'package:timezone/data/latest_all.dart' as tzdata
2. tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
3. const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
4. const darwinInit = DarwinInitializationSettings(
       requestAlertPermission: false,
       requestBadgePermission: false,
       requestSoundPermission: false,
   );                                                  // izin diminta manual di langkah 6
5. await _plugin.initialize(
       settings: const InitializationSettings(
         android: androidInit,
         iOS: darwinInit,
       ),
   );                                                  // ← `settings:` NAMED
6. await _android?.requestNotificationsPermission();   // Android 13+
7. const channel = AndroidNotificationChannel(
       'geezus_channel', 'Pengingat Geezus',
       description: 'Pengingat jadwal latihan dan info lokasi',
       importance: Importance.max, playSound: true, enableVibration: true);
8. await _android?.createNotificationChannel(channel);
9. _initialized = true;                                // guard: init() dipanggil sekali saja
```

Helper yang dipakai berulang:
```dart
AndroidFlutterLocalNotificationsPlugin? get _android =>
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
```

**`showInstantNotification({title, body})`:** ambil `_details` (`NotificationDetails` →
`AndroidNotificationDetails` dari channel `geezus_channel`, `importance: Importance.max`,
`priority: Priority.high`, `playSound: true`, `enableVibration: true`), lalu:
```dart
final id = DateTime.now().millisecondsSinceEpoch % 100000;
await _plugin.show(
  id: id,                       // ← named
  title: title,                 // ← named
  body: body,                   // ← named
  notificationDetails: _details,// ← named (dulu `details:`)
);
```

**`scheduleNotification({id, title, body, scheduledTime})`:** sebelum menjadwalkan, cek izin
exact alarm Android 12+:
```dart
final canExact = await _android?.canScheduleExactNotifications() ?? false;
if (!canExact) await _android?.requestExactAlarmsPermission();
```
Lalu konversi tanggal: `final scheduled = tz.TZDateTime.from(scheduledTime, tz.local);`
```dart
await _plugin.zonedSchedule(
  id: id,                                          // ← named
  title: title,                                    // ← named
  body: body,                                      // ← named
  scheduledDate: scheduled,                        // ← named (dulu positional ke-4)
  notificationDetails: _details,                   // ← named (dulu positional ke-5)
  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
);                                                 // matchDateTimeComponents TIDAK dipakai (sekali saja)
```

**`cancelNotification(id)`:** `await _plugin.cancel(id: id);` ← `id:` named.

**Tangani error exact alarm:** sebagian perangkat menolak exact alarm. **Jangan crash** —
bungkus `zonedSchedule` dengan `try-catch`, lalu di `catch` ulangi pemanggilan yang sama dengan
`androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle`. Pengingat tetap terkirim
(mungkin meleset beberapa menit) — lebih baik daripada gagal total.

### Perbandingan API lama vs v23

| Method | API lama (posisional) | API v23 (named) |
|---|---|---|
| `initialize` | `initialize(settings, onDidReceiveNotificationResponse: ...)` | `initialize(settings: settings)` |
| `show` | `show(id, title, body, details)` | `show(id: id, title: title, body: body, notificationDetails: details)` |
| `zonedSchedule` | `zonedSchedule(id, title, body, at, details, mode)` | `zonedSchedule(id: id, title: title, body: body, scheduledDate: at, notificationDetails: details, androidScheduleMode: mode)` |
| `cancel` | `cancel(id)` | `cancel(id: id)` |

**Kriteria selesai:**
- [ ] `showInstantNotification` → notifikasi muncul dalam 1 detik
- [ ] `scheduleNotification` 1 menit ke depan → muncul walau app ditutup (**uji HP fisik**)
- [ ] `cancelNotification` membatalkan jadwal
- [ ] Channel `geezus_channel` muncul di Setelan → Notifikasi aplikasi
- [ ] Tidak crash kalau permission ditolak

---

## O2-08 · `services/location_service.dart`

**Tujuan:** bungkus `geolocator` (Modul VII). **Jangan panggil `geolocator` langsung dari UI** —
selalu lewat service ini.

**Isi wajib:** persis dokumen induk §5.9.

**Implementasi:**

| Method | Isi |
|---|---|
| `isServiceEnabled()` | `Geolocator.isLocationServiceEnabled()` |
| `ensurePermission()` | `checkPermission()` → kalau `denied` → `requestPermission()` → cek lagi. `deniedForever` → kembalikan `false`. `whileInUse`/`always` → `true` |
| `getCurrentPosition()` | `Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)))`. Kalau gagal → `throw Exception('Gagal mengambil lokasi')` |
| `distanceInMeters(a,b,c,d)` | `Geolocator.distanceBetween(a, b, c, d)` |
| `formatDistance(m)` | < 1000 → `'${m.toStringAsFixed(0)} m'`, selain itu → `'${(m/1000).toStringAsFixed(1)} km'` |

**Kriteria selesai:**
- [ ] GPS mati → `isServiceEnabled()` false, tidak crash
- [ ] Permission ditolak → `ensurePermission()` false, tidak crash
- [ ] Permission `deniedForever` → false, UI bisa arahkan ke Setelan
- [ ] `formatDistance(84)` → `'84 m'`, `formatDistance(1234)` → `'1.2 km'`

---

## O2-09 · `data/dummy_locations.dart`

**Status: SELESAI (v3.4) — 14 titik, bukan 5 lagi.** Lihat dokumen induk §15.1.

**Tujuan:** titik latihan untuk uji LBS (Modul VII-C).

**Isi:** persis dokumen induk §5.10 + **14 titik lari nyata** di Sleman / Kota / Bantul,
koordinat asli (lat ±-7.7..-7.9, lng ±110.3..110.4), plus field `note` berisi keterangan
singkat ("Track tartan 400 m, 6 lintasan").

**Penting:** jarak dihitung dari GPS asli, jadi untuk mendemokan status hijau `< 150 m`
(`kNearbyThresholdMeters`) kamu harus benar-benar berada di dekat salah satu titik —
atau geser koordinat satu titik ke posisimu saat menguji.

**Kriteria selesai:**
- [x] 14 item, semua punya `name`, `type`, `lat`, `lng`, `note`
- [x] `const List<LocationData> dummyLocations` (bisa di-`const`)
- [x] `kNearbyThresholdMeters = 150`

---

# TAHAP S2–S5 — LAYAR (Hari 2–5)

## O2-10 · `features/exercise/views/exercise_screen.dart` (Hari 2)

**Tujuan:** bukti terbesar **Modul V** + 4-state conditional rendering (Modul III-B).

**Wajib memakai:**

| # | Item | Kenapa |
|---|---|---|
| 1 | `StatefulWidget` | Modul III |
| 2 | `initState()` → `_fetch()` | Modul V-D |
| 3 | `bool _isLoading`, `String? _error`, `List<Exercise> _all` | Modul V |
| 4 | **4 state** conditional rendering | Modul III-B |
| 5 | `CircularProgressIndicator` | Modul V-C |
| 6 | `TextField` pencarian (filter lokal, `setState`) | Modul II-16 |
| 7 | `ListView.builder` + `ListTile` | Modul V-C, II-19, II-20 |
| 8 | `Image.network` + `errorBuilder` + `loadingBuilder` | Modul II-15 |
| 9 | `EmptyState` (punyamu) untuk state kosong & error | Modul II-14 |
| 10 | `Navigator.push` ke detail + passing `id` | Modul IV |

**4 state yang wajib:**

```dart
 Widget build(BuildContext context) {
  if (_isLoading) {
    return const Center(child: CircularProgressIndicator());
  }
  if (_error != null) {
    return EmptyState(
      title: 'Gagal memuat',
      subtitle: _error,
      actionLabel: 'Coba Lagi',
      onAction: _fetch,
    );
  }
  if (_filtered.isEmpty) {
    return EmptyState(
      title: 'Tidak ada latihan',
      subtitle: _query.isEmpty
          ? 'Data kosong dari server'
          : 'Tidak ada hasil untuk "$_query"',
      actionLabel: _query.isEmpty ? 'Muat Data Cadangan' : null,
      onAction: _query.isEmpty ? _loadFallback : null,
    );
  }
  return ListView.builder(/* ... */);
}
```

**Item list:** gambar 60×60 (rounded 8) · nama (bold) · kategori · chip otot pertama.
Tap → `Navigator.push(MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exerciseId: e.id)))`.

**Kriteria selesai:**
- [ ] Loading spinner terlihat (jangan dibuat instan)
- [ ] Mode pesawat → `EmptyState` + tombol "Coba Lagi" berfungsi
- [ ] Ketik di pencarian → list menyempit realtime
- [ ] Gambar benar-benar tampil dari `wger.de`
- [ ] Gambar gagal → ikon pengganti, bukan kotak merah
- [ ] Tap item → detail terbuka

---

## O2-11 · `features/exercise/views/exercise_detail_screen.dart` (Hari 3)

**Tujuan:** fetch ulang by id (**Modul V** — endpoint berbeda) + `TextButton` di `actions` (Modul II-10).

**Isi wajib:**
- `StatefulWidget`, terima `required int exerciseId`
- `initState` → `ApiService.getExerciseDetail(widget.exerciseId)`
- `bool _isLoading`, `String? _error`, `Exercise? _exercise`
- `AppBar` dengan `actions: [TextButton(child: Text('Sumber'), onPressed: showDialog...)]`
  → dialog menampilkan URL API
- Body: `SingleChildScrollView` + `Image.network` besar (tinggi 240, `errorBuilder`) +
  nama + chip kategori + chip otot + chip alat + paragraf deskripsi
- Tombol "Kembali" → `Navigator.pop` (Modul IV-2)
- Error → `EmptyState` + retry

**Kriteria selesai:**
- [ ] Membuka detail memanggil endpoint `/exerciseinfo/{id}/` (bukan pakai data list)
- [ ] Loading & error tertangani
- [ ] `SingleChildScrollView` mencegah overflow
- [ ] `TextButton` ada di `AppBar.actions`

---

## O2-12 · `features/lbs/views/nearby_screen.dart` (Hari 4)

**Tujuan:** bukti **Modul VII**. Layar paling kompleks — kerjakan dengan sabar.

**Struktur:**
```
Scaffold
 └ AppBar('Nearby')
 └ SingleChildScrollView
    ├ AppButton('Cek Lokasi Saya')      → _checkLocation()
    ├ kalau _isLoadingLocation → CircularProgressIndicator
    ├ kalau _position != null →
    │    Card teks: Lat -7.79560 · Lng 110.36950
    │    (opsional) kartu cuaca O2-15
    ├ SectionHeader('Lokasi Terdekat')
    ├ ListView.builder (shrinkWrap) dari _sortedLocations
    │    tiap item:
    │      Container — kalau jarak < 150 m → border HIJAU + ikon check
    │      ListTile: nama · tipe · formatDistance(jarak)
    │      Tap → set _selectedLocation + DropdownButtonFormField ikut berubah
    ├ DropdownButtonFormField<LocationData>  pilih lokasi tujuan
    ├ Row: TextButton tanggal (showDatePicker) + TextButton jam (showTimePicker)
    ├ AppButton('Set Reminder')   → _schedule()
    └ AppButton('Kirim Notifikasi Sekarang', outlined: true) → _instant()
```

**Alur `_checkLocation()`:**
```
1. setState(_isLoadingLocation = true)
2. enabled = await LocationService.isServiceEnabled()
   kalau !enabled → SnackBar('GPS tidak aktif, nyalakan lokasi dulu') → return
3. granted = await LocationService.ensurePermission()
   kalau !granted → SnackBar('Izin lokasi ditolak') → return
4. pos = await LocationService.getCurrentPosition()
5. hitung jarak tiap dummyLocations, urutkan ascending
6. setState simpan _position + _sortedLocations
7. finally → setState(_isLoadingLocation = false)
   semua di dalam try-catch
```

**Alur `_schedule()`:**
```
1. validasi _selectedLocation != null && _chosenTime != null
   kalau belum → SnackBar('Pilih lokasi dan waktu dulu')
2. kalau _chosenTime!.isBefore(DateTime.now()) → SnackBar('Waktu sudah lewat')
3. await NotificationService().scheduleNotification(
     id: _selectedLocation.hashCode,
     title: 'Waktunya latihan!',
     body: 'Jadwal lari di ${_selectedLocation.name}',
     scheduledTime: _chosenTime!,
   )
4. SnackBar('Pengingat diset untuk ${...}')
5. try-catch → SnackBar error
```

**Kriteria selesai:**
- [ ] GPS mati → SnackBar, tidak crash
- [ ] Permission ditolak → SnackBar, tidak crash
- [ ] Koordinat tampil 5 desimal
- [ ] List terurut dari terdekat
- [ ] Item < 150 m punya border hijau + ikon berbeda
- [ ] `showDatePicker` + `showTimePicker` berfungsi
- [ ] "Set Reminder" → notifikasi muncul di waktu yang dipilih
- [ ] "Kirim Notifikasi Sekarang" → notifikasi muncul langsung
- [ ] `SingleChildScrollView` mencegah overflow

---

## O2-13 · `features/guide/views/guide_screen.dart` (Hari 5)

**Tujuan:** `ListView` statis (**Modul II-18**) — satu-satunya `ListView` (bukan `.builder`) di app.

**Isi:** `ListView` berisi ≥ 8 `ListTile` tips lari: pemanasan, hidrasi, sepatu, pace, recovery,
nutrisi, tidur, konsistensi. Tiap tile: ikon + judul + subjudul 1 baris.

Bisa dibuka dari `IconButton` di `AppBar` `run_screen` (Orang 1) lewat `Navigator.push`.
Koordinasikan: Orang 1 yang menulis tombolnya, kamu yang menyediakan screen-nya.

**Kriteria selesai:**
- [ ] `ListView(` literal muncul (bukan cuma `.builder`)
- [ ] ≥ 8 item, semua terbaca tanpa overflow
- [ ] Bisa di-scroll

---

## O2-14 · `features/run/views/run_detail_screen.dart` (Hari 5)

**Tujuan:** detail satu sesi lari (**Modul IV** `pop`, **VI** `deleteAt`).

**Isi wajib:**
- `StatefulWidget`, terima `required WorkoutRun run` (ganti stub, **jangan ubah nama class/parameter**)
- `AppBar('Detail Lari')` + `actions: [IconButton(Icons.delete, ...)]`
- Body `SingleChildScrollView`:
  - `Card` besar: tanggal panjang (`intl` → `DateFormat('EEEE, d MMMM yyyy', 'id_ID')`),
    jenis latihan sebagai chip
  - Baris `StatCard`-style: jarak · durasi · langkah · pace
  - Baris `StatCard`-style: rata-rata langkah/menit (steps / (durasi/60))
- Tombol hapus → `showDialog` konfirmasi → `Hive.box<WorkoutRun>(kRunsBox).deleteAt(index)`
  atau `run.delete()` (karena `WorkoutRun extends HiveObject`) → `Navigator.pop`
- `AppBar` otomatis punya tombol back → itu bukti `Navigator.pop` (Modul IV-2)

**Catatan:** `intl` perlu `initializeDateFormatting('id_ID')` di `main.dart` kalau pakai locale Indonesia.
Kalau Orang 1 belum menambahkannya, pakai format tanpa locale (`DateFormat('d MMMM yyyy')`) supaya aman.

**Kriteria selesai:**
- [ ] Data `run` yang di-passing tampil benar
- [ ] Hapus → konfirmasi → kembali ke list, item hilang
- [ ] `SingleChildScrollView` ada
- [ ] Tombol back berfungsi

---

## O2-15 · `services/weather_service.dart` — OPSIONAL (Hari 7)

**Skip kalau waktu mepet.** Jangan korbankan Modul VII untuk ini.

**Kalau dikerjakan:** `GET https://api.open-meteo.com/v1/forecast?latitude=..&longitude=..&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code&timezone=Asia%2FJakarta`
→ tampilkan kartu kecil di `nearby_screen` setelah posisi didapat:
`"28°C · Lembap 79% · Angin 6 km/j"` + saran sederhana
(`> 30°C` → "Panas, minum lebih banyak"; `lembap > 80` → "Lembap, kurangi intensitas").

**Kriteria:** kartu muncul setelah "Cek Lokasi Saya", gagal → kartu disembunyikan (bukan error merah).

---

# TAHAP S7 — PENUTUP (Hari 6–7)

## O2-16 · Uji di HP fisik

**Tujuan:** membuktikan Modul VII. Emulator sering memblokir exact alarm.

- [ ] Pasang APK debug di HP Android fisik
- [ ] Set reminder **2 menit** ke depan → tutup app total → tunggu → **notifikasi muncul**
- [ ] Matikan GPS → "Cek Lokasi Saya" → SnackBar muncul, app tidak crash
- [ ] Tolak izin lokasi → coba lagi → penanganan benar
- [ ] Matikan data seluler → tab Latihan → error + tombol retry → klik "Muat Data Cadangan" → 10 item muncul
- [ ] Rekam video bukti notifikasi terjadwal (buat cadangan presentasi)

**Kriteria selesai:**
- [ ] Semua di atas ✅ dengan bukti (screenshot/video)

---

## O2-17 · Polish + analyze

- [ ] `flutter analyze` → **0 error, 0 warning** untuk semua file milikmu
- [ ] `grep -rn "print(" lib/` → kosong
- [ ] `grep -rn "Color(0xFF" lib/features/` → kosong
- [ ] `grep -rn "boss\|coach\|damage\|nft\|gemini\|titan" lib/` → kosong
- [ ] Folder `lib/features/boss_battle/`, `lib/features/ai_coach/`, `lib/features/tracking/` **terhapus**
- [ ] Semua `TextEditingController` & `ScrollController` di-`dispose()`
- [ ] Tidak ada `!` pada nilai dari API
- [ ] Semua `Image.network` punya `errorBuilder`

**Hapus folder lama (sekali saja, di Hari 1):**
```powershell
cd "D:\Kuliah\Sem 7\Prak Mobile\Tugas Akhir\geezus"
Remove-Item -Recurse -Force lib\features\boss_battle
Remove-Item -Recurse -Force lib\features\ai_coach
Remove-Item -Recurse -Force lib\features\tracking\views\live_run_screen.dart
```
Setelah itu `flutter analyze` — bersihkan import yang menunjuk file terhapus.

---

## CHECKLIST AKHIR ORANG 2

- [ ] 16 file selesai semua
- [ ] Stub O2-00 sudah diganti implementasi asli (nama class tetap sama)
- [ ] `flutter analyze` → 0 error 0 warning
- [ ] API `wger.de` benar-benar dipanggil (bukan data hardcode)
- [ ] Fallback JSON berfungsi tanpa internet
- [ ] Notifikasi instant ✅ & scheduled ✅ (HP fisik)
- [ ] GPS + permission + jarak + sort + highlight < 150 m ✅
- [ ] Folder boss/AI/tracking terhapus
- [ ] `pubspec.lock` di-commit

---

## URUTAN KERJA HARIAN

| Hari | Task | Catatan |
|---|---|---|
| 1 pagi | **O2-00** → O2-01 → O2-02 → O2-03 | Stub dulu, push segera |
| 1 siang | O2-04 → O2-05 → O2-06 | Aset, model, ApiService |
| 1 sore | O2-07 → O2-08 → O2-09 | Notifikasi, lokasi, dummy |
| 2 | O2-10 | ExerciseScreen (4 state) |
| 3 | O2-11 | Detail latihan |
| 4 | O2-12 | NearbyScreen (paling berat) |
| 5 | O2-13 → O2-14 | Guide + RunDetail |
| 6 | — | Bantu integrasi, uji HP fisik (O2-16) |
| 7 | O2-15 (opsional) → O2-17 | Polish |

---

## BAHAYA YANG SERING TERJADI

| Kesalahan | Akibat | Pencegahan |
|---|---|---|
| Panggil `Geolocator` sebelum `O2-03` selesai | **App force close** saat buka Nearby | Urutan task: O2-03 → O2-08 → O2-12 |
| Uji notifikasi di emulator | Dikira rusak padahal emulator yang membatasi | Uji di HP fisik |
| Lupa `desugaring` | Build gagal `Unsupported class file major version` | O2-02 |
| Ambil `json['name']` dari root wger | Nama selalu "Tanpa Nama" | Nama ada di `translations` |
| Tidak filter `images` kosong | Banyak gambar blank | Filter `images.isNotEmpty` |
| Pakai `!` pada `imageUrl` | Crash kalau API ubah format | Pakai `?? ''` |
| Tidak ada fallback saat internet mati | Demo kosong total | O2-04-C |
| Ganti nama class stub | Orang 1 error compile | Nama class stub = final |
