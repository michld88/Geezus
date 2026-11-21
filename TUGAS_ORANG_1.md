# TUGAS ORANG 1 — Core, Auth, Penyimpanan Lokal, Riwayat Lari, Profil

> **Baca `PEMBAGIAN_TUGAS.md` (dokumen induk) lebih dulu.** Dokumen ini hanya berisi daftar kerjaanmu.
> Kalau ada pertentangan, **dokumen induk yang menang**.
>
> **Punya kamu:** 18 file · ±1555 baris · 4 screen
> **Tema tugas:** pondasi aplikasi + identitas user + navigasi + penyimpanan lokal (Modul I, III, IV, VI)
> **Nomor task kamu:** `O1-01` sampai `O1-17` (berurutan, tidak ada yang bolong)

---

## RINGKASAN TUGASMU

| ID | Task | File | Modul | Estimasi |
|---|---|---|---|---|
| O1-01 | Warna aplikasi | `core/theme/app_colors.dart` | II | 15 mnt |
| O1-02 | Tema Material 3 | `core/theme/app_theme.dart` | II | 25 mnt |
| O1-03 | Input reusable | `core/widgets/app_text_field.dart` | III | 25 mnt |
| O1-04 | Tombol reusable | `core/widgets/app_button.dart` | II | 20 mnt |
| O1-05 | Kartu statistik | `core/widgets/stat_card.dart` | II | 20 mnt |
| O1-06 | Judul seksi | `core/widgets/section_header.dart` | II | 15 mnt |
| O1-07 | Model user | `models/user.dart` | III | 20 mnt |
| O1-08 | Model riwayat lari | `models/workout_run.dart` | VI | 40 mnt |
| O1-09 | Service SharedPreferences | `services/prefs_service.dart` | VI | 30 mnt |
| O1-10 | Service autentikasi | `services/auth_service.dart` | III, VI | 25 mnt |
| O1-11 | Entry point | `main.dart` | I | 35 mnt |
| O1-12 | Navigasi bawah | `shared/root_navigation.dart` | IV | 45 mnt |
| O1-13 | Layar login | `features/auth/views/login_screen.dart` | III, IV | 90 mnt |
| O1-14 | Layar utama Run | `features/run/views/run_screen.dart` | II, IV, VI | 100 mnt |
| O1-15 | Form tambah/ubah lari | `features/run/views/add_run_screen.dart` | III, VI | 70 mnt |
| O1-16 | Layar profil | `features/profile/views/profile_screen.dart` | II, IV, VI | 90 mnt |
| O1-17 | Test + README | `test/widget_test.dart`, `README.md` | I | 45 mnt |

---

## ⚠️ SEBELUM MULAI — BACA 5 HAL INI

1. **Warna hanya lewat `AppColors`.** Jangan tulis `Color(0xFF6C5CE7)` di file `features/`.
2. **Jangan sentuh file Orang 2.** Daftar file milikmu ada di bawah.
3. **Yang memblokir Orang 2:** `O1-01`, `O1-02`, `O1-08`. Selesaikan dan **push** dulu.
4. **`root_navigation.dart` meng-import file milik Orang 2.** Kalau belum ada, Orang 2 wajib
   mengirim stub dulu (dokumen induk §7.3). Kalau stub belum ada, tunggu — jangan bikin file di foldernya.
5. **Semua `TextEditingController` wajib di-`dispose()`.**

---

## FILE MILIKMU (jangan lewat)

```
lib/core/theme/app_colors.dart
lib/core/theme/app_theme.dart
lib/core/widgets/app_text_field.dart
lib/core/widgets/app_button.dart
lib/core/widgets/stat_card.dart
lib/core/widgets/section_header.dart
lib/models/user.dart
lib/models/workout_run.dart
lib/models/workout_run.g.dart          (generated — JANGAN diedit manual)
lib/services/prefs_service.dart
lib/services/auth_service.dart
lib/main.dart
lib/shared/root_navigation.dart
lib/features/auth/views/login_screen.dart
lib/features/run/views/run_screen.dart
lib/features/run/views/add_run_screen.dart
lib/features/profile/views/profile_screen.dart
test/widget_test.dart
README.md
```

