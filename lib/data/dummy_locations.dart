/// Titik latihan contoh di sekitar Yogyakarta (Modul VII — LBS).
///
/// Data statis supaya demo jarak/urutkan/highlight tidak bergantung internet.
class LocationData {
  final String name;
  final String type;
  final double lat;
  final double lng;

  const LocationData({
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
  });
}

/// Track Lari UPN sengaja diletakkan sangat dekat dengan kampus
/// supaya fitur "highlight < 150 m" mudah didemokan.
const List<LocationData> dummyLocations = <LocationData>[
  LocationData(
    name: 'Track Lari UPN',
    type: 'Track',
    lat: -7.7619,
    lng: 110.4113,
  ),
  LocationData(
    name: 'GOR Among Rogo',
    type: 'Gym',
    lat: -7.7831,
    lng: 110.3865,
  ),
  LocationData(
    name: 'Taman Sinduadi',
    type: 'Taman',
    lat: -7.7531,
    lng: 110.3663,
  ),
  LocationData(
    name: 'Stadion Mandala Krida',
    type: 'Track',
    lat: -7.7987,
    lng: 110.3778,
  ),
  LocationData(
    name: 'Alun-Alun Kidul',
    type: 'Taman',
    lat: -7.8109,
    lng: 110.3646,
  ),
];

/// Batas jarak untuk dianggap "sangat dekat" (meter).
const double kNearbyThresholdMeters = 150;
