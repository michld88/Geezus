import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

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
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: _items
            .map(
              (item) => ListTile(
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, size: 19, color: AppColors.primary),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            )
            .toList(),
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
