import 'package:flutter/material.dart';

/// Satu-satunya sumber warna untuk seluruh aplikasi.
///
/// Aturan: **jangan** menulis `Color(0xFF...)` di dalam `features/`.
/// Kalau butuh warna baru, tambahkan di sini lebih dulu.
abstract class AppColors {
  // ------------------------------------------------------------------ brand
  /// Warna merek. Sama dengan warna logo (`assets/images/logo_geezus.png`).
  static const Color primary = Color(0xFF6C5CE7);

  /// Versi terang dari [primary]. **Pakai ini untuk teks/ikon di atas latar
  /// gelap** — kontras `primary` mentah terlalu rendah untuk teks kecil.
  static const Color primaryLight = Color(0xFF8B7CFF);

  /// Ujung gelap gradien merek.
  static const Color primaryDeep = Color(0xFF4B3FD4);

  static const Color action = Color(0xFF00D2A8);
  static const Color danger = Color(0xFFFF5C7A);

  /// Merah gelap untuk latar SnackBar error (teks putih tetap terbaca).
  static const Color dangerDeep = Color(0xFF8C1F3D);
  static const Color warning = Color(0xFFFFC14D);
  static const Color info = Color(0xFF4DD4FF);

  // -------------------------------------------------------- latar & lapisan
  /// Latar paling belakang (di bawah segalanya).
  static const Color bg = Color(0xFF0A0A0F);

  /// Permukaan standar: kartu, AppBar, bottom bar.
  static const Color surface = Color(0xFF14141C);

  /// Satu tingkat di atas [surface]: kotak sorotan, sel grid, header kecil.
  static const Color surfaceAlt = Color(0xFF1E1D2B);

  /// Dua tingkat di atas [surface]: chip, badge, kolom input saat fokus.
  static const Color surfaceHigh = Color(0xFF272633);

  // ------------------------------------------------------------------ garis
  /// Garis rambut 8% putih — pengganti `elevation` supaya kartu tetap terpisah
  /// tanpa bayangan tebal.
  static const Color border = Color(0x14FFFFFF);

  /// Garis sedikit lebih tegas untuk elemen yang perlu dibaca (input, tombol
  /// outlined).
  static const Color borderStrong = Color(0x26FFFFFF);

  // -------------------------------------------------------------------- teks
  static const Color textMain = Color(0xFFF3F4F9);
  static const Color textMuted = Color(0xFF9DA2B5);
  static const Color textDim = Color(0xFF6B6F82);

  // ---------------------------------------------------------------- gradien
  /// Gradien merek: tombol utama, aksen, garis judul.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primaryDeep],
  );

  /// Gradien panel hero di beranda.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF272046), Color(0xFF1A172E), Color(0xFF14141C)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Gradien halus untuk kartu biasa — memberi kedalaman tanpa bayangan.
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B1A27), Color(0xFF14141C)],
  );

  /// Gradien untuk sel yang sedang aktif/dipilih.
  static const LinearGradient activeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary],
  );
}
