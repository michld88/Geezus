import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import 'app_button.dart';

/// Ilustrasi "belum ada data". Dipakai di run_screen (riwayat kosong)
/// dan exercise_screen (gagal memuat / hasil pencarian kosong).
///
/// Modul II-14: memakai Image.asset dengan errorBuilder supaya tidak
/// muncul kotak merah kalau aset hilang.
class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Versi ringkas (ilustrasi kecil di kiri). Dipakai kalau empty state berada
  /// di bagian bawah halaman yang bisa digulir — versi penuh terlalu tinggi dan
  /// ilustrasinya terpotong tepi layar.
  final bool compact;

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact();

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ilustrasi + lingkaran cahaya di belakangnya.
            SizedBox(
              width: 176,
              height: 176,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    // Di tema terang cukup pendar tipis: ilustrasinya sudah
                    // berwarna ungu pekat, jadi tidak perlu latar yang kuat.
                    decoration: AppDecorations.glowCircle(
                      AppColors.primary,
                      opacity: 0.10,
                    ),
                  ),
                  Image.asset(
                    'assets/images/empty_state.png',
                    height: 124,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.inbox_outlined,
                      size: 84,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMain,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 7),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  icon: Icons.refresh,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Baris ringkas: ikon bulat di kiri, teks di kanan.
  ///
  /// Sengaja TIDAK memakai ilustrasi `empty_state.png` di sini: bentuk cincin
  /// putus-putusnya mirip tombol "+", jadi terlihat seperti tombol kedua di
  /// sebelah FAB. Versi penuh tetap memakai `Image.asset` (Modul II).
  Widget _buildCompact() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: AppDecorations.card(radius: AppDecorations.radiusMd),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: AppDecorations.iconChip(color: AppColors.primary),
            child: const Icon(
              Icons.route_outlined,
              size: 21,
              color: AppColors.primaryLight,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
