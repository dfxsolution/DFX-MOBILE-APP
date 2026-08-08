import '../core/api/api_client.dart';
import '../models/notification_api_model.dart';

class NotificationRepository {
  final ApiClient _api;
  NotificationRepository(this._api);

  Future<List<NotificationModel>> getNotifications() async {
    final data = await _api.get('/customer/notifications');
    final raw = (data['notifications'] as List?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().map(NotificationModel.fromJson).toList();
  }

  Future<int> getUnreadCount() async {
    final data = await _api.get('/customer/notifications/unread-count');
    return (data['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> markAsRead(String notificationId) {
    return _api.put('/customer/notifications/$notificationId/read');
  }

  Future<void> markAllAsRead() {
    return _api.put('/customer/notifications/read-all');
  }
}