---

# TAHAP S0 — BOOTSTRAP (Hari 1 pagi)

> Target: dalam 3 jam, `O1-01` … `O1-08` sudah di-push supaya Orang 2 bisa mulai.

## O1-01 · `core/theme/app_colors.dart`

**Tujuan:** satu sumber warna untuk seluruh aplikasi.

**Isi wajib:** class `abstract` bernama `AppColors`, semua konstanta `static const Color`:

| Nama | Nilai | Dipakai untuk |
|---|---|---|
| `primary` | `0xFF6C5CE7` | Ungu brand, tombol utama |
| `bg` | `0xFF121212` | Scaffold background |
| `surface` | `0xFF1E1E2C` | Card, panel |
| `surfaceAlt` | `0xFF2D2B55` | Kotak highlight |
| `action` | `0xFF00B894` | Tombol hijau (simpan/mulai) |
| `danger` | `0xFFFF5252` | Hapus, error |
| `warning` | `0xFFFFB020` | Peringatan |
| `textMuted` | `0xFF9E9E9E` | Teks sekunder |
| `textMain` | `0xFFECECEC` | Teks utama |

**❌ Jangan buat:** `damage` / `0xFF00FFA3` — fitur game sudah dihapus.

**Kriteria selesai:**
- [ ] File compile, `flutter analyze` bersih
- [ ] Tidak ada import selain `package:flutter/material.dart`

---

## O1-02 · `core/theme/app_theme.dart`

**Tujuan:** `ThemeData` gelap Material 3 yang dipakai `MaterialApp`.

**Isi wajib:**
- `class AppTheme` dengan `static ThemeData get dark`
- `ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.dark)`
- `useMaterial3: true`
- `scaffoldBackgroundColor: AppColors.bg`
- `appBarTheme`: background transparan, `elevation: 0`, `centerTitle: false`, teks `AppColors.textMain`
- `cardTheme`: `color: AppColors.surface`, radius 16
- `inputDecorationTheme`: `filled: true`, `fillColor: AppColors.surface`, border radius 12,
  border default `OutlineInputBorder` tanpa garis, border fokus `AppColors.primary`,
  border error `AppColors.danger`
- `elevatedButtonTheme`: background `AppColors.primary`, radius 12, tinggi minimum 50,
  `foregroundColor: Colors.white`
- `bottomNavigationBarTheme`: background `AppColors.surface`, item terpilih `AppColors.primary`,
  item tidak terpilih `AppColors.textMuted`
- `snackBarTheme`: background `AppColors.surfaceAlt`

**Kriteria selesai:**
- [ ] `AppTheme.dark` dipakai di `main.dart` (`theme: AppTheme.dark`)
- [ ] Tidak ada `Color(0xFF...)` literal di file ini — semua dari `AppColors`

---

## O1-03 · `core/widgets/app_text_field.dart`

**Tujuan:** input reusable, dipakai di **login** dan **form tambah lari** (Modul III: widget reusable).

**Signature wajib:**
```dart
class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscureText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool hasError;              // true → border merah (styling dinamis)
  final void Function(String)? onChanged;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.icon,
    this.obscureText = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.hasError = false,
    this.onChanged,
  });
}
```

**Isi wajib:**
- Pakai `TextFormField`
- `decoration` dari tema; kalau `hasError == true` → border berwarna `AppColors.danger`
- `labelText`, `hintText`, `prefixIcon` kalau `icon != null`
- `obscureText` untuk password

**Kriteria selesai:**
- [ ] `grep -c "AppTextField" lib/` ≥ 3 (definisi + dipakai ≥ 2 tempat)
- [ ] `hasError` benar-benar mengubah warna border

---

## O1-04 · `core/widgets/app_button.dart`

**Tujuan:** tombol utama reusable.

**Signature wajib:**
```dart
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;   // null = disabled
  final IconData? icon;
  final bool isLoading;            // true → spinner, tombol nonaktif
  final Color? color;              // default AppColors.primary
  final bool outlined;             // true → OutlinedButton

  const AppButton({super.key, required this.label, this.onPressed,
                   this.icon, this.isLoading = false, this.color,
                   this.outlined = false});
}
```

