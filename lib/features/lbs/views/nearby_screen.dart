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

/// Satu baris hasil: lokasi latihan + jarak dari posisi user.
/// [distanceMeters] null = GPS belum diukur (daftar tetap tampil).
class _NearbyEntry {
  final LocationData location;
  final double? distanceMeters;

  const _NearbyEntry({required this.location, this.distanceMeters});

  bool get isMeasured => distanceMeters != null;

  bool get isVeryClose =>
      distanceMeters != null && distanceMeters! < kNearbyThresholdMeters;

  /// Perkiraan waktu tempuh jalan kaki (≈4,8 km/jam).
  String? get walkingEstimate {
    final d = distanceMeters;
    if (d == null) return null;
    if (d < 80) return '< 1 mnt jalan kaki';
    final minutes = (d / 80).ceil();
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return '± $h j $m mnt jalan kaki';
    }
    return '± $minutes mnt jalan kaki';
  }
}

/// Tab "Nearby" — GPS, ukur jarak ke titik lari, dan pengingat (Modul VII).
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

  @override
  void initState() {
    super.initState();
    // Daftar langsung tampil walau GPS belum diukur — jaraknya saja yang kosong.
    _entries = _buildEntries(null);
    _selectedLocation = dummyLocations.first;
    _autoMeasure();
  }

  /// Ukur jarak begitu tab dibuka, tapi hanya kalau izin lokasi sudah ada.
  ///
  /// Sengaja tidak memunculkan dialog izin di sini — user yang memutuskan lewat
  /// tombol "Cek Lokasi Saya" saat pertama kali.
  Future<void> _autoMeasure() async {
    if (!await LocationService.isPermissionGranted()) return;
    if (!await LocationService.isServiceEnabled()) return;
    if (!mounted) return;
    await _checkLocation();
  }

  // ---------------------------------------------------------------- lokasi

  /// Susun ulang daftar. Kalau [pos] ada, hitung jarak dan urutkan terdekat.
  List<_NearbyEntry> _buildEntries(Position? pos) {
    final list = dummyLocations
        .map(
          (loc) => _NearbyEntry(
            location: loc,
            distanceMeters: pos == null
                ? null
                : LocationService.distanceInMeters(
                    pos.latitude,
                    pos.longitude,
                    loc.lat,
                    loc.lng,
                  ),
          ),
        )
        .toList();

    if (pos != null) {
      list.sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
    }
    return list;
  }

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

      final entries = _buildEntries(position);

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

  /// Jarak ke lokasi yang sedang dipilih (null = GPS belum aktif).
  double? get _selectedDistanceMeters {
    final pos = _position;
    final loc = _selectedLocation;
    if (pos == null || loc == null) return null;
    return LocationService.distanceInMeters(
      pos.latitude,
      pos.longitude,
      loc.lat,
      loc.lng,
    );
  }

  void _selectLocation(LocationData loc) {
    setState(() => _selectedLocation = loc);
    final dist = _selectedDistanceMeters;
    _snack(
      dist == null
          ? '${loc.name} dipilih. Tekan "Cek Lokasi Saya" untuk mengukur jarak.'
          : '${loc.name} dipilih · ${LocationService.formatDistance(dist)} '
              'dari posisimu',
    );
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
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $hh:$mm';
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final selected = _selectedLocation;
    final selectedDistance = _selectedDistanceMeters;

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
                          'Temukan tempat lari',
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
                    'Pilih satu titik lari di bawah — jaraknya diukur dari '
                    'posisimu sekarang.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: _position == null
                        ? 'Cek Lokasi Saya'
                        : 'Ukur Ulang Jarak',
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
            const SizedBox(height: 22),

            // ------------------------------------- kartu lokasi yang dipilih
            if (selected != null) ...[
              const SectionHeader(title: 'Lokasi Dipilih'),
              _SelectedLocationCard(
                location: selected,
                distanceMeters: selectedDistance,
                onMeasure: _isLoadingLocation ? null : _checkLocation,
              ),
              const SizedBox(height: 22),
            ],

            // ------------------------------------------------- semua titik
            SectionHeader(
              title: 'Titik Lari (${_entries.length})',
              actionLabel: _position == null ? null : 'Terdekat',
            ),
            if (_position == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppDecorations.card(radius: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.textDim,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Jarak belum diukur. Tekan "Cek Lokasi Saya" untuk '
                        'mengurutkan dari yang terdekat.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            ..._entries.map(_buildEntryTile),
            const SizedBox(height: 16),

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
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _selectedLocation = val);
                    },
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
    final loc = entry.location;
    final isSelected = _selectedLocation?.name == loc.name;
    final close = entry.isVeryClose;
    final accent = isSelected
        ? AppColors.primaryLight
        : (close ? AppColors.action : AppColors.textMuted);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.22),
                  AppColors.surface,
                ],
              )
            : (close
                  ? LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.action.withValues(alpha: 0.14),
                        AppColors.surface,
                      ],
                    )
                  : null),
        color: (isSelected || close) ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? AppColors.primaryLight.withValues(alpha: 0.55)
              : (close
                    ? AppColors.action.withValues(alpha: 0.4)
                    : AppColors.border),
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        leading: Container(
          width: 38,
          height: 38,
          decoration: AppDecorations.iconChip(color: accent, radius: 11),
          child: Icon(
            isSelected
                ? Icons.check_circle
                : (close ? Icons.near_me : Icons.place_outlined),
            color: accent,
            size: 19,
          ),
        ),
        title: Text(
          loc.name,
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
            '${loc.type} · ${_distanceLabel(entry)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: isSelected
                  ? AppColors.primaryLight
                  : (close ? AppColors.action : AppColors.textDim),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        trailing: isSelected
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: AppDecorations.pill(color: AppColors.primaryLight),
                child: const Text(
                  'DIPILIH',
                  style: TextStyle(
                    fontSize: 8.5,
                    letterSpacing: 0.6,
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : (close
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: AppDecorations.pill(color: AppColors.action),
                      child: const Text(
                        'DEKAT',
                        style: TextStyle(
                          fontSize: 8.5,
                          letterSpacing: 0.6,
                          color: AppColors.action,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  : null),
        onTap: () => _selectLocation(loc),
      ),
    );
  }

  String _distanceLabel(_NearbyEntry entry) {
    final d = entry.distanceMeters;
    if (d == null) return 'jarak belum diukur';
    return LocationService.formatDistance(d);
  }
}

// ---------------------------------------------------------------- sub-widget

/// Kartu besar: lokasi yang dipilih + jarak dari posisi sekarang.
class _SelectedLocationCard extends StatelessWidget {
  final LocationData location;
  final double? distanceMeters;
  final VoidCallback? onMeasure;

  const _SelectedLocationCard({
    required this.location,
    required this.distanceMeters,
    this.onMeasure,
  });

  String? get _walking {
    final d = distanceMeters;
    if (d == null) return null;
    if (d < 80) return '< 1 mnt jalan kaki';
    final minutes = (d / 80).ceil();
    if (minutes >= 60) {
      return '± ${minutes ~/ 60} jam ${minutes % 60} mnt jalan kaki';
    }
    return '± $minutes mnt jalan kaki';
  }

  @override
  Widget build(BuildContext context) {
    final d = distanceMeters;
    final isNear = d != null && d < kNearbyThresholdMeters;
    final accent = isNear ? AppColors.action : AppColors.primaryLight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isNear
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.action.withValues(alpha: 0.20),
                  AppColors.surface,
                ],
              )
            : AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLg),
        border: Border.all(
          color: isNear
              ? AppColors.action.withValues(alpha: 0.45)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: AppDecorations.iconChip(color: accent),
                child: Icon(
                  Icons.place,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        height: 1.25,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      location.type,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        color: AppColors.textDim,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (location.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              location.note,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 14),

          // ---------------------------------------------- angka jarak besar
          if (d == null)
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Jarak belum diukur.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onMeasure,
                  icon: const Icon(Icons.straighten, size: 16),
                  label: const Text('Ukur'),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JARAK DARI POSISIMU',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.textDim,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      d < 1000
                          ? d.toStringAsFixed(0)
                          : (d / 1000).toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                        height: 1.0,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      d < 1000 ? 'meter' : 'km',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDim,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _walking ?? '',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
                if (isNear) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: AppDecorations.pill(color: AppColors.action),
                    child: const Text(
                      'Kamu sudah di area ini — siap mulai lari.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.action,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.my_location, size: 13, color: AppColors.textDim),
              const SizedBox(width: 6),
              Text(
                '${location.lat.toStringAsFixed(5)}, '
                '${location.lng.toStringAsFixed(5)}',
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: AppColors.textDim,
                ),
              ),
            ],
          ),
        ],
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
