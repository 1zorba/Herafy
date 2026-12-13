import 'package:chatApp/market/data/models/notifications/notification_model.dart';
import 'package:chatApp/market/data/repositories/notifications/notification_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository repository;

  NotificationCubit({required this.repository}) : super(NotificationInitial());

  List<NotificationModel> notifications = [];

  int unreadCount = 0;

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> loadNotifications() async {
    final token = await _getAuthToken();

    if (token == null || token.isEmpty) {
      emit(NotificationError('لم يتم العثور على رمز تسجيل الدخول.'));
      return;
    }

    emit(NotificationLoading());

    try {
      final result = await repository.getNotifications(token);

      notifications = result.notifications;
      unreadCount = result.unreadCount;

      if (notifications.isEmpty) {
        emit(NotificationEmpty());
      } else {
        emit(
          NotificationLoaded(
            notifications: notifications,
            unreadCount: unreadCount,
          ),
        );
      }
    } catch (e) {
      emit(NotificationError('حدث خطأ أثناء جلب الإشعارات.'));
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final token = await _getAuthToken();

    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await repository.markAsRead(notificationId, token);

      notifications = notifications.map((notification) {
        if (notification.id == notificationId) {
          return notification.copyWith(isRead: true);
        }

        return notification;
      }).toList();

      unreadCount = notifications
          .where((notification) => !notification.isRead)
          .length;

      emit(
        NotificationLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      emit(NotificationError('حدث خطأ أثناء تحديث الإشعار.'));
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    final token = await _getAuthToken();

    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await repository.markAllAsRead(token);

      notifications = notifications.map((notification) {
        return notification.copyWith(isRead: true);
      }).toList();

      unreadCount = 0;

      if (notifications.isEmpty) {
        emit(NotificationEmpty());
      } else {
        emit(
          NotificationLoaded(
            notifications: notifications,
            unreadCount: unreadCount,
          ),
        );
      }
    } catch (e) {
      emit(NotificationError('حدث خطأ أثناء تحديد الإشعارات كمقروءة.'));
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    final token = await _getAuthToken();

    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await repository.deleteNotification(notificationId, token);

      notifications.removeWhere(
        (notification) => notification.id == notificationId,
      );

      unreadCount = notifications
          .where((notification) => !notification.isRead)
          .length;

      if (notifications.isEmpty) {
        emit(NotificationEmpty());
      } else {
        emit(
          NotificationLoaded(
            notifications: notifications,
            unreadCount: unreadCount,
          ),
        );
      }
    } catch (e) {
      emit(NotificationError('حدث خطأ أثناء حذف الإشعار.'));
    }
  }
}
