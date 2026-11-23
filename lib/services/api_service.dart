import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../models/exercise.dart';

/// Sumber data latihan dari internet (Modul V).
///
/// Memakai wger.de — database latihan olahraga open-source, tanpa API key.
/// Semua method `static` supaya bisa dipanggil tanpa membuat instance.
class ApiService {
  static const String _base = 'https://wger.de/api/v2';
  static const Duration _timeout = Duration(seconds: 20);

  /// Batas jumlah item yang ditampilkan supaya respons tidak terlalu berat.
  static const int _maxItems = 20;

  /// Ambil daftar latihan.
  ///
  /// Hanya latihan yang punya gambar yang diambil, karena wger hanya
  /// menyertakan gambar pada ~48% datanya.
  static Future<List<Exercise>> getExercises() async {
    final uri = Uri.parse('$_base/exerciseinfo/').replace(
      queryParameters: const {
        'format': 'json',
        'language': '2',
        'limit': '30',
      },
    );

    try {
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception('Gagal memuat latihan (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format data tidak dikenali');
      }

      final results = decoded['results'];
      if (results is! List) {
        throw Exception('Data latihan kosong');
      }

      final exercises = results
          .whereType<Map<String, dynamic>>()
          // hanya yang punya gambar
          .where((e) {
            final images = e['images'];
            return images is List && images.isNotEmpty;
          })
          .map(Exercise.fromJson)
          .take(_maxItems)
          .toList();

      if (exercises.isEmpty) {
        throw Exception('Tidak ada latihan bergambar dari server');
      }
      return exercises;
    } on Exception catch (e) {
      throw Exception(_humanMessage(e));
    }
  }

  /// Ambil satu latihan berdasarkan id (endpoint berbeda dari daftar).
  static Future<Exercise> getExerciseDetail(int id) async {
    final uri = Uri.parse('$_base/exerciseinfo/$id/').replace(
      queryParameters: const {'format': 'json'},
    );

    try {
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode == 404) {
        throw Exception('Latihan tidak ditemukan');
      }
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat detail (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format data tidak dikenali');
      }
      return Exercise.fromJson(decoded);
    } on Exception catch (e) {
      throw Exception(_humanMessage(e));
    }
  }

  /// Data cadangan dari aset lokal. Dipakai kalau internet mati
  /// supaya demo tidak kosong.
  static Future<List<Exercise>> getFallbackExercises() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/exercises_fallback.json',
      );
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Exercise.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Ubah pesan exception teknis jadi kalimat yang enak dibaca user.
  static String _humanMessage(Exception e) {
    final text = e.toString().replaceFirst('Exception: ', '');
    if (text.contains('TimeoutException') || text.contains('timeout')) {
      return 'Koneksi lambat. Coba lagi.';
    }
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection')) {
      return 'Tidak ada koneksi internet.';
    }
    return text;
  }
}
