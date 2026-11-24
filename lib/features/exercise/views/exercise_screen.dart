import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/remote_image.dart';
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
      _prefetchThumbnails(data);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _all = const [];
        _isLoading = false;
      });
    }
  }

  /// Ambil thumbnail lebih dulu di latar belakang supaya saat user menggulir,
  /// gambarnya sudah siap di ImageCache — tidak muncul skeleton satu per satu.
  ///
  /// Dibatasi 2 permintaan sekaligus supaya wger.de tidak dibanjiri 20 request
  /// berbarengan (server menolak/melambat kalau koneksi terlalu banyak).
  Future<void> _prefetchThumbnails(List<Exercise> data) async {
    final urls = data
        .map((e) => e.thumbnailUrl)
        .where((u) => u.isNotEmpty)
        .toList();

    for (var i = 0; i < urls.length; i += 2) {
      if (!mounted) return;
      final batch = urls.skip(i).take(2);
      await Future.wait(
        batch.map(
          (url) => precacheImage(
            ResizeImage(NetworkImage(url), width: 116),
            context,
            onError: (_, _) {}, // gagal satu gambar tidak boleh memutus sisanya
          ),
        ),
      );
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
    _prefetchThumbnails(data);
  }

  List<Exercise> get _filtered {
    if (_query.trim().isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q),
        )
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
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ---------------------------------------------------- kolom pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textMain,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: AppColors.primaryLight,
              cursorWidth: 1.6,
              decoration: InputDecoration(
                hintText: 'Cari latihan atau kategori…',
                hintStyle: const TextStyle(
                  color: AppColors.textDim,
                  fontSize: 13.5,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 19,
                  color: AppColors.textDim,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 17),
                        color: AppColors.textDim,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.borderStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primaryLight,
                    width: 1.6,
                  ),
                ),
              ),
            ),
          ),

          // --------------------------------- banner mode offline (Modul V)
          if (_fromFallback)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: AppDecorations.pill(color: AppColors.warning),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 16,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Menampilkan data cadangan (offline)',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            '${items.length} LATIHAN',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.textDim,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            itemCount: items.length,
            itemBuilder: (context, index) =>
                _ExerciseTile(exercise: items[index]),
          ),
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final Exercise exercise;

  const _ExerciseTile({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppDecorations.card(radius: AppDecorations.radiusMd),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDecorations.radiusMd),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 58,
            height: 58,
            child: exercise.hasImage
                ? RemoteImage(
                    // Thumbnail 200×200 (±25 KB), BUKAN gambar penuh yang bisa 3 MB.
                    url: exercise.thumbnailUrl,
                    width: 58,
                    height: 58,
                    // Dekode di ukuran tampil (58 dp × 2 untuk layar retina).
                    cacheWidth: 116,
                    fallbackIcon: Icons.fitness_center,
                    fallbackColor: AppColors.primaryLight,
                  )
                // Sebagian latihan di wger.de memang tidak punya foto. Placeholder
                // berhuruf ini menandakan "tidak ada foto", bukan "gagal dimuat".
                : _NoPhotoBadge(name: exercise.name),
          ),
        ),
        title: Text(
          exercise.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textMain,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
            letterSpacing: -0.1,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: AppDecorations.pill(),
                child: Text(
                  exercise.category,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
              if (exercise.muscles.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    exercise.muscles.take(2).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textDim,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textDim,
          size: 20,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExerciseDetailScreen(exerciseId: exercise.id),
            ),
          );
        },
      ),
    );
  }
}

/// Placeholder untuk latihan yang tidak punya foto di wger.de.
///
/// Bedanya dengan [RemoteImage] yang gagal dimuat: tidak ada tombol "Coba lagi",
/// karena memang tidak ada yang bisa dimuat.
class _NoPhotoBadge extends StatelessWidget {
  final String name;

  const _NoPhotoBadge({required this.name});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigh, AppColors.surfaceAlt],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.textDim,
        ),
      ),
    );
  }
}