**Isi wajib:**
- `SizedBox(width: double.infinity)` pembungkus, tinggi 52
- `isLoading == true` → `CircularProgressIndicator` kecil + `onPressed: null`
- `outlined == true` → `OutlinedButton`
- Kalau `icon != null` → `Row(mainAxisSize: min)` ikon + jarak 8 + teks

**Kriteria selesai:**
- [ ] Dipakai di login (`outlined: true` untuk biometrik) dan add_run (simpan)
- [ ] `isLoading` mencegah double-tap

---

## O1-05 · `core/widgets/stat_card.dart`

**Tujuan:** kartu angka statistik. Dipakai di `run_screen` dan `profile_screen`.

**Signature wajib:**
```dart
class StatCard extends StatelessWidget {
  final String label;      // "TOTAL JARAK"
  final String value;      // "24.8"
  final String unit;       // "km"
  final IconData icon;

  const StatCard({super.key, required this.label, required this.value,
                  required this.unit, required this.icon});
}
```

**Isi wajib:**
- `Container` dengan `AppColors.surface`, radius 16, padding 14
- `Column` berisi `Row` (ikon 18 + label kecil `textMuted` uppercase), nilai besar bold,
  satuan kecil di samping nilai
- **Modul II:** wajib memakai `Container`, `Row`, `Column`, `Text`, `Icon`

**Kriteria selesai:**
- [ ] Tampil rapi 3 berdampingan (`Row` + `Expanded`) di `run_screen`
- [ ] Tidak overflow di layar 4.7"

---

## O1-06 · `core/widgets/section_header.dart`

**Tujuan:** judul seksi konsisten ("Riwayat Lari", "Library Latihan", "Statistik 7 Hari").

**Signature wajib:**
```dart
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title,
                       this.actionLabel, this.onAction});
}
```

**Isi wajib:** `Row` dengan `Text` bold di kiri dan `TextButton` di kanan kalau `actionLabel != null`.
Tinggi konsisten 40, `padding` bawah 8.

---

## O1-07 · `models/user.dart`

**Tujuan:** model data user (Modul III: model/class).

**Isi:** persis seperti dokumen induk §5.2. Field `username`, `name`, `email`, `avatarId`,
`factory fromJson`, `toJson()`.

**Kriteria selesai:**
- [ ] `fromJson` tahan nilai null (`as String? ?? ''`)
- [ ] Tidak ada field yang tidak dipakai

---

## O1-08 · `models/workout_run.dart`

**Tujuan:** model Hive untuk riwayat lari (Modul VI). **File inilah yang memblokir Orang 2.**

**Isi wajib:** persis dokumen induk §5.3, plus:
- `workoutType` disimpan sebagai `String` (bukan enum — supaya adapter sederhana)
- getter `paceText` → `"5'30\"/km"` (format `menit'detik"`)
- getter `distanceText` → `"5.24 km"`
- `const String kRunsBox = 'runs';`

**Perintah generate adapter:**
```powershell
cd "D:\Kuliah\Sem 7\Prak Mobile\Tugas Akhir\geezus"
dart run build_runner build --delete-conflicting-outputs
```

**Kriteria selesai:**
- [ ] `workout_run.g.dart` terbentuk, berisi `class WorkoutRunAdapter extends TypeAdapter<WorkoutRun>`
- [ ] `paceSecPerKm` mengembalikan 0 kalau `distanceKm <= 0` (jangan bagi nol)
- [ ] `flutter analyze` bersih

---

# TAHAP S1 — FONDASI LOKAL (Hari 1 sore)

## O1-09 · `services/prefs_service.dart`

**Tujuan:** simpan session & pengaturan pakai `SharedPreferences` (Modul VI).

**Isi:** persis dokumen induk §5.5.

**Kunci penyimpanan — WAJIB PERSIS:**

| Key | Tipe | Isi |
|---|---|---|
| `is_logged_in` | bool | status login |
| `username` | String | username aktif |
| `distance_unit` | String | `'km'` atau `'mi'` |

