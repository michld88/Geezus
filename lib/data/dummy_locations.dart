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
    lat:  -7.762102,
    lng: 110.408691,
    note: 'Track tartan 400 m, 6 lintasan',
  ),
  LocationData(
    name: 'Jogging Track Babarsari',
    type: 'Track',
    lat: -7.780655,
    lng: 110.414463,
    note: 'Jalur lari sepanjang jalan Babarsari',
  ),
  LocationData(
    name: 'Stadion Maguwoharjo',
    type: 'Stadion',
    lat: -7.750626,
    lng: 110.418225,
    note: 'Stadion besar, area keliling luas',
  ),
  LocationData(
    name: 'Embung Tambakboyo',
    type: 'Embung',
    lat: -7.754961,
    lng: 110.414105,
    note: 'Jalur jogging mengelilingi embung',
  ),
  LocationData(
    name: 'Lapangan Denggung',
    type: 'Lapangan',
    lat: -7.719607,
    lng: 110.358786,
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
    lat: -7.776396,
    lng: 110.383829,
    note: 'Track atletik kampus UNY',
  ),
  LocationData(
    name: 'Lapangan Pancasila UGM',
    type: 'Lapangan',
    lat: -7.77627,
    lng: 110.384034,
    note: 'Lapangan rumput, ramai sore hari',
  ),

  // ----------------------------------------------------------------- Kota
  LocationData(
    name: 'Stadion Mandala Krida',
    type: 'Stadion',
    lat: -7.801588,
    lng: 110.393244,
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
    lat: -7.79919,
    lng: 110.374281,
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
    lat: -7.811833,
    lng: 110.363181,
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
