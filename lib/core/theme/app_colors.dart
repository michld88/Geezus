import 'package:flutter/material.dart';

/// ==========================================================================
///  PALET WARNA GEEZUS — TEMA TERANG (v4.0)
/// ==========================================================================
///
///  ATURAN: file ini SATU-SATUNYA tempat warna ditulis. Jangan pernah menulis
///  `Color(0xFF...)` atau `Colors.blue` di file lain — nanti saat live coding
///  ada warna yang tertinggal dan tampilan jadi belang.
///
///  CARA GANTI TEMA SAAT LIVE CODING
///  --------------------------------
///  Semua warna ada di blok "PALET" di bawah. Alur paling aman:
///
///   1. Ganti 3 baris keluarga merek (`primary`, `primaryLight`, `primaryDeep`)
///      BERSAMAAN. Ketiganya satu keluarga:
///        primary      = warna utama, dipakai tombol & ikon aktif
///        primaryLight = versi KONTRAS TINGGI (di tema terang = lebih GELAP),
///                       dipakai untuk teks/ikon ungu di atas latar putih
///        primaryDeep  = versi paling gelap, dipakai ujung gradien
///   2. Kalau mau hijau/merah/biru ikut berubah, ganti `action`/`danger`/`info`.
///   3. Simpan → tekan `r` (hot reload). Tidak perlu restart aplikasi.
///
///  PATOKAN KONTRAS (biar tetap terbaca, jangan dilanggar saat ganti warna):
///   - `textMain` di atas `surface`  : minimal 12:1  (sekarang ±16:1)
///   - `textMuted` di atas `surface` : minimal 4.5:1 (sekarang ±6:1)
///   - `textDim`  di atas `surface`  : minimal 4.5:1 (sekarang ±4.6:1)
///   - teks putih di atas `primary`  : minimal 4.5:1 (sekarang ±4.8:1)
///   - teks putih di atas `action`   : hanya untuk huruf tebal ≥ 14 px
///
///  Cek kontras cepat: https://webaim.org/resources/contrastchecker/
///
/// ==========================================================================
class AppColors {
  const AppColors._();

  // ------------------------------------------------------------------------
  //  PALET — ubah nilai di sini saja
  // ------------------------------------------------------------------------

  // --- Keluarga warna merek (ungu). Ubah ketiganya bersamaan! ---
  static const Color primary = Color(0xFF6C5CE7); // tombol, ikon aktif
  static const Color primaryLight = Color(0xFF5B4BD6); // teks/ikon ungu
  static const Color primaryDeep = Color(0xFF3F35B8); // ujung gradien

  // --- Warna status ---
  static const Color action = Color(0xFF0E8F70); // hijau: mulai/aktif/dekat
  static const Color danger = Color(0xFFD93A57); // hapus, error
  static const Color dangerDeep = Color(0xFF8E1B34); // latar snackbar error
  static const Color warning = Color(0xFFA96A00); // edit, peringatan
  static const Color info = Color(0xFF0B84AE); // info, statistik

  // --- Lapisan latar: dari paling belakang ke paling depan ---
  // Kanvas sengaja dibuat lebih gelap dari kartu supaya kartu putih "terangkat"
  // tanpa perlu bayangan tebal (pola yang sama dipakai iOS: #F2F2F7).
  static const Color bg = Color(0xFFEFF1F8); // kanvas aplikasi
  static const Color surface = Color(0xFFFFFFFF); // kartu
  static const Color surfaceAlt = Color(0xFFF4F6FB); // kolom di dalam kartu
  static const Color surfaceHigh = Color(0xFFE6EAF4); // chip, skeleton

  // --- Garis ---
  static const Color border = Color(0x140F1734); // 8% tinta
  static const Color borderStrong = Color(0x24101734); // 14% tinta

  // --- Teks (gelap di atas terang) ---
  static const Color textMain = Color(0xFF10142B); // judul, angka
  static const Color textMuted = Color(0xFF545B73); // keterangan
  static const Color textDim = Color(0xFF6E7590); // label kecil

  // --- Bayangan: dipakai AppDecorations untuk kedalaman di tema terang ---
  static const Color shadow = Color(0x1A101828);

  // --- Gradien ---
  /// Gradien merek: untuk tombol/sorotan yang teksnya PUTIH.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDeep],
  );

  /// Gradien hero: kartu besar di puncak layar. Sengaja dibuat terang supaya
  /// teks di dalamnya tetap memakai token teks biasa (bukan putih).
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDEAFF), Color(0xFFF6F4FF), Color(0xFFFFFFFF)],
  );

  /// Gradien kartu biasa: nyaris putih, cuma memberi sedikit dimensi.
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFBFF)],
  );

  /// Gradien penanda "aktif/hari ini": teksnya PUTIH.
  static const LinearGradient activeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  // ------------------------------------------------------------------------
  //  Turunan otomatis di bawah ini — tidak perlu diubah.
  //  (hanya jalan pintas supaya layar tidak menulis angka transparansi)
  // ------------------------------------------------------------------------

  /// Latar tipis untuk chip/pil berwarna.
  static Color tint(Color color, [double opacity = 0.12]) =>
      color.withValues(alpha: opacity);
}
