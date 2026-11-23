import 'package:flutter/material.dart';

/// Satu sumber warna untuk seluruh aplikasi.
/// Jangan tulis Color(0xFF...) di file features/ — selalu pakai class ini.
abstract class AppColors {
  static const Color primary    = Color(0xFF6C5CE7); // Ungu brand, tombol utama
  static const Color bg         = Color(0xFF121212); // Scaffold background
  static const Color surface    = Color(0xFF1E1E2C); // Card, panel
  static const Color surfaceAlt = Color(0xFF2D2B55); // Kotak highlight
  static const Color action     = Color(0xFF00B894); // Tombol hijau (simpan/mulai)
  static const Color danger     = Color(0xFFFF5252); // Hapus, error
  static const Color warning    = Color(0xFFFFB020); // Peringatan
  static const Color textMuted  = Color(0xFF9E9E9E); // Teks sekunder
  static const Color textMain   = Color(0xFFECECEC); // Teks utama
}
