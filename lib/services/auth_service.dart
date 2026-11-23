import 'prefs_service.dart';

/// Service autentikasi — validasi login & kelola session.
/// Modul III + VI.
class AuthService {
  /// Akun dummy untuk demo. WAJIB PERSIS — jangan diubah.
  static const Map<String, String> _accounts = {
    'budi123': 'password123',
    'sari123': 'password123',
  };

  /// Kembalikan true kalau username & password cocok dengan akun dummy.
  /// Username di-trim, password tidak.
  static Future<bool> login(String username, String password) async {
    final trimmedUsername = username.trim();
    final expectedPassword = _accounts[trimmedUsername];
    if (expectedPassword == null || expectedPassword != password) {
      return false;
    }
    await PrefsService.setLoggedIn(true);
    await PrefsService.setUsername(trimmedUsername);
    return true;
  }

  /// Hapus session di PrefsService.
  static Future<void> logout() async {
    await PrefsService.clear();
  }

  /// True kalau session masih ada.
  static Future<bool> checkSession() async {
    return PrefsService.isLoggedIn();
  }
}
