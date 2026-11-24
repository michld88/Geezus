import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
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

  // 6 kartu workout library - konten statis aplikasi
  // Tiap kartu punya warna aksen sendiri supaya enam ikon tidak terlihat sama.
  // Warnanya tetap diambil dari AppColors, jadi ikut berubah saat tema diubah.
  static const _library = [
    {'name': 'Easy Run', 'icon': Icons.directions_walk, 'accent': AppColors.action},
    {'name': 'Interval', 'icon': Icons.bolt, 'accent': AppColors.warning},
    {'name': 'Tempo Run', 'icon': Icons.speed, 'accent': AppColors.info},
    {'name': 'Long Run', 'icon': Icons.route, 'accent': AppColors.primary},
    {'name': 'Recovery', 'icon': Icons.self_improvement, 'accent': AppColors.primaryLight},
    {'name': 'Hill Run', 'icon': Icons.terrain, 'accent': AppColors.primaryDeep},
  ];

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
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

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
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
      totalDur += run.durationSec;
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
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<WorkoutRun>(kRunsBox);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.bolt, size: 15, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text('Geezus'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Panduan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GuideScreen()),
            ),
          ),
          const SizedBox(width: 4),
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
            // Bawah 140: memberi ruang untuk FAB (56 px) + bar navigasi
            // mengambang, supaya kartu terakhir tidak tertutup tombol.
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------------------------------------------- hero
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppDecorations.hero(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: AppColors.primaryLight,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Siap lari hari ini?',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                height: 1.15,
                                color: AppColors.textMain,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Catat sesimu, lihat progresnya.',
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Blok tanggal: sengaja TANPA garis tepi supaya tidak
                      // terbaca seperti kolom isian — pakai latar ungu muda.
                      Container(
                        width: 52,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${now.day}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                height: 1.1,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _months[now.month - 1],
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ---------------------------- 3 StatCard berdampingan (Modul II)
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Total Sesi',
                        value: '${runBox.length}',
                        unit: 'sesi',
                        icon: Icons.flag_outlined,
                        accent: AppColors.action,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Rata Pace',
                        value: _avgPace(runBox),
                        unit: '/km',
                        icon: Icons.timer_outlined,
                        accent: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // ------------------------ Library latihan (GridView.builder)
                const SectionHeader(title: 'Library Latihan'),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.3,
                  ),
                  itemCount: _library.length,
                  itemBuilder: (_, i) {
                    final item = _library[i];
                    final accent = item['accent'] as Color;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      decoration: AppDecorations.card(radius: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: AppDecorations.iconChip(color: accent),
                            child: Icon(
                              item['icon'] as IconData,
                              color: accent,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              item['name'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textMain,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 26),

                // --------------------- Riwayat (ValueListenableBuilder Modul VI)
                SectionHeader(
                  title: 'Riwayat Lari',
                  actionLabel: runBox.isEmpty ? null : '${runBox.length}',
                ),
                if (runBox.isEmpty)
                  const EmptyState(
                    compact: true,
                    title: 'Belum ada catatan lari',
                    subtitle: 'Tekan tombol + untuk mulai mencatat sesi pertamamu.',
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: runBox.length,
                    itemBuilder: (_, index) {
                      final run = runBox.getAt(index)!;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: AppDecorations.card(radius: 16),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: AppDecorations.iconChip(
                              color: AppColors.primaryLight,
                              radius: 12,
                            ),
                            child: const Icon(
                              Icons.directions_run,
                              color: AppColors.primaryLight,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            run.workoutType,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMain,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              '${run.distanceText}  ·  ${run.paceText}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                                height: 1.3,
                              ),
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.textDim,
                            ),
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
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RunDetailScreen(run: run),
                            ),
                          ),
                          onLongPress: () =>
                              _confirmDelete(context, runBox, index),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
      // FAB bergradien + pendar: satu-satunya tombol paling penting di layar ini,
      // jadi harus paling menonjol. Latar FAB dibuat transparan agar gradien
      // dari Container yang terlihat.
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppDecorations.glowFor(
            AppColors.primary,
            opacity: 0.34,
            blur: 22,
            dy: 10,
          ),
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddRunScreen()),
          ),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
