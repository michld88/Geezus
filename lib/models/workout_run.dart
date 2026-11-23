import 'package:hive/hive.dart';

part 'workout_run.g.dart';

/// Model Hive untuk satu sesi lari.
/// Modul VI: penyimpanan lokal dengan Hive.
@HiveType(typeId: 0)
class WorkoutRun extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final double distanceKm;

  @HiveField(3)
  final int durationSec;

  @HiveField(4)
  final int steps;

  @HiveField(5)
  final String workoutType; // 'Easy Run', 'Interval', dll — String bukan enum supaya adapter sederhana

  WorkoutRun({
    required this.id,
    required this.date,
    required this.distanceKm,
    required this.durationSec,
    required this.steps,
    required this.workoutType,
  });

  /// Detik per km. Mengembalikan 0 kalau jarak 0 (cegah bagi nol).
  double get paceSecPerKm => distanceKm <= 0 ? 0 : durationSec / distanceKm;

  /// Format pace: "5'30\"/km"
  String get paceText {
    if (distanceKm <= 0) return "0'00\"/km";
    final sec = paceSecPerKm.round();
    final m = sec ~/ 60;
    final s = sec % 60;
    return "$m'${s.toString().padLeft(2, '0')}\"/km";
  }

  /// Format jarak: "5.24 km"
  String get distanceText => '${distanceKm.toStringAsFixed(2)} km';
}

/// Nama box Hive untuk riwayat lari. Dipakai di main.dart dan run_screen.
const String kRunsBox = 'runs';
