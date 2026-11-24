# Geezus — Fitness Tracking Companion

Aplikasi mobile Flutter untuk mencatat sesi lari dan memantau progres olahraga secara personal.

**Empat tab:** Run (beranda + riwayat), Latihan (katalog 979 gerakan dari API wger.de),
Nearby (14 titik lari Yogyakarta + jarak dari posisimu), Profil.

---

## Cara Menjalankan

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Hive adapter
dart run build_runner build --delete-conflicting-outputs

# 3. Jalankan aplikasi
flutter run
```

> **Catatan:** Android `minSdk` minimal `23`. Proyek ini memakai `flutter.minSdkVersion`
> (bawaan Flutter 3.47 = 24), jadi sudah memenuhi syarat — tidak perlu diubah.
> `isCoreLibraryDesugaringEnabled = true` **wajib** menyala karena `flutter_local_notifications`
> membutuhkannya; kalau dimatikan, `flutter run` akan gagal dengan error desugaring.

---

## Akun Demo

| Username | Password |
|---|---|
| `budi123` | `password123` |
| `sari123` | `password123` |

---

## Screenshot

Diambil dari build web (`flutter build web`) dengan viewport 390×844 — layout identik
dengan Android.

| Login | Run | Latihan |
|---|---|---|
| ![Login](screenshots/1-login.png) | ![Run](screenshots/2-run.png) | ![Latihan](screenshots/3-latihan.png) |

| Nearby | Profil |
|---|---|
| ![Nearby](screenshots/4-nearby.png) | ![Profil](screenshots/5-profile.png) |

> Gambar latihan memakai **thumbnail wger 200×200** (±8–25 KB), bukan gambar asli
> (bisa 3 MB). Detail memakai thumbnail 400×400. Ini yang membuat daftar terasa instan.
>
> Latihan yang tidak punya foto di wger ditandai kotak berhuruf awal nama — bukan tanda
> gagal muat. Ilustrasi wger berlatar putih, jadi sebagian tampak pucat; itu aslinya.

---

## Tampilan (Design System)

UI memakai gaya **athletic dark**: latar `#0A0A0F`, permukaan berlapis, garis rambut 8%
putih sebagai pengganti bayangan tebal, radius 14–24, dan satu warna aksen gradien ungu.

| File | Isi |
|---|---|
| `lib/core/theme/app_colors.dart` | semua token warna + 4 gradien |
| `lib/core/theme/app_decorations.dart` | `card()`, `hero()`, `iconChip()`, `pill()`, `glowFor()` |
| `lib/core/theme/app_theme.dart` | tema global (AppBar, input, tombol, dialog, SnackBar, nav bar) |

Aturan singkat (lengkap di `PEMBAGIAN_TUGAS.md` §14):

1. Jangan tulis `Color(0xFF…)` di `lib/features/` — ambil dari `AppColors`.
2. Jangan bikin `BoxDecoration` kartu manual — pakai `AppDecorations`.
3. Untuk teks aksen pakai `AppColors.primaryLight`, bukan `primary` (kontras).

Pratinjau cepat tanpa HP:

```bash
flutter build web --release
py -3 -m http.server 8099 --directory build/web
# buka http://localhost:8099 lalu login budi123 / password123
```

---

## Fitur per Modul

| Modul | Materi | Diwujudkan di | PIC |
|---|---|---|---|
| **I** | Setup, run emulator/device | `flutter run` jalan, `flutter doctor` bersih | Orang 1 |
| **II** | 23 widget | Seluruh UI | Orang 1 + 2 |
| **III** | State, controller, conditional, model, SnackBar, widget reusable | Login, AddRun, ExerciseScreen | Orang 1 + 2 |
| **IV** | `push`, `pop`, `pushReplacement`, `pushAndRemoveUntil`, passing data, BottomNavigationBar | Semua navigasi | Orang 1 |
| **V** | `http` GET, `jsonDecode`, async, loading, try-catch, `static` service, `fromJson`, detail by id | `ExerciseScreen`, `ExerciseDetailScreen` | Orang 2 |
| **VI** | SharedPreferences (session) + Hive CRUD + `ValueListenableBuilder` | Login session, riwayat lari | Orang 1 |
| **VII** | Local notification immediate + scheduled, geolocator permission/posisi/jarak | `NearbyScreen` | Orang 2 |

---

## API yang Dipakai

| API | URL | Kebutuhan Key |
|---|---|---|
| wger Exercise API | `https://wger.de/api/v2` | Tidak |
| Open-Meteo (opsional) | `https://api.open-meteo.com/v1/forecast` | Tidak |

