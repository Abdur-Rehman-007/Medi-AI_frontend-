// TEMPORARILY DISABLED: flutter_local_notifications package removed for APK build
// This service will be re-enabled when backend integration is ready

import 'package:get/get.dart';
import 'package:logger/logger.dart';

class NotificationService extends GetxService {
  final _logger = Logger();

  Future<NotificationService> init() async {
    _logger.i('NotificationService: Stub initialized (local notifications disabled)');
    return this;
  }

  // Show local notification (stub)
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    _logger.i('NotificationService: Would show notification - $title: $body');
    // In production, this will show actual notifications
  }

  // Cancel notification (stub)
  Future<void> cancelNotification(int id) async {
    _logger.i('NotificationService: Would cancel notification $id');
  }

  // Cancel all notifications (stub)
  Future<void> cancelAllNotifications() async {
    _logger.i('NotificationService: Would cancel all notifications');
  }

  // Schedule notification (stub)
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    _logger.i('NotificationService: Would schedule notification - $title at $scheduledDate');
  }
}
