/// Model satu latihan dari wger.de
///
/// Bentuk JSON asli wger punya beberapa jebakan yang ditangani di [fromJson]:
///  - nama TIDAK ada di root, harus diambil dari `translations` dengan language == 2
///  - `description` masih berisi HTML
///  - `images` sering kosong
///  - otot punya `name_en` dan `name` (nama lokal Jerman), `name_en` diutamakan
class Exercise {
  final int id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final List<String> muscles;
  final List<String> equipment;
  final bool hasImage;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.muscles,
    required this.equipment,
    required this.hasImage,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final translations = (json['translations'] as List?) ?? const [];

    // Ambil terjemahan Inggris (language == 2) lebih dulu.
    Map<String, dynamic>? english;
    for (final t in translations) {
      if (t is Map<String, dynamic> && t['language'] == 2) {
        english = t;
        break;
      }
    }
    final picked =
        english ??
        (translations.isNotEmpty && translations.first is Map<String, dynamic>
            ? translations.first as Map<String, dynamic>
            : null);

    final rawName = (picked?['name'] as String?)?.trim() ?? '';
    final name = rawName.isEmpty ? 'Tanpa Nama' : rawName;

    // Bersihkan tag HTML dari deskripsi.
    final rawDescription = (picked?['description'] as String?) ?? '';
    final cleaned = rawDescription
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final categoryMap = json['category'];
    final category = categoryMap is Map<String, dynamic>
        ? (categoryMap['name'] as String? ?? 'Umum')
        : 'Umum';

    final images = (json['images'] as List?) ?? const [];
    final imageUrl = images.isNotEmpty && images.first is Map<String, dynamic>
        ? ((images.first as Map<String, dynamic>)['image'] as String? ?? '')
        : '';

    final muscles = _stringList(json['muscles'], preferNameEn: true);
    final equipment = _stringList(json['equipment'], preferNameEn: false);

    return Exercise(
      id: json['id'] as int? ?? 0,
      name: name,
      description: cleaned.isEmpty ? 'Tidak ada deskripsi.' : cleaned,
      category: category,
      imageUrl: imageUrl,
      muscles: muscles,
      equipment: equipment,
      hasImage: imageUrl.isNotEmpty,
    );
  }

  /// Ubah list of map jadi list of string, buang yang kosong.
  /// wger mengirim `name_en` (Inggris) dan `name` (lokal) untuk otot.
  static List<String> _stringList(dynamic raw, {required bool preferNameEn}) {
    if (raw is! List) return const [];
    final result = <String>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final value = preferNameEn
          ? (item['name_en'] ?? item['name'])
          : (item['name'] ?? item['name_en']);
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) result.add(text);
    }
    return result;
  }
}
