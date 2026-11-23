import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../models/workout_run.dart';
import '../../../services/prefs_service.dart';
import '../../../features/guide/views/guide_screen.dart';
import 'add_run_screen.dart';
import 'run_detail_screen.dart';

/// Layar utama Run. Modul II: GridView.builder. Modul IV: push + passing data.
/// Modul VI: ValueListenableBuilder dengan Hive box.
class RunScreen extends StatefulWidget {
  const RunScreen({super.key});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  String _unit = 'km';

  // 6 kartu workout library — konten statis aplikasi
  static const _library = [
    {'name': 'Easy Run',  'icon': Icons.directions_walk},
    {'name': 'Interval',  'icon': Icons.bolt},
    {'name': 'Tempo Run', 'icon': Icons.speed},
    {'name': 'Long Run',  'icon': Icons.route},
    {'name': 'Recovery',  'icon': Icons.self_improvement},
    {'name': 'Hill Run',  'icon': Icons.terrain},
  ];

  @override
  void initState() {
    super.initState();
    _loadUnit();
  }

  Future<void> _loadUnit() async {
    final unit = await PrefsService.getDistanceUnit();
    if (mounted) setState(() => _unit = unit);
  }

  /// Hitung total jarak dari Hive box
  double _totalDistance(Box<WorkoutRun> box) {
    double total = 0;
    for (final run in box.values) {
      total += run.distanceKm;
    }
    return total;
  }

  /// Hitung pace rata-rata dari Hive box
  String _avgPace(Box<WorkoutRun> box) {
    if (box.isEmpty) return "0'00\"";
    double totalDist = 0;
    int totalDur = 0;
    for (final run in box.values) {
      totalDist += run.distanceKm;
      totalDur  += run.durationSec;
    }
    if (totalDist <= 0) return "0'00\"";
    final secPerKm = (totalDur / totalDist).round();
    final m = secPerKm ~/ 60;
    final s = secPerKm % 60;
    return "$m'${s.toString().padLeft(2, '0')}\"";
  }

  void _confirmDelete(BuildContext ctx, Box<WorkoutRun> box, int index) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Lari'),
        content: const Text('Yakin ingin menghapus catatan lari ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              box.deleteAt(index);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<WorkoutRun>(kRunsBox);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geezus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Panduan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GuideScreen()),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<WorkoutRun>>(
        valueListenable: box.listenable(),
        builder: (context, runBox, _) {
          final totalDist = _totalDistance(runBox);
          final distDisplay = _unit == 'mi'
              ? (totalDist * 0.621371).toStringAsFixed(2)
              : totalDist.toStringAsFixed(2);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3 StatCard berdampingan — Modul II
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Jarak',
                        value: distDisplay,
                        unit: _unit,
                        icon: Icons.straighten,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard(
                        label: 'Total Sesi',
                        value: '${runBox.length}',
                        unit: 'sesi',
                        icon: Icons.flag,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard(
                        label: 'Rata Pace',
                        value: _avgPace(runBox),
                        unit: '/km',
                        icon: Icons.timer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Library latihan statis — Modul II GridView.builder
                const SectionHeader(title: 'Library Latihan'),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _library.length,
                  itemBuilder: (_, i) {
                    final item = _library[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Icon(item['icon'] as IconData, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            item['name'] as String,
                            style: const TextStyle(
                              color: AppColors.textMain,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Riwayat lari — Modul VI ValueListenableBuilder
                const SectionHeader(title: 'Riwayat Lari'),
                const SizedBox(height: 8),

                if (runBox.isEmpty)
                  const EmptyState(
                    title: 'Belum ada catatan lari',
                    subtitle: 'Tekan tombol + untuk mulai mencatat.',
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: runBox.length,
                    itemBuilder: (_, index) {
                      final run = runBox.getAt(index)!;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 2,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.directions_run,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          run.workoutType,
                          style: const TextStyle(
                            color: AppColors.textMain,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${run.distanceText} · ${run.paceText}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18, color: AppColors.textMuted),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddRunScreen(
                                    existingRun: run,
                                    index: index,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RunDetailScreen(run: run),
                          ),
                        ),
                        onLongPress: () => _confirmDelete(context, runBox, index),
                      );
                    },
                  ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddRunScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