**Kriteria selesai:**
- [ ] `getDistanceUnit()` mengembalikan `'km'` kalau belum pernah diset
- [ ] `clear()` menghapus **ketiga** key, tidak menyisakan apa pun
- [ ] Semua method `static`

---

## O1-10 · `services/auth_service.dart`

**Tujuan:** validasi login & kelola session.

**Isi:** persis dokumen induk §5.6.

**Daftar akun dummy — WAJIB PERSIS (dipakai demo):**
```dart
const Map<String, String> _accounts = {
  'budi123': 'password123',
  'sari123': 'password123',
};
```

**Isi `login`:**
1. `trim()` username, **jangan** trim password
2. Cek kecocokan di `_accounts`
3. Cocok → `PrefsService.setLoggedIn(true)` + `setUsername(username)` → `return true`
4. Tidak cocok → `return false`

**Kriteria selesai:**
- [ ] `budi123` / `password123` → true
- [ ] password salah → false
- [ ] `logout()` → `PrefsService.clear()`
- [ ] `checkSession()` → `PrefsService.isLoggedIn()`

---

## O1-11 · `main.dart`

**Tujuan:** entry point + semua inisialisasi (Modul I).

**Isi wajib:**

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Modul VI — Hive
  await Hive.initFlutter();
  Hive.registerAdapter(WorkoutRunAdapter());
  await Hive.openBox<WorkoutRun>(kRunsBox);

  // Modul VII — milik Orang 2, cukup dipanggil
  await NotificationService().init();

  runApp(const GeezusApp());
}
```

- `MaterialApp` dengan `title: 'Geezus'`, `debugShowCheckedModeBanner: false`,
  `theme: AppTheme.dark`
- `home:` = widget `AuthGate` yang mengecek session:
  - masih mengecek → tampil `SplashScreen` sederhana (logo + spinner)
  - `checkSession() == true` → `RootNavigation`
  - selain itu → `LoginScreen`

**Kriteria selesai:**
- [ ] Class bernama **`GeezusApp`** (bukan `MyApp`)
- [ ] Hive box `runs` terbuka sebelum `runApp`
- [ ] `NotificationService().init()` dipanggil (kalau stub Orang 2 belum ada, tunggu)
- [ ] App jalan tanpa error di emulator

---

## O1-12 · `shared/root_navigation.dart`

**Tujuan:** navigasi 4 tab (Modul IV).

**Isi wajib:**
- `StatefulWidget` dengan `int _selectedIndex = 0`
- `Scaffold` + `body: _screens[_selectedIndex]` + `bottomNavigationBar: BottomNavigationBar`
- `type: BottomNavigationBarType.fixed`
- `currentIndex: _selectedIndex` + `onTap: (i) => setState(() => _selectedIndex = i)`
- Ini yang membuktikan **`BottomNavigationBar` + `setState`** di Modul IV

**Daftar tab — WAJIB PERSIS:**

| Index | Label | Ikon | Screen |
|---|---|---|---|
| 0 | `Run` | `Icons.directions_run` | `RunScreen` (milikmu) |
| 1 | `Latihan` | `Icons.fitness_center` | `ExerciseScreen` ← **milik Orang 2** |
| 2 | `Nearby` | `Icons.place` | `NearbyScreen` ← **milik Orang 2** |
| 3 | `Profile` | `Icons.person` | `ProfileScreen` (milikmu) |

**Import tambahan yang dibutuhkan (dari stub Orang 2):**
```dart
import '../features/exercise/views/exercise_screen.dart';
import '../features/lbs/views/nearby_screen.dart';
```

Pakai `IndexedStack` untuk body supaya state tab tidak hilang saat pindah tab.

**Kriteria selesai:**
- [ ] 4 tab bisa diklik dan isinya berganti
- [ ] Pindah tab lalu kembali → isi (misal hasil scroll) tidak ter-reset
- [ ] Back button di tab 0 → keluar app (bukan ke login), karena `pushReplacement` dari login

---

# TAHAP S2 — LOGIN (Hari 2)

## O1-13 · `features/auth/views/login_screen.dart`

**Tujuan:** layar login fungsional. Ini bukti terbesar **Modul III + IV** bagimu.

**Wajib memakai (cek satu-satu):**

| # | Item | Kenapa |
|---|---|---|
| 1 | `StatefulWidget` | Modul III |
| 2 | 2 × `TextEditingController` + `dispose()` | Modul III |
| 3 | `Form` + `GlobalKey<FormState>` | Modul III |
| 4 | 2 × `AppTextField` (memakai `TextFormField` + `validator`) | Modul II-17, III-E |
| 5 | `setState` untuk `_isLoginFailed` | Modul III |
| 6 | Conditional styling: `hasError: _isLoginFailed` → border merah | Modul III-D |
| 7 | `SnackBar` saat gagal | Modul III-B |
| 8 | `TextButton` "Lupa password?" | Modul II-10 |
| 9 | `AppButton(outlined: true)` biometrik | Modul II-11 |
| 10 | `SingleChildScrollView` | Modul II-23 |
| 11 | `Image.asset('assets/images/logo_geezus.png')` | Modul II-14 |
| 12 | `Navigator.pushReplacement` ke `RootNavigation` | Modul IV-3 |
| 13 | `AutofillHints` + `keyboardType` + `textInputAction` | kualitas |

**Alur `_handleLogin`:**
```
1. kalau _formKey.currentState!.validate() == false → return
2. setState(_isLoading = true, _isLoginFailed = false)
3. ok = await AuthService.login(u, p)
4. kalau !mounted → return
5. ok  → Navigator.pushReplacement(→ RootNavigation)
   !ok → setState(_isLoginFailed = true)
         ScaffoldMessenger.showSnackBar('Username atau password salah')
