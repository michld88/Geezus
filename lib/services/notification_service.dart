import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Pengelola notifikasi lokal (Modul VII).
///
/// Singleton: seluruh aplikasi memakai satu instance yang sama supaya channel
/// dan inisialisasi tidak terduplikasi.
class NotificationService {
  factory NotificationService() => _instance;

  NotificationService._();

  static final NotificationService _instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const String _channelId = 'geezus_channel';
  static const String _channelName = 'Pengingat Geezus';
  static const String _channelDescription =
      'Pengingat jadwal latihan dan info lokasi';

  /// Dipanggil sekali di `main()`.
  Future<void> init() async {
    if (_initialized) return;

    // 1. Zona waktu — wajib sebelum zonedSchedule.
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    // 2. Ikon & setelan awal per platform.
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      ),
    );

    final android = _android;

    // 3. Minta izin notifikasi (Android 13+).
    await android?.requestNotificationsPermission();

    // 4. Channel — tanpa ini notifikasi tidak tampil di Android 8+.
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );
    await android?.createNotificationChannel(channel);

    _initialized = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(),
      );

  /// Notifikasi yang langsung muncul.
  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await init();
    final id = DateTime.now().millisecondsSinceEpoch % 100000;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }

  /// Notifikasi terjadwal. Tetap muncul walau aplikasi ditutup.
  ///
  /// Melempar [Exception] kalau izin jadwal presisi ditolak sistem.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await init();

    // Android 12+ butuh izin khusus untuk exact alarm.
    final android = _android;
    if (android != null && defaultTargetPlatform == TargetPlatform.android) {
      final canExact = await android.canScheduleExactNotifications() ?? false;
      if (!canExact) {
        // Coba minta izin; kalau tetap ditolak, pakai mode inexact.
        await android.requestExactAlarmsPermission();
      }
    }

    final scheduled = tz.TZDateTime.from(scheduledTime, tz.local);

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      // Sebagian perangkat menolak exact alarm. Turunkan ke inexact
      // supaya pengingat tetap terkirim (mungkin meleset beberapa menit).
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelNotification(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }
}
