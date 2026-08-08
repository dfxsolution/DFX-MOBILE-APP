import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_api_model.dart';
import '../repositories/notification_repository.dart';
import 'auth_provider.dart';
import 'dashboard_provider.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(apiClientProvider)),
);

final notificationsProvider =
    FutureProvider.autoDispose<List<NotificationModel>>((ref) {
  return ref.watch(notificationRepositoryProvider).getNotifications();
});

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((ref) {
  return ref.watch(notificationRepositoryProvider).getUnreadCount();
});

class NotificationActionsNotifier extends StateNotifier<bool> {
  final NotificationRepository _repo;
  final Ref _ref;
  NotificationActionsNotifier(this._repo, this._ref) : super(false);

  void _invalidateAll() {
    _ref.invalidate(notificationsProvider);
    _ref.invalidate(unreadNotificationCountProvider);
    _ref.invalidate(dashboardProvider);
  }

  Future<void> markAsRead(String notificationId) async {
    state = true;
    try {
      await _repo.markAsRead(notificationId);
      _invalidateAll();
    } finally {
      state = false;
    }
  }

  Future<void> markAllAsRead() async {
    state = true;
    try {
      await _repo.markAllAsRead();
      _invalidateAll();
    } finally {
      state = false;
    }
  }
}

final notificationActionsProvider =
    StateNotifierProvider.autoDispose<NotificationActionsNotifier, bool>((ref) {
  return NotificationActionsNotifier(ref.watch(notificationRepositoryProvider), ref);
});
