import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../models/exercise.dart';
import '../../../services/api_service.dart';
import 'exercise_detail_screen.dart';

/// Tab "Latihan" — daftar latihan dari wger.de (Modul V).
///
/// Bukti Modul III-B: conditional rendering 4 keadaan
/// (loading / error / kosong / ada data).
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Exercise> _all = const [];
  bool _isLoading = true;
  bool _fromFallback = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _fromFallback = false;
    });

    try {
      final data = await ApiService.getExercises();
      if (!mounted) return;
      setState(() {
        _all = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _all = const [];
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFallback() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final data = await ApiService.getFallbackExercises();
    if (!mounted) return;
    setState(() {
      _all = data;
      _fromFallback = true;
      _isLoading = false;
      _error = data.isEmpty ? 'Data cadangan tidak terbaca' : null;
    });
  }

  List<Exercise> get _filtered {
    if (_query.trim().isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all
        .where((e) =>
            e.name.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Latihan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _fetch,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Cari latihan atau kategori...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          if (_fromFallback)
            Container(
              width: double.infinity,
              color: AppColors.surfaceAlt,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: const Text(
                'Menampilkan data cadangan (offline)',
                style: TextStyle(color: AppColors.warning, fontSize: 12),
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  /// 4 keadaan: loading → error → kosong → ada data.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return EmptyState(
        title: 'Gagal memuat latihan',
        subtitle: _error,
        actionLabel: 'Coba Lagi',
        onAction: _fetch,
      );
    }

    final items = _filtered;

    if (items.isEmpty) {
      return EmptyState(
        title: _query.isEmpty ? 'Belum ada latihan' : 'Tidak ditemukan',
        subtitle: _query.isEmpty
            ? 'Server belum mengirim data.'
            : 'Tidak ada hasil untuk "$_query".',
        actionLabel: _query.isEmpty ? 'Muat Data Cadangan' : null,
        onAction: _query.isEmpty ? _loadFallback : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: items.length,
      itemBuilder: (context, index) => _ExerciseTile(exercise: items[index]),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final Exercise exercise;

  const _ExerciseTile({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 60,
          height: 60,
          child: exercise.hasImage
              ? Image.network(
                  exercise.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: AppColors.surface,
                      child: const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.surface,
                    child: const Icon(Icons.fitness_center,
                        size: 24, color: AppColors.textMuted),
                  ),
                )
              : Container(
                  color: AppColors.surface,
                  child: const Icon(Icons.fitness_center,
                      size: 24, color: AppColors.textMuted),
                ),
        ),
      ),
      title: Text(
        exercise.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textMain,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                exercise.category,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.primary),
              ),
            ),
            if (exercise.muscles.isNotEmpty) ...[
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  exercise.muscles.take(2).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseDetailScreen(exerciseId: exercise.id),
          ),
        );
      },
    );
  }
}
