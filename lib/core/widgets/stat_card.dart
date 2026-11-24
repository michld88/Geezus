import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

/// Kartu angka statistik.
/// Dipakai di run_screen dan profile_screen (3 kartu berdampingan).
///
/// Hierarki visual: chip ikon → angka besar → label kecil.
/// Angka memakai *tabular figures* supaya lebarnya tidak "goyang" saat nilainya
/// berubah (mis. 9.9 → 10.1).
class StatCard extends StatelessWidget {
  final String label; // "TOTAL JARAK"
  final String value; // "24.8"
  final String unit; // "km"
  final IconData icon;

  /// Warna aksen chip ikon. Default ungu merek.
  final Color? accent;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? AppColors.primaryLight;

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
      decoration: AppDecorations.card(radius: AppDecorations.radiusMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: AppDecorations.iconChip(color: color),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                    height: 1.0,
                    color: AppColors.textMain,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
