import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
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
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ValueListenableBuilder<Box<WorkoutRun>>(
        valueListenable: box.listenable(),
        builder: (context, runBox, _) {
          final totalKm = runBox.values.fold<double>(
            0,
            (sum, run) => sum + run.distanceKm,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ---------------------- Avatar + badge kamera (Stack/Positioned)
                Stack(
                  children: [
                    // Cincin gradien di belakang avatar.
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.bg,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: AppColors.surfaceAlt,
                          child: Text(
                            widget.user.username.isNotEmpty
                                ? widget.user.username[0].toUpperCase()
                                : 'G',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Fitur ganti foto segera hadir'),
                            ),
                          );
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.bg, width: 2.5),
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
                const SizedBox(height: 14),

                Text(
                  widget.user.name.isEmpty
                      ? widget.user.username
                      : widget.user.name,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '@${widget.user.username}',
                  style: const TextStyle(
                    color: AppColors.textDim,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),

                // Ringkasan total
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: AppDecorations.card(radius: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: AppDecorations.iconChip(
                          color: AppColors.primaryLight,
                        ),
                        child: const Icon(
                          Icons.insights,
                          size: 18,
                          color: AppColors.primaryLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Total jarak tercatat',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        '${totalKm.toStringAsFixed(2)} $_unit',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppColors.textMain,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // ------------------- Statistik 7 hari (Modul II GridView)
                const SectionHeader(title: 'Statistik 7 Hari Terakhir'),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  children: List<Widget>.generate(7, (i) {
                    final day = monday.add(Duration(days: i));
                    final dist = _distanceOnDay(runBox, day);
                    final isToday =
                        day.year == today.year &&
                        day.month == today.month &&
                        day.day == today.day;

                    return Container(
                      decoration: BoxDecoration(
                        gradient: isToday ? AppColors.activeGradient : null,
                        color: isToday ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isToday
                              ? AppColors.primaryLight.withValues(alpha: 0.5)
                              : AppColors.border,
                        ),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayNames[i],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                              color: isToday ? Colors.white : AppColors.textDim,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            dist > 0 ? dist.toStringAsFixed(1) : '–',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: isToday
                                  ? Colors.white
                                  : AppColors.textMain,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 26),

                // --------------------------------- Pengaturan satuan jarak
                const SectionHeader(title: 'Pengaturan'),
                Container(
                  decoration: AppDecorations.card(radius: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: AppDecorations.iconChip(
                          color: AppColors.info,
                        ),
                        child: const Icon(
                          Icons.straighten,
                          size: 18,
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Satuan Jarak',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMain,
                          ),
                        ),
                      ),
                      DropdownButton<String>(
                        value: _unit,
                        dropdownColor: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(
                          AppDecorations.radiusSm,
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: AppColors.textDim,
                        ),
                        style: const TextStyle(
                          color: AppColors.textMain,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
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
                const SizedBox(height: 26),

                // ----------------- Tombol keluar (Modul IV pushAndRemoveUntil)
                AppButton(
                  label: 'Keluar',
                  color: AppColors.danger,
                  icon: Icons.logout,
                  outlined: true,
                  onPressed: _logout,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
