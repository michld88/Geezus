import 'package:geolocator/geolocator.dart';

/// Pembungkus `geolocator` (Modul VII).
///
/// UI tidak boleh memanggil `Geolocator` langsung — semua lewat sini supaya
/// penanganan permission & error konsisten di satu tempat.
class LocationService {
  /// Apakah GPS perangkat sedang aktif?
  static Future<bool> isServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Apakah izin lokasi sudah pernah diberikan? (tanpa memunculkan dialog)
  ///
  /// Dipakai untuk mengukur jarak otomatis saat tab dibuka: kalau izin sudah
  /// ada kita ukur diam-diam, kalau belum kita tunggu user menekan tombol.
  static Future<bool> isPermissionGranted() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Pastikan izin lokasi sudah diberikan.
  ///
  /// Mengembalikan `true` kalau boleh lanjut mengambil posisi.
  /// `false` kalau ditolak permanen (deniedForever) atau ditolak user.
  static Future<bool> ensurePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  /// Ambil posisi sekarang. Melempar Exception kalau gagal.
  static Future<Position> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      throw Exception('Gagal mengambil lokasi. Pastikan GPS aktif.');
    }
  }

  /// Jarak dua koordinat dalam meter (haversine, dari geolocator).
  static double distanceInMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }

  /// "84 m" atau "1.2 km"
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
