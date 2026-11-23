import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';

/// Panduan singkat sebelum lari.
///
/// Sengaja memakai `ListView` biasa (bukan `.builder`) — ini satu-satunya
/// tempat di aplikasi yang memakai ListView statis, sesuai Modul II-18.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const List<_GuideItem> _items = [
    _GuideItem(
      icon: Icons.self_improvement,
      title: 'Pemanasan 5–10 menit',
      subtitle: 'Jalan cepat lalu lunges ringan sebelum mulai berlari.',
    ),
    _GuideItem(
      icon: Icons.water_drop_outlined,
      title: 'Hidrasi sebelum dan sesudah',
      subtitle: 'Minum 300–500 ml sebelum lari, jangan tunggu haus.',
    ),
    _GuideItem(
      icon: Icons.directions_run,
      title: 'Sepatu yang tepat',
      subtitle: 'Ganti sepatu setiap 500–700 km agar bantalan tetap aman.',
    ),
    _GuideItem(
      icon: Icons.speed,
      title: 'Atur pace realistis',
      subtitle: 'Mulai lebih lambat dari target, naikkan di pertengahan.',
    ),
    _GuideItem(
      icon: Icons.bedtime_outlined,
      title: 'Tidur cukup',
      subtitle: '6–8 jam tidur mempercepat pemulihan otot setelah lari.',
    ),
    _GuideItem(
      icon: Icons.restaurant_outlined,
      title: 'Nutrisi pasca lari',
      subtitle: 'Karbohidrat + protein dalam 30–60 menit setelah selesai.',
    ),
    _GuideItem(
      icon: Icons.calendar_month,
      title: 'Konsistensi lebih penting',
      subtitle: '3 kali seminggu rutin lebih baik daripada 1 kali jarak jauh.',
    ),
    _GuideItem(
      icon: Icons.healing_outlined,
      title: 'Kenali tanda cedera',
      subtitle: 'Nyeri tajam atau bengkak? Berhenti dan istirahat.',
    ),
    _GuideItem(
      icon: Icons.thermostat_outlined,
      title: 'Perhatikan cuaca',
      subtitle: 'Tetap lari saat gerah? Turunkan intensitas dan volume.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        children: [
          // Header ringkas di atas daftar.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.hero(),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: AppDecorations.iconChip(
                    color: AppColors.primaryLight,
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    size: 18,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    '9 kebiasaan kecil yang bikin lari lebih aman dan '
                    'lebih konsisten.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: AppDecorations.card(radius: 16),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: AppDecorations.iconChip(
                    color: AppColors.primaryLight,
                  ),
                  child: Icon(
                    item.icon,
                    size: 19,
                    color: AppColors.primaryLight,
                  ),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideItem {
  final IconData icon;
  final String title;
  final String subtitle;

  const _GuideItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
