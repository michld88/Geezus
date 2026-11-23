import 'package:shared_preferences/shared_preferences.dart';

/// Service untuk menyimpan session & pengaturan pakai SharedPreferences.
/// Modul VI: penyimpanan lokal sederhana.
class PrefsService {
  static const _keyLoggedIn     = 'is_logged_in';
  static const _keyUsername     = 'username';
  static const _keyDistanceUnit = 'distance_unit';

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, value);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<void> setUsername(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, value);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  static Future<void> setDistanceUnit(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDistanceUnit, value);
  }

  /// Mengembalikan 'km' kalau belum pernah diset.
  static Future<String> getDistanceUnit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDistanceUnit) ?? 'km';
  }

  /// Hapus semua tiga key sekaligus (saat logout).
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyDistanceUnit);
  }
}
