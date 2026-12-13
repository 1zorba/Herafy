import 'dart:async';

import 'package:chatApp/market/data/web/notifications/notification_web_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final NotificationWebService _webService = NotificationWebService();

  StreamSubscription<String>? _tokenRefreshSubscription;

  String? _userAuthToken;

  // ============================================================
  // تهيئة خدمة الإشعارات
  // ============================================================

  Future<void> initialize({required String userAuthToken}) async {
    try {
      print('====================================');
      print('🔔 Initializing Notification Service');
      print('====================================');

      _userAuthToken = userAuthToken;

      // ----------------------------------------------------------
      // طلب صلاحيات الإشعارات
      // ----------------------------------------------------------

      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

   

      // ----------------------------------------------------------
      // الحصول على FCM Token الحالي
      // ----------------------------------------------------------

      final currentToken = await _firebaseMessaging.getToken();

      if (currentToken != null && currentToken.isNotEmpty) {
        await sendTokenToServer(currentToken, userAuthToken);
      } else {
        print(' FCM Token is null or empty.');
      }

      // ----------------------------------------------------------
      // إلغاء Listener القديم
      // ----------------------------------------------------------

      await _tokenRefreshSubscription?.cancel();

      // ----------------------------------------------------------
      // مراقبة تغيير FCM Token
      // ----------------------------------------------------------

      _tokenRefreshSubscription = _firebaseMessaging.onTokenRefresh.listen(
        (newToken) async {
          final authToken = _userAuthToken;

          if (authToken == null || authToken.isEmpty) {
            print(
              ' Cannot send refreshed FCM token: '
              'user auth token is missing.',
            );
            return;
          }

          try {
            await sendTokenToServer(newToken, authToken);

            print(' Refreshed FCM token sent to Laravel.');
          } catch (e) {
            print('Failed to send refreshed FCM token: $e');
          }
        },
        onError: (error) {
          print(' FCM token refresh listener error: $error');
        },
      );

      print(' Notification Service initialized.');
    } catch (e) {
      print(' Notification Service initialization error: $e');
    }
  }

  // ============================================================
  // إرسال FCM Token إلى Laravel
  // ============================================================

  Future<void> sendTokenToServer(String fcmToken, String userAuthToken) async {
    try {
      if (fcmToken.trim().isEmpty) {
        print(' Cannot send empty FCM token.');
        return;
      }

      if (userAuthToken.trim().isEmpty) {
        print(
          ' Cannot send FCM token: '
          'authentication token is empty.',
        );
        return;
      }

      await _webService.sendTokenToServer(fcmToken, userAuthToken);

      print(' FCM token successfully saved on Laravel.');
    } catch (e) {
      print('Error sending FCM token to Laravel: $e');

      rethrow;
    }
  }

  // ============================================================
  // الحصول على FCM Token
  // ============================================================

  Future<String?> getToken() async {
    try {
      final token = await _firebaseMessaging.getToken();

      print('📱 FCM Token: $token');

      return token;
    } catch (e) {
      print(' Failed to get FCM token: $e');

      return null;
    }
  }

  // ============================================================
  // تسجيل الخروج
  // ============================================================

  Future<void> logout() async {
    try {
      print('====================================');
      print(' Notification Service Logout');
      print('====================================');

      _userAuthToken = null;

      await _tokenRefreshSubscription?.cancel();

      _tokenRefreshSubscription = null;

      print(' Notification listener stopped.');
    } catch (e) {
      print(' Notification logout error: $e');
    }
  }

  // ============================================================
  // التخلص من الخدمة
  // ============================================================

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();

    _tokenRefreshSubscription = null;

    _userAuthToken = null;
  }
}
