import 'package:chatApp/market/data/models/notifications/notification_model.dart';
import 'package:chatApp/market/data/web/notifications/notification_web_service.dart';

class NotificationRepository {
  final NotificationWebService webService;

  NotificationRepository({required this.webService});

  Future<NotificationResponse> getNotifications(String userAuthToken) async {
    final response = await webService.getNotifications(userAuthToken);

    final dynamic data = response['data'];

    List<NotificationModel> notifications = [];

    if (data is Map<String, dynamic>) {
      final dynamic items = data['data'];

      if (items is List) {
        notifications = items
            .map(
              (item) =>
                  NotificationModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } else if (data is List) {
      notifications = data
          .map(
            (item) =>
                NotificationModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    final int unreadCount = response['unread_count'] ?? 0;

    return NotificationResponse(
      notifications: notifications,
      unreadCount: unreadCount,
    );
  }

  Future<void> markAsRead(int notificationId, String userAuthToken) async {
    await webService.markAsRead(notificationId, userAuthToken);
  }

  Future<void> markAllAsRead(String userAuthToken) async {
    await webService.markAllAsRead(userAuthToken);
  }

  Future<void> deleteNotification(
    int notificationId,
    String userAuthToken,
  ) async {
    await webService.deleteNotification(notificationId, userAuthToken);
  }
}

class NotificationResponse {
  final List<NotificationModel> notifications;
  final int unreadCount;

  NotificationResponse({
    required this.notifications,
    required this.unreadCount,
  });
}
