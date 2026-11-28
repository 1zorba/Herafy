import 'package:chatApp/market/data/models/notifications/notification_model.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;

  NotificationLoaded({required this.notifications, required this.unreadCount});
}

class NotificationActionLoading extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;

  NotificationActionLoading({
    required this.notifications,
    required this.unreadCount,
  });
}

class NotificationEmpty extends NotificationState {}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);
}
