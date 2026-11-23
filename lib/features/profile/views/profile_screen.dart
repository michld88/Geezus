import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/workout_run.dart';
import '../../../models/user.dart';
import '../../../services/prefs_service.dart';
import '../../../services/auth_service.dart';
import '../../auth/views/login_screen.dart';

/// Layar profil. Modul II: Stack + GridView. Modul IV: pushAndRemoveUntil.
/// Modul VI: dropdown unit jarak yang persistent.
class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _unit = 'km';

  @override
  void initState() {
    super.initState();
    _loadUnit();
  }

  Future<void> _loadUnit() async {
    final unit = await PrefsService.getDistanceUnit();
    if (mounted) setState(() => _unit = unit);
  }

  /// Hitung total jarak lari pada hari tertentu dari Hive box
  double _distanceOnDay(Box<WorkoutRun> box, DateTime day) {
    double total = 0;
    for (final run in box.values) {
      if (run.date.year == day.year &&
          run.date.month == day.month &&
          run.date.day == day.day) {
        total += run.distanceKm;
      }
    }
    return total;
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<WorkoutRun>(kRunsBox);

    // 7 hari dimulai dari Senin minggu ini
    final today   = DateTime.now();
    final monday  = today.subtract(Duration(days: today.weekday - 1));
    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ValueListenableBuilder<Box<WorkoutRun>>(
        valueListenable: box.listenable(),
        builder: (context, runBox, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),

                // Avatar + badge kamera — Modul II-8 Stack + Positioned
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.surfaceAlt,
                      child: Text(
                        widget.user.username.isNotEmpty
                            ? widget.user.username[0].toUpperCase()
                            : 'G',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Fitur ganti foto segera hadir'),
                            ),
                          );
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.bg, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Text(
                  widget.user.name.isEmpty ? widget.user.username : widget.user.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
                ),
                Text(
                  '@${widget.user.username}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                const SizedBox(height: 24),

                // Statistik 7 hari — Modul II GridView
                const SectionHeader(title: 'Statistik 7 Hari Terakhir'),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: 7,
                  itemBuilder: (_, i) {
                    final day  = monday.add(Duration(days: i));
                    final dist = _distanceOnDay(runBox, day);
                    final isToday = day.year == today.year &&
                        day.month == today.month &&
                        day.day == today.day;

                    return Container(
                      decoration: BoxDecoration(
                        color: isToday ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayNames[i],
                            style: TextStyle(
                              fontSize: 11,
                              color: isToday ? Colors.white : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dist > 0 ? dist.toStringAsFixed(1) : '-',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isToday ? Colors.white : AppColors.textMain,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Pengaturan satuan jarak
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.straighten, color: AppColors.textMuted),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Satuan Jarak',
                            style: TextStyle(color: AppColors.textMain),
                          ),
                        ),
                        DropdownButton<String>(
                          value: _unit,
                          dropdownColor: AppColors.surface,
                          style: const TextStyle(color: AppColors.textMain),
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 'km', child: Text('km')),
                            DropdownMenuItem(value: 'mi', child: Text('mi')),
                          ],
                          // Wajib benar-benar simpan + setState
                          onChanged: (val) async {
                            if (val == null) return;
                            await PrefsService.setDistanceUnit(val);
                            setState(() => _unit = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol keluar — Modul IV pushAndRemoveUntil
                AppButton(
                  label: 'Keluar',
                  color: AppColors.danger,
                  onPressed: _logout,
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
