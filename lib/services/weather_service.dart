import 'dart:convert';

import 'package:http/http.dart' as http;

/// Cuaca saat ini di sekitar lokasi pelari (Open-Meteo, tanpa API key).
///
/// Dipakai sebagai kartu pendukung di tab Nearby. Kalau gagal, kartu
/// disembunyikan — bukan error yang mengganggu.
class WeatherInfo {
  final double temperature;
  final int humidity;
  final double windSpeed;
  final int weatherCode;

  const WeatherInfo({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
  });

  /// Saran singkat berdasarkan suhu & kelembapan.
  String get advice {
    if (temperature >= 32) {
      return 'Panas. Kurangi intensitas dan minum lebih sering.';
    }
    if (temperature >= 28 && humidity >= 75) {
      return 'Gerah. Lari pagi atau sore lebih nyaman.';
    }
    if (humidity >= 85) {
      return 'Lembap. Pemanasan lebih lama supaya tidak kram.';
    }
    if (temperature <= 22) {
      return 'Sejuk. Cocok untuk lari jarak jauh.';
    }
    return 'Kondisi nyaman untuk lari.';
  }

  /// Deskripsi kode cuaca WMO (disederhanakan).
  String get conditionLabel {
    const map = <int, String>{
      0: 'Cerah',
      1: 'Cerah berawan',
      2: 'Berawan',
      3: 'Mendung',
      45: 'Berkabut',
      48: 'Berkabut',
      51: 'Gerimis',
      53: 'Gerimis',
      55: 'Gerimis lebat',
      61: 'Hujan ringan',
      63: 'Hujan',
      65: 'Hujan lebat',
      80: 'Hujan lokal',
      81: 'Hujan lokal',
      82: 'Hujan lebat',
      95: 'Badai petir',
    };
    return map[weatherCode] ?? 'Tidak diketahui';
  }
}

class WeatherService {
  static const Duration _timeout = Duration(seconds: 12);

  /// Ambil cuaca terkini. Mengembalikan `null` kalau gagal.
  static Future<WeatherInfo?> getCurrent(double lat, double lng) async {
    final uri = Uri.parse('https://api.open-meteo.com/v1/forecast').replace(
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
        'timezone': 'Asia/Jakarta',
      },
    );

    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final current = decoded['current'];
      if (current is! Map<String, dynamic>) return null;

      return WeatherInfo(
        temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
        humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
        windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
        weatherCode: (current['weather_code'] as num?)?.toInt() ?? -1,
      );
    } catch (_) {
      return null;
    }
  }
}
