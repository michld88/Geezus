import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../models/workout_run.dart';

/// Detail satu sesi lari (Modul IV `pop`, Modul VI `delete`).
class RunDetailScreen extends StatefulWidget {
  final WorkoutRun run;

  const RunDetailScreen({super.key, required this.run});

  @override
  State<RunDetailScreen> createState() => _RunDetailScreenState();
}

class _RunDetailScreenState extends State<RunDetailScreen> {
  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String get _dateText {
    final d = widget.run.date;
    return '${_dayNames[d.weekday - 1]}, ${d.day} '
        '${_monthNames[d.month - 1]} ${d.year}';
  }

  String get _durationText {
    final total = widget.run.durationSec;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get _stepsPerMinute {
    final minutes = widget.run.durationSec / 60;
    if (minutes <= 0) return '-';
    return (widget.run.steps / minutes).toStringAsFixed(0);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text(
          'Catatan lari ini akan dihapus permanen dan tidak bisa '
          'dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // WorkoutRun extends HiveObject → hapus dirinya sendiri dari box.
    await widget.run.delete();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Catatan lari dihapus.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Lari'),
        actions: [
          IconButton(
            tooltip: 'Hapus',
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------------------------------- kartu judul
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: AppDecorations.hero(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      run.workoutType,
                      style: const TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 0.4,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _dateText,
                    style: const TextStyle(
                      color: AppColors.textMain,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${run.distanceText}  ·  ${run.paceText}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---------------------------------------------- 4 statistik
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Jarak',
                    value: run.distanceText.split(' ').first,
                    unit: run.distanceText.split(' ').last,
                    icon: Icons.route,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Durasi',
                    value: _durationText,
                    unit: 'mnt',
                    icon: Icons.timer_outlined,
                    accent: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Pace',
                    value: run.paceText.split(' ').first,
                    unit: 'per km',
                    icon: Icons.speed,
                    accent: AppColors.action,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Langkah',
                    value: run.steps.toString(),
                    unit: 'kali',
                    icon: Icons.directions_walk,
                    accent: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // ------------------------------------------------ info teknis
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: AppDecorations.card(radius: 16),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.bolt,
                    label: 'Langkah per menit',
                    value: _stepsPerMinute,
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.equalizer,
                    label: 'Total langkah',
                    value: '${run.steps}',
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.fingerprint,
                    label: 'ID catatan',
                    value: run.id,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Kembali ke riwayat'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: AppDecorations.iconChip(color: AppColors.textMuted),
          child: Icon(icon, size: 14, color: AppColors.textMuted),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
