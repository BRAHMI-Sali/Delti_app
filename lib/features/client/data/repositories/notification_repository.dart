import '../models/app_notification.dart';
import '../../../../core/database/local_store.dart';

class NotificationRepository {
  NotificationRepository(this._localStore);

  final LocalStore _localStore;

  Future<List<AppNotification>> getNotifications() async {
    final rows = await _localStore.getNotifications();
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> saveNotification(AppNotification notification) async {
    await _localStore.upsertNotification(notification.toMap());
  }

  Future<void> markRead(String id) async {
    await _localStore.markNotificationRead(id);
  }

  Future<void> markAllRead() async {
    await _localStore.markAllNotificationsRead();
  }
}
