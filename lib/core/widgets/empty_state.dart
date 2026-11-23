import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// STUB EmptyState — implementasi penuh dikerjakan Orang 2.
/// Dipakai di run_screen ketika riwayat lari kosong.
class EmptyState extends StatelessWidget {
  final String message;
  const EmptyState({super.key, this.message = 'Belum ada data'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
