import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Kumpulan `BoxDecoration` siap pakai.
///
/// Tujuannya cuma satu: supaya bentuk kartu, chip, dan bayangan di seluruh
/// aplikasi konsisten. Kalau mau mengubah sudut semua kartu, ubah di sini.
abstract class AppDecorations {
  /// Radius standar. Kartu besar memakai [radiusLg], chip memakai [radiusSm].
  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;

  /// Kartu permukaan: gradien tipis + garis rambut.
  static BoxDecoration card({
    double radius = radiusMd,
    Gradient? gradient,
    Color? color,
    Color? borderColor,
    bool elevated = false,
  }) {
    return BoxDecoration(
      gradient: color == null ? (gradient ?? AppColors.cardGradient) : null,
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppColors.border),
      boxShadow: elevated
          ? glowFor(AppColors.primary, opacity: 0.16, blur: 28, dy: 12)
          : null,
    );
  }

  /// Panel hero: gradien merek gelap + garis lebih terang.
  static BoxDecoration hero({double radius = radiusLg}) {
    return BoxDecoration(
      gradient: AppColors.heroGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.border),
    );
  }

  /// Kotak ikon kecil: warna aksen dengan latar aksen 14% opasitas.
  static BoxDecoration iconChip({
    required Color color,
    double radius = radiusSm,
    double opacity = 0.14,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: color.withValues(alpha: 0.22)),
    );
  }

  /// Latar chip label (kategori, otot, satuan).
  static BoxDecoration pill({Color color = AppColors.primaryLight}) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: 0.20)),
    );
  }

  /// Bayangan berwarna — dipakai tombol utama & elemen aktif.
  static List<BoxShadow> glowFor(
    Color color, {
    double opacity = 0.32,
    double blur = 24,
    double dy = 10,
  }) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        blurRadius: blur,
        offset: Offset(0, dy),
      ),
    ];
  }

  /// Lingkaran cahaya lembut untuk latar layar (login, empty state).
  static BoxDecoration glowCircle(Color color, {double opacity = 0.20}) {
    return BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: 0),
        ],
        stops: const [0.0, 1.0],
      ),
    );
  }
}
