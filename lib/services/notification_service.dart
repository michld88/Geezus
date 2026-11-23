/// STUB NotificationService — implementasi penuh dikerjakan Orang 2.
/// Dipanggil di main.dart Orang 1; stub ini supaya bisa compile.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> init() async {
    // Stub — Orang 2 akan mengimplementasikan dengan flutter_local_notifications
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {}

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {}

  Future<void> cancelNotification(int id) async {}
}
