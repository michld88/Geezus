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

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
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
                    decoration: AppDecorations.glowCircle(
                      AppColors.primary,
                      opacity: 0.22,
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
}