6. setState(_isLoading = false)
```

**Validator:**
- Username: wajib isi, min 4 karakter
- Password: wajib isi, min 6 karakter

**Copywriting (ganti dari versi lama yang nuansa game):**
- Judul: `GEEZUS`
- Subjudul: `Catat lari, capai target`
- ❌ Hapus kata "gamified", "NFT", "boss", "AI coach"

**Kriteria selesai:**
- [ ] Field kosong → pesan error di bawah field, tidak pindah layar
- [ ] Password salah → SnackBar **dan** border merah
- [ ] Login benar → masuk `RootNavigation`
- [ ] Back setelah login → **tidak** kembali ke login
- [ ] Keyboard muncul → tidak overflow
- [ ] Password ter-mask

---

# TAHAP S3 — LAYAR RUN (Hari 3)

## O1-14 · `features/run/views/run_screen.dart`

**Tujuan:** layar utama. Bukti **Modul II (`GridView.builder`), IV, VI (`ValueListenableBuilder`)**.

**Struktur:**
```
Scaffold
 └ AppBar(title: 'Geezus', actions: [IconButton → GuideScreen])
 └ body: SingleChildScrollView
    ├ Row  3 × StatCard   ← TOTAL JARAK / TOTAL SESI / RATA PACE
    ├ SectionHeader('Library Latihan')
    ├ GridView.builder (shrinkWrap: true, physics: NeverScrollableScrollPhysics)
    │    crossAxisCount: 2, 6 item
    ├ SectionHeader('Riwayat Lari')
    └ ValueListenableBuilder<Box<WorkoutRun>>
         ├ kosong → teks/pustaka EmptyState (milik Orang 2)
         └ ada    → ListView.builder (shrinkWrap: true)
                     ListTile: tanggal • jenis • jarak • pace
 └ floatingActionButton: push → AddRunScreen()