---

## Dependency Utama

| Package | Versi | Kegunaan |
|---|---|---|
| `hive` + `hive_flutter` | ^2.2.3 / ^1.1.0 | Penyimpanan lokal riwayat lari (Modul VI) |
| `shared_preferences` | ^2.5.6 | Session login & pengaturan (Modul VI) |
| `http` | ^1.6.0 | Konsumsi REST API latihan (Modul V) |
| `geolocator` | ^14.1.2 | GPS lokasi terdekat (Modul VII) |
| `flutter_local_notifications` | ^23.0.3 | Notifikasi reminder (Modul VII) |
| `intl` | ^0.20.3 | Format tanggal & angka |

---

## Pembagian Tugas

| Bagian | Orang 1 | Orang 2 |
|---|---|---|
| **File** | 18 file | 16 file |
| **Screen** | Login, Run, AddRun, Profile | Exercise, ExerciseDetail, Nearby, Guide, RunDetail |
| **Modul** | I, III, IV, VI | II, III, V, VII |
| **Layanan** | AuthService, PrefsService, Hive | ApiService, LocationService, NotificationService |

---

## Catatan Pengujian di HP Fisik

Beberapa fitur Modul VII **tidak bisa diverifikasi di emulator**. Lakukan di HP Android asli:

| Fitur | Langkah uji | Hasil yang diharapkan |
|---|---|---|
| Notifikasi langsung | Tab **Nearby** → tombol *Kirim Notifikasi Sekarang* | Notifikasi muncul di shade, ada suara + getar |
| Notifikasi terjadwal | Tab **Nearby** → *Jadwalkan Pengingat* → pilih waktu 2 menit ke depan | Notifikasi muncul tepat waktu (emulator sering menolak exact alarm) |
| Izin lokasi | Buka tab **Nearby** pertama kali | Dialog izin muncul; kalau ditolak, tampil pesan + tombol coba lagi (bukan crash) |
| GPS mati | Matikan Location di setelan HP, lalu buka **Nearby** | Muncul pesan "Aktifkan GPS" + tombol buka setelan |
| Tanpa internet | Mode pesawat → buka tab **Latihan** | Tampil banner peringatan + data cadangan dari `assets/data/exercises_fallback.json` (bukan layar kosong) |
| Izin exact alarm | Android 12+ → Setelan → Aplikasi → Geezus → Alarm & pengingat | Kalau dimatikan, pengingat tetap dijadwalkan memakai mode inexact |

> Notifikasi **hanya** bisa dijadwalkan bila izin `POST_NOTIFICATIONS` (Android 13+) dan
> `SCHEDULE_EXACT_ALARM` (Android 12+) sudah diberikan.

---

## Troubleshooting Singkat

| Gejala | Penyebab | Solusi |
|---|---|---|
| `SocketException` saat buka Latihan | Tidak ada internet / `INTERNET` permission hilang | Nyalakan internet; pastikan permission ada di `src/main/AndroidManifest.xml` |
| Daftar latihan kosong terus | `wger.de` lambat atau membatasi request | Tunggu, tekan *Coba Lagi*, atau cek banner fallback |
| Gambar latihan tidak muncul (kotak ikon) | `thumbnails` kosong / URL gambar gagal dimuat | Cek koneksi. Kalau semua kartu ikon, jalankan `flutter run` dan lihat log — biasanya `SocketException` |
| Sebagian gambar terlihat seperti kotak putih kosong | **Normal.** Ilustrasi wger berupa garis hitam di latar putih; di ukuran 58×58 tampak kosong padahal termuat | Verifikasi di console browser: `[...document.querySelectorAll('img')].map(i => i.naturalWidth)` — kalau > 0 berarti gambar berhasil |
| Kotak abu-abu berisi satu huruf | Latihan itu memang **tidak punya foto** di wger (sekitar 40% dari 979 latihan) | Bukan error — huruf awal nama latihan adalah penanda "tanpa foto", beda dengan gagal muat yang menampilkan ikon + *Coba lagi* |
| `Unsupported operation: Platform._operatingSystem` | Fitur GPS/notifikasi dijalankan di web/desktop | Jalankan di Android (`flutter run -d <device>`) |
| Notifikasi tidak muncul | Izin notifikasi belum diberikan | Setelan HP → Aplikasi → Geezus → Notifikasi → izinkan |
| Adapter Hive tidak ditemukan | `workout_run.g.dart` belum di-generate | `dart run build_runner build --delete-conflicting-outputs` |

---

*Geezus v1.0 — Tugas Akhir Praktikum Teknologi dan Pemrograman Mobile*
