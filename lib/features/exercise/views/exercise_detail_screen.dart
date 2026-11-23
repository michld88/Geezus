import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../models/exercise.dart';
import '../../../services/api_service.dart';

/// Detail satu latihan (Modul V).
///
/// Sengaja mengambil ulang data lewat `getExerciseDetail(id)` — endpoint
/// berbeda dari daftar — supaya terbukti bisa fetch by id.
class ExerciseDetailScreen extends StatefulWidget {
  final int exerciseId;

  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  Exercise? _exercise;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getExerciseDetail(widget.exerciseId);
      if (!mounted) return;
      setState(() {
        _exercise = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _showSourceDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sumber data'),
        content: Text(
          'Data latihan diambil dari wger.de\n\n'
          'https://wger.de/api/v2/exerciseinfo/${widget.exerciseId}/',
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Latihan'),
        actions: [
          TextButton(
            onPressed: _showSourceDialog,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryLight,
              textStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Sumber'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      );
    }

    if (_error != null) {
      return EmptyState(
        title: 'Gagal memuat detail',
        subtitle: _error,
        actionLabel: 'Coba Lagi',
        onAction: _fetch,
      );
    }

    final exercise = _exercise;
    if (exercise == null) {
      return const EmptyState(title: 'Latihan tidak ditemukan');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar hero dengan scrim gradien ke latar.
          if (exercise.hasImage)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDecorations.radiusLg),
                child: Stack(
                  children: [
                    Image.network(
                      // Thumbnail 400×400 (±150 KB); gambar penuh bisa 3 MB.
                      exercise.mediumUrl,
                      height: 230,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      cacheWidth: 780,
                      gaplessPlayback: true,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          height: 230,
                          color: AppColors.surface,
                          child: const Center(
                            child: SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 230,
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.fitness_center,
                          size: 56,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.bg.withValues(alpha: 0.55),
                            ],
                            stops: const [0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(label: exercise.category, highlighted: true),
                    ...exercise.muscles.map((m) => _Chip(label: m)),
                    ...exercise.equipment.map((e) => _Chip(label: e)),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Cara Melakukan'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: AppDecorations.card(radius: 16),
                  child: Text(
                    exercise.description,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Kembali'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _Chip({required this.label, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: highlighted
          ? BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(999),
            )
          : AppDecorations.pill(color: AppColors.textMuted),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: highlighted ? Colors.white : AppColors.textMuted,
        ),
      ),
    );
  }
}