```

**6 kartu workout library (statis — ini konten aplikasi, bukan data user):**

| Nama | Ikon |
|---|---|
| Easy Run | `Icons.directions_walk` |
| Interval | `Icons.bolt` |
| Tempo Run | `Icons.speed` |
| Long Run | `Icons.route` |
| Recovery | `Icons.self_improvement` |
| Hill Run | `Icons.terrain` |

**Hitungan statistik — WAJIB dari Hive, bukan hardcode:**
- Total jarak = `sum(distanceKm)` → 2 desimal, satuan ikut `PrefsService.getDistanceUnit()`
- Total sesi = `box.length`
- Rata pace = `totalDurationSec / totalDistanceKm` → `paceText`

**Aksi per item riwayat:**
- Tap → `Navigator.push` ke `RunDetailScreen(run: item)` ← **passing data** (Modul IV)
- Long-press → dialog konfirmasi → `box.deleteAt(index)` ✅ **D**elete
- Ikon edit → `Navigator.push` ke `AddRunScreen(existingRun: item, index: idx)` ✅ **U**pdate

**Kriteria selesai:**
- [ ] `GridView.builder` benar-benar ada (Modul II-22)
- [ ] `ValueListenableBuilder` + `box.listenable()` (Modul VI)
- [ ] Tambah 1 run dari AddRun → list langsung bertambah **tanpa** `setState` manual
- [ ] Hapus 1 run → list berkurang
- [ ] Tap item → detail terbuka dan data sesuai
- [ ] Statistik ikut berubah
- [ ] Box kosong → tampil pesan, bukan layar putih

---

# TAHAP S4 — FORM CRUD (Hari 4)

## O1-15 · `features/run/views/add_run_screen.dart`

**Tujuan:** form tambah **dan** ubah. Bukti **Modul III (`validator`) + VI (`add`/`putAt`)**.

**Signature konstruktor — WAJIB PERSIS** (dipanggil dari `run_screen`):
```dart
class AddRunScreen extends StatefulWidget {
  final WorkoutRun? existingRun;   // null = mode tambah
  final int? index;                // null = mode tambah
  const AddRunScreen({super.key, this.existingRun, this.index});
}
```

**Field form (semua via `AppTextField`):**

| Field | Keyboard | Validator |
|---|---|---|
| Jarak (km) | `numberWithOptions(decimal: true)` | wajib, > 0, ≤ 100 |
| Durasi (menit) | `number` | wajib, > 0, ≤ 600 |
| Langkah | `number` | wajib, ≥ 0 |
| Jenis latihan | `DropdownButtonFormField` 6 pilihan | wajib pilih |

**Alur simpan:**
```
1. validate() gagal → return
2. susun WorkoutRun
   mode tambah : id = DateTime.now().millisecondsSinceEpoch.toString()
                 date = DateTime.now()
                 box.add(run)
   mode ubah   : box.putAt(widget.index!, run)
3. ScaffoldMessenger.showSnackBar('Berhasil disimpan')
4. Navigator.pop(context, true)
```

**Mode ubah:** isi controller di `initState` dari `widget.existingRun`.
Judul AppBar: `'Tambah Lari'` / `'Ubah Lari'`.

**Kriteria selesai:**
- [ ] Kosongkan field → pesan error muncul, tidak tersimpan
- [ ] Simpan → kembali ke `run_screen` + SnackBar
- [ ] Mode ubah → field terisi otomatis; simpan → data berubah, **bukan** dobel
- [ ] `controller.dispose()` dipanggil di `dispose()`

---

# TAHAP S5 — PROFIL (Hari 5)

## O1-16 · `features/profile/views/profile_screen.dart`

**Tujuan:** bukti **Modul II (`Stack` + `GridView`)** + **Modul IV (`pushAndRemoveUntil`)**.

**Terima data via constructor (Modul IV — passing data):**
```dart
class ProfileScreen extends StatefulWidget {   // Stateful karena dropdown butuh setState
  final User user;
  const ProfileScreen({super.key, required this.user});
}
```
Di `root_navigation.dart`, susun `User` dari `PrefsService.getUsername()` lalu kirim.

**Struktur:**
```
Scaffold
 └ AppBar(title: 'Profil')
 └ SingleChildScrollView
    ├ Stack  ← Modul II-8
    │   ├ CircleAvatar(radius: 48)
    │   └ Positioned(bottom: 0, right: 0) → Container bulat ikon kamera
    │        (klik → SnackBar 'Fitur ganti foto segera hadir')
    ├ Text(nama) + Text('@username')
    ├ SectionHeader('Statistik 7 Hari Terakhir')
    ├ GridView  ← Modul II-21
    │   crossAxisCount: 4, 7 item (Sen..Min)
    │   tiap sel: nama hari + jarak km dari Hive
    ├ Card pengaturan
    │   └ ListTile + DropdownButton distance unit (km / mi)
    └ AppButton('Keluar', color: AppColors.danger)
