import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/dummy_locations.dart';
import '../../../services/location_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/weather_service.dart';

/// Satu baris hasil: lokasi + jarak dari posisi user.
class _NearbyEntry {
  final LocationData location;
  final double distanceMeters;

  const _NearbyEntry({required this.location, required this.distanceMeters});

  bool get isVeryClose => distanceMeters < kNearbyThresholdMeters;
}

/// Tab "Nearby" — GPS + pengingat (Modul VII).
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  Position? _position;
  List<_NearbyEntry> _entries = const [];
  LocationData? _selectedLocation;
  DateTime? _chosenTime;
  WeatherInfo? _weather;

  bool _isLoadingLocation = false;
  bool _isScheduling = false;

  // ---------------------------------------------------------------- lokasi

  Future<void> _checkLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      final serviceEnabled = await LocationService.isServiceEnabled();
      if (!serviceEnabled) {
        _snack('GPS tidak aktif. Nyalakan lokasi dulu.', isError: true);
        return;
      }

      final granted = await LocationService.ensurePermission();
      if (!granted) {
        _snack('Izin lokasi ditolak. Aktifkan dari Setelan.',
            isError: true);
        return;
      }

      final position = await LocationService.getCurrentPosition();
      if (!mounted) return;

      final entries = dummyLocations
          .map((loc) => _NearbyEntry(
                location: loc,
                distanceMeters: LocationService.distanceInMeters(
                  position.latitude,
                  position.longitude,
                  loc.lat,
                  loc.lng,
                ),
              ))
          .toList()
        ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

      setState(() {
        _position = position;
        _entries = entries;
        _selectedLocation ??= entries.first.location;
      });

      // Cuaca bersifat pelengkap — kalau gagal, kartu tidak ditampilkan.
      final weather = await WeatherService.getCurrent(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      setState(() => _weather = weather);
    } catch (e) {
      if (!mounted) return;
      _snack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  // ------------------------------------------------------------ notifikasi

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        now.add(const Duration(minutes: 5)),
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _chosenTime =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _scheduleReminder() async {
    if (_selectedLocation == null) {
      _snack('Pilih lokasi dulu.', isError: true);
      return;
    }
    if (_chosenTime == null) {
      _snack('Pilih tanggal dan jam dulu.', isError: true);
      return;
    }
    if (_chosenTime!.isBefore(DateTime.now())) {
      _snack('Waktu yang dipilih sudah lewat.', isError: true);
      return;
    }

    setState(() => _isScheduling = true);
    try {
      await NotificationService().scheduleNotification(
        id: _selectedLocation.hashCode,
        title: 'Waktunya latihan!',
        body: 'Jadwal lari di ${_selectedLocation!.name}',
        scheduledTime: _chosenTime!,
      );
      _snack('Pengingat diset untuk ${_formatDateTime(_chosenTime!)}');
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isScheduling = false);
    }
  }

  Future<void> _sendInstantNotification() async {
    try {
      await NotificationService().showInstantNotification(
        title: 'Geezus',
        body: _selectedLocation == null
            ? 'Siap berangkat lari?'
            : 'Lokasi dipilih: ${_selectedLocation!.name}',
      );
      _snack('Notifikasi dikirim.');
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  // ---------------------------------------------------------------- helper

  void _snack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : null,
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $hh:$mm';
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppButton(
              label: 'Cek Lokasi Saya',
              icon: Icons.my_location,
              isLoading: _isLoadingLocation,
              onPressed: _checkLocation,
            ),
            if (_position != null) ...[
              const SizedBox(height: 12),
              _PositionCard(position: _position!),
            ],
            if (_weather != null) ...[
              const SizedBox(height: 12),
              _WeatherCard(weather: _weather!),
            ],
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Lokasi Terdekat',
              actionLabel: _entries.isEmpty ? null : 'Urutkan ulang',
              onAction: _entries.isEmpty ? null : _checkLocation,
            ),
            if (_entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Tekan "Cek Lokasi Saya" untuk melihat jarak ke setiap '
                  'titik latihan.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              )
            else
              ..._entries.map(_buildEntryTile),
            const SizedBox(height: 24),
            const Divider(color: AppColors.surface),
            const SizedBox(height: 16),
            const Text(
              'Pengingat Latihan',
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<LocationData>(
              initialValue: _selectedLocation,
              decoration: const InputDecoration(labelText: 'Lokasi tujuan'),
              items: dummyLocations
                  .map((loc) => DropdownMenuItem(
                        value: loc,
                        child: Text(loc.name, style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedLocation = val),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event, size: 18, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: _pickDateTime,
                    child: Text(
                      _chosenTime == null
                          ? 'Pilih tanggal & jam'
                          : _formatDateTime(_chosenTime!),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Set Reminder',
              icon: Icons.alarm_add,
              isLoading: _isScheduling,
              onPressed: _scheduleReminder,
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Kirim Notifikasi Sekarang',
              icon: Icons.notifications_active,
              outlined: true,
              onPressed: _sendInstantNotification,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryTile(_NearbyEntry entry) {
    final close = entry.isVeryClose;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: close
            ? Border.all(color: AppColors.action, width: 1.5)
            : null,
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          close ? Icons.check_circle : Icons.place_outlined,
          color: close ? AppColors.action : AppColors.textMuted,
          size: 22,
        ),
        title: Text(
          entry.location.name,
          style: const TextStyle(
            color: AppColors.textMain,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${entry.location.type} · ${LocationService.formatDistance(entry.distanceMeters)}',
          style: TextStyle(
            fontSize: 11,
            color: close ? AppColors.action : AppColors.textMuted,
          ),
        ),
        trailing: close
            ? const Text(
                'DEKAT',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.action,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
        onTap: () => setState(() => _selectedLocation = entry.location),
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final Position position;

  const _PositionCard({required this.position});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.gps_fixed, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Lat ${position.latitude.toStringAsFixed(5)} · '
              'Lng ${position.longitude.toStringAsFixed(5)}',
              style: const TextStyle(
                color: AppColors.textMain,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final WeatherInfo weather;

  const _WeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny_outlined,
                  size: 18, color: AppColors.warning),
              const SizedBox(width: 8),
              Text(
                '${weather.temperature.toStringAsFixed(0)}°C · '
                '${weather.conditionLabel}',
                style: const TextStyle(
                  color: AppColors.textMain,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Lembap ${weather.humidity}% · Angin '
            '${weather.windSpeed.toStringAsFixed(0)} km/j',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Text(
            weather.advice,
            style: const TextStyle(
              color: AppColors.action,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
