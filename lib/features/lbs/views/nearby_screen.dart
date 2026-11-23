import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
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
        _snack('Izin lokasi ditolak. Aktifkan dari Setelan.', isError: true);
        return;
      }

      final position = await LocationService.getCurrentPosition();
      if (!mounted) return;

      final entries =
          dummyLocations
              .map(
                (loc) => _NearbyEntry(
                  location: loc,
                  distanceMeters: LocationService.distanceInMeters(
                    position.latitude,
                    position.longitude,
                    loc.lat,
                    loc.lng,
                  ),
                ),
              )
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
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 5))),
    );
    if (time == null || !mounted) return;

    setState(() {
      _chosenTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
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
        backgroundColor: isError ? AppColors.dangerDeep : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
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
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------------------------------- panel lokasi
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppDecorations.hero(radius: AppDecorations.radiusLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: AppDecorations.iconChip(
                          color: AppColors.action,
                        ),
                        child: const Icon(
                          Icons.explore_outlined,
                          size: 18,
                          color: AppColors.action,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Latihan di sekitar kamu',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.textMain,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Geezus mengurutkan titik latihan dari yang paling dekat, '
                    'dan menandai yang berjarak di bawah 150 m.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Cek Lokasi Saya',
                    icon: Icons.my_location,
                    isLoading: _isLoadingLocation,
                    onPressed: _checkLocation,
                  ),
                ],
              ),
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
              actionLabel: _entries.isEmpty ? null : 'Perbarui',
              onAction: _entries.isEmpty ? null : _checkLocation,
            ),
            if (_entries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: AppDecorations.card(
                  radius: AppDecorations.radiusMd,
                ),
                child: const Text(
                  'Tekan "Cek Lokasi Saya" untuk melihat jarak ke setiap '
                  'titik latihan.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              )
            else
              ..._entries.map(_buildEntryTile),
            const SizedBox(height: 26),

            // --------------------------------------------------- pengingat
            const SectionHeader(title: 'Pengingat Latihan'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppDecorations.card(radius: AppDecorations.radiusLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<LocationData>(
                    initialValue: _selectedLocation,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi tujuan',
                      prefixIcon: Icon(Icons.place_outlined, size: 19),
                      prefixIconConstraints: BoxConstraints(
                        minWidth: 46,
                        minHeight: 0,
                      ),
                    ),
                    dropdownColor: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusSm,
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.textDim,
                    ),
                    items: dummyLocations
                        .map(
                          (loc) => DropdownMenuItem(
                            value: loc,
                            child: Text(
                              loc.name,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedLocation = val),
                  ),
                  const SizedBox(height: 12),

                  // Kartu pemilih waktu — lebih jelas daripada TextButton.
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _pickDateTime,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event_outlined,
                              size: 18,
                              color: AppColors.primaryLight,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _chosenTime == null
                                    ? 'Pilih tanggal & jam'
                                    : _formatDateTime(_chosenTime!),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: _chosenTime == null
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  color: _chosenTime == null
                                      ? AppColors.textMuted
                                      : AppColors.textMain,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: AppColors.textDim,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Set Reminder',
                    icon: Icons.alarm_add,
                    isLoading: _isScheduling,
                    onPressed: _scheduleReminder,
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'Kirim Notifikasi Sekarang',
                    icon: Icons.notifications_active_outlined,
                    outlined: true,
                    onPressed: _sendInstantNotification,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryTile(_NearbyEntry entry) {
    final close = entry.isVeryClose;
    final accent = close ? AppColors.action : AppColors.primaryLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: close
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.action.withValues(alpha: 0.16),
                  AppColors.surface,
                ],
              )
            : null,
        color: close ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: close
              ? AppColors.action.withValues(alpha: 0.45)
              : AppColors.border,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: AppDecorations.iconChip(color: accent, radius: 11),
          child: Icon(
            close ? Icons.check_circle_outline : Icons.place_outlined,
            color: accent,
            size: 19,
          ),
        ),
        title: Text(
          entry.location.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textMain,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            '${entry.location.type} · '
            '${LocationService.formatDistance(entry.distanceMeters)}',
            style: TextStyle(
              fontSize: 11,
              color: close ? AppColors.action : AppColors.textDim,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        trailing: close
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: AppDecorations.pill(color: AppColors.action),
                child: const Text(
                  'DEKAT',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 0.6,
                    color: AppColors.action,
                    fontWeight: FontWeight.w800,
                  ),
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
      decoration: AppDecorations.card(radius: 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: AppDecorations.iconChip(color: AppColors.primaryLight),
            child: const Icon(
              Icons.gps_fixed,
              size: 17,
              color: AppColors.primaryLight,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'POSISI SEKARANG',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.textDim,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${position.latitude.toStringAsFixed(5)}, '
                  '${position.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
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
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: AppDecorations.iconChip(color: AppColors.warning),
                child: const Icon(
                  Icons.wb_sunny_outlined,
                  size: 18,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${weather.temperature.toStringAsFixed(0)}°',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                  height: 1.0,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  weather.conditionLabel,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniStat(
                icon: Icons.water_drop_outlined,
                label: '${weather.humidity}%',
              ),
              const SizedBox(width: 8),
              _MiniStat(
                icon: Icons.air,
                label: '${weather.windSpeed.toStringAsFixed(0)} km/j',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: AppDecorations.pill(color: AppColors.action),
            child: Text(
              weather.advice,
              style: const TextStyle(
                color: AppColors.action,
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textDim),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