```

**Dropdown distance unit — WAJIB berfungsi:**
`onChanged` harus benar-benar:
```dart
onChanged: (val) async {
  if (val == null) return;
  await PrefsService.setDistanceUnit(val);
  setState(() => _unit = val);
}
```
Bug lama: `onChanged: (v) {}` kosong → pilihan balik ke default. **Jangan diulangi.**

**Logout (Modul IV-4):**
```
await AuthService.logout();
Navigator.pushAndRemoveUntil(
  MaterialPageRoute(builder: (_) => const LoginScreen()),
  (route) => false,
);
```

**Kriteria selesai:**
- [ ] `Stack` + `Positioned` ada; badge kamera terlihat menempel di avatar
- [ ] `GridView` 7 hari tampil; angka dari Hive, **bukan** hardcode
- [ ] Ganti unit km → mi → tutup app → buka lagi → **masih mi**
- [ ] Logout → kembali ke login; tekan back **tidak** balik ke home
- [ ] Tidak ada `Color(0xFF...)` di file ini

---

# TAHAP S7 — PENUTUP (Hari 7)

## O1-17 · Test + README

**`test/widget_test.dart`** — minimal 3 test yang **benar-benar lulus**:

| # | Test | Isi |
|---|---|---|
| 1 | Tema ter-render | `pumpWidget(MaterialApp(theme: AppTheme.dark, home: Scaffold()))` → tidak throw |
| 2 | `AppTextField` | render dengan label `'Username'` → `find.text('Username')` ketemu |
| 3 | Format pace | `WorkoutRun` pace 330 detik/km → `paceText` mengandung `5'30"` |

❌ Hapus total isi lama yang memanggil `MyApp()` — itu yang membuat `flutter test` gagal compile.

**`README.md`** wajib berisi:
1. Nama aplikasi + 2 kalimat deskripsi
2. Screenshot (minimal 2)
3. Cara menjalankan (`flutter pub get` → `dart run build_runner build` → `flutter run`)
4. **Tabel akun demo:** `budi123` / `password123`
5. **Tabel fitur per modul (I–VII)** — salin dari dokumen induk §8
6. Daftar dependency + API yang dipakai (`wger.de`, Open-Meteo)
7. Pembagian tugas (siapa mengerjakan apa)

**Kriteria selesai:**
- [ ] `flutter test` → semua lulus
- [ ] `flutter analyze` → 0 error, 0 warning
- [ ] README bisa dipahami orang yang belum pernah lihat proyek

---

## CHECKLIST AKHIR ORANG 1

- [ ] 17 task selesai semua (`O1-01` … `O1-17`)
- [ ] `flutter analyze` → 0 error 0 warning
- [ ] `flutter test` → lulus
- [ ] `grep -r "Color(0xFF" lib/features/` → kosong
- [ ] `grep -rn "MyApp" lib/ test/` → kosong
- [ ] `grep -rn "boss\|coach\|damage\|nft\|gemini" lib/` → kosong
- [ ] Semua `TextEditingController` di-`dispose()`
- [ ] README selesai

---

## URUTAN KERJA HARIAN

| Hari | Task | Catatan |
|---|---|---|
| 1 pagi | `O1-01` → `O1-02` → `O1-03` → `O1-04` → `O1-05` → `O1-06` → `O1-07` → `O1-08` | **Push setelah O1-08** — Orang 2 menunggu |
| 1 sore | `O1-09` → `O1-10` → `O1-11` → `O1-12` | App sudah bisa login & pindah tab |
| 2 | `O1-13` | Login |
| 3 | `O1-14` | Layar Run |
| 4 | `O1-15` | Form CRUD |
| 5 | `O1-16` | Profil |
| 6 | — | Bantu integrasi, perbaiki bug |
| 7 | `O1-17` | Test + README |
