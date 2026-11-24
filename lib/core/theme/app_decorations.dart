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

  /// Kartu permukaan: putih + garis rambut + bayangan lembut.
  ///
  /// Di tema terang bayangan ini yang membuat kartu "terangkat" dari kanvas.
  /// [elevated] menambah bayangan berwarna merek (untuk kartu sorotan).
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
          ? glowFor(AppColors.primary, opacity: 0.18, blur: 26, dy: 12)
          : [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
    );
  }

  /// Panel hero: gradien terang + garis + bayangan tipis.
  static BoxDecoration hero({double radius = radiusLg}) {
    return BoxDecoration(
      gradient: AppColors.heroGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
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
  ///
  /// Di tema terang opasitasnya lebih rendah dari tema gelap: kalau terlalu
  /// pekat, tombol ungu terlihat "kotor" di atas latar putih.
  static List<BoxShadow> glowFor(
    Color color, {
    double opacity = 0.22,
    double blur = 20,
    double dy = 8,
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
