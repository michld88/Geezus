/// Titik latihan contoh di sekitar Yogyakarta (Modul VII — LBS).
///
/// Data statis supaya demo jarak/urutkan/highlight tidak bergantung internet.
/// Koordinat adalah perkiraan dari peta publik — cukup akurat untuk mengukur
/// jarak antar-titik di dalam kota, bukan untuk navigasi presisi.
class LocationData {
  final String name;

  /// Jenis tempat: Track, Stadion, Taman, Lapangan, GOR, Embung.
  final String type;

  final double lat;
  final double lng;

  /// Keterangan singkat yang ditampilkan di kartu lokasi terpilih.
  final String note;

  const LocationData({
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    this.note = '',
  });
}

const List<LocationData> dummyLocations = <LocationData>[
  // ---------------------------------------------------------------- Sleman
  LocationData(
    name: 'Track Lari UPN',
    type: 'Track',
    lat: -7.7619,
    lng: 110.4113,
    note: 'Track tartan 400 m, 6 lintasan',
  ),
  LocationData(
    name: 'Jogging Track Babarsari',
    type: 'Track',
    lat: -7.7594,
    lng: 110.4106,
    note: 'Jalur lari sepanjang jalan Babarsari',
  ),
  LocationData(
    name: 'Stadion Maguwoharjo',
    type: 'Stadion',
    lat: -7.7009,
    lng: 110.4093,
    note: 'Stadion besar, area keliling luas',
  ),
  LocationData(
    name: 'Embung Tambakboyo',
    type: 'Embung',
    lat: -7.7089,
    lng: 110.3565,
    note: 'Jalur jogging mengelilingi embung',
  ),
  LocationData(
    name: 'Lapangan Denggung',
    type: 'Lapangan',
    lat: -7.7061,
    lng: 110.3612,
    note: 'Lapangan terbuka milik Pemkab Sleman',
  ),
  LocationData(
    name: 'Taman Sinduadi',
    type: 'Taman',
    lat: -7.7531,
    lng: 110.3663,
    note: 'Jalur taman dan jalan kampung',
  ),
  LocationData(
    name: 'GOR UNY',
    type: 'GOR',
    lat: -7.7712,
    lng: 110.3868,
    note: 'Track atletik kampus UNY',
  ),
  LocationData(
    name: 'Lapangan Pancasila UGM',
    type: 'Lapangan',
    lat: -7.7710,
    lng: 110.3790,
    note: 'Lapangan rumput, ramai sore hari',
  ),

  // ----------------------------------------------------------------- Kota
  LocationData(
    name: 'Stadion Mandala Krida',
    type: 'Stadion',
    lat: -7.7987,
    lng: 110.3778,
    note: 'Stadion utama kota, keliling lintasan',
  ),
  LocationData(
    name: 'GOR Among Rogo',
    type: 'GOR',
    lat: -7.7831,
    lng: 110.3865,
    note: 'GOR dengan lapangan outdoor',
  ),
  LocationData(
    name: 'Stadion Kridosono',
    type: 'Stadion',
    lat: -7.7871,
    lng: 110.3696,
    note: 'Lapangan kota dekat Tugu',
  ),
  LocationData(
    name: 'Taman Pelangi',
    type: 'Taman',
    lat: -7.8009,
    lng: 110.3722,
    note: 'Jalur taman, ±1 km keliling',
  ),
  LocationData(
    name: 'Alun-Alun Kidul',
    type: 'Taman',
    lat: -7.8109,
    lng: 110.3646,
    note: 'Area plaza, cocok sore/malam',
  ),

  // ----------------------------------------------------------------- Bantul
  LocationData(
    name: 'Stadion Sultan Agung',
    type: 'Stadion',
    lat: -7.8877,
    lng: 110.3307,
    note: 'Lapangan Bantul, lintasan rumput',
  ),
];

/// Batas jarak untuk dianggap "sangat dekat" (meter).
const double kNearbyThresholdMeters = 150;
