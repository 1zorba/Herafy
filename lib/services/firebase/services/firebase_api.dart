// lib/services/firebase/services/firebase_api.dart

import 'dart:convert';

import 'package:chatApp/main.dart';
import 'package:chatApp/market/data/web/notifications/notification_web_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تستقبل رسائل Firebase عندما يكون التطبيق في الخلفية
/// أو في بعض حالات الإغلاق.
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('--- BACKGROUND/TERMINATED MESSAGE ---');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Payload: ${message.data}');
}

class FirebaseApi {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final NotificationWebService _notificationWebService =
      NotificationWebService();

  // ============================================================
  // تهيئة Local Notifications
  // ============================================================

  Future<void> initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _handleLocalNotificationTap,
    );
  }

  // ============================================================
  // الحصول على Access Token من SharedPreferences
  // ============================================================

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    print('====================================');
    print(' AUTH TOKEN CHECK');
    print(
      token == null || token.isEmpty
          ? ' Auth Token not found'
          : ' Auth Token found',
    );
    print('====================================');

    return token;
  }

  // ============================================================
  // تسجيل FCM Token في Laravel
  // ============================================================

  Future<void> registerFcmToken() async {
    try {
      // الحصول على Access Token الخاص بالمستخدم
      final String? authToken = await _getAuthToken();

      if (authToken == null || authToken.isEmpty) {
        print(' لم يتم تسجيل FCM Token لأن المستخدم غير مسجل الدخول.');

        return;
      }

      // الحصول على FCM Token الحالي
      final String? fcmToken = await _firebaseMessaging.getToken();

      if (fcmToken == null || fcmToken.isEmpty) {
        print(' FCM Token is null or empty.');

        return;
      }

      // إرسال التوكن إلى Laravel
      await _notificationWebService.sendTokenToServer(fcmToken, authToken);

      print(' FCM Token registered successfully.');
    } catch (e) {
      print(' Error registering FCM Token: $e');
    }
  }

  // ============================================================
  // مراقبة تغير FCM Token
  // ============================================================

  Future<void> listenToTokenRefresh() async {
    FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) async {
      final String? authToken = await _getAuthToken();

      if (authToken == null || authToken.isEmpty) {
        print(' لا يوجد Auth Token، لن يتم إرسال التوكن الجديد.');

        return;
      }

      try {
        await _notificationWebService.sendTokenToServer(newToken, authToken);

        print(' New FCM Token sent to Laravel.');
      } catch (e) {
        print(' Failed to send refreshed FCM Token: $e');
      }
    });
  }

  // ============================================================
  // تشغيل نظام الإشعارات بالكامل
  // ============================================================

  Future<void> initNotifications() async {
    // طلب صلاحيات الإشعارات
    await _firebaseMessaging.requestPermission();

    // تهيئة Local Notifications
    await initLocalNotifications();

    // تسجيل Handler الخاص بالخلفية
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // تسجيل FCM Token الحالي
    await registerFcmToken();

    // مراقبة تغير التوكن
    await listenToTokenRefresh();

    // ========================================================
    // استقبال الإشعار والتطبيق مفتوح
    // ========================================================

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print('--- FOREGROUND MESSAGE RECEIVED ---');

      print('Title: ${message.notification?.title}');

      print('Body: ${message.notification?.body}');

      print('Payload: ${message.data}');

      if (message.notification != null) {
        const AndroidNotificationDetails androidDetails =
            AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              channelDescription:
                  'This channel is used for important notifications.',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
            );

        const NotificationDetails notificationDetails = NotificationDetails(
          android: androidDetails,
        );

        await _localNotifications.show(
          message.hashCode,
          message.notification!.title,
          message.notification!.body,
          notificationDetails,
          payload: jsonEncode(message.data),
        );
      }
    });

    // التعامل مع الضغط على الإشعار
    await setupInteractedMessage();
  }

  // ============================================================
  // التعامل مع الضغط على إشعار Firebase
  // ============================================================

  Future<void> setupInteractedMessage() async {
    // التطبيق كان مغلقًا تمامًا
    final RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();

    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }

    // التطبيق كان في الخلفية
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }

  // ============================================================
  // Firebase Notification Tap
  // ============================================================

  void _handleMessageOpenedApp(RemoteMessage message) {
    print('--- FIREBASE NOTIFICATION PRESSED ---');

    print('Payload: ${message.data}');

    _openNotificationTarget(message.data);
  }

  // ============================================================
  // Local Notification Tap
  // ============================================================

  void _handleLocalNotificationTap(NotificationResponse response) {
    print('--- LOCAL NOTIFICATION PRESSED ---');

    print('Payload: ${response.payload}');

    final String? payload = response.payload;

    if (payload == null || payload.isEmpty) {
      return;
    }

    try {
      final dynamic decoded = jsonDecode(payload);

      if (decoded is! Map) {
        print('Payload ليس Map صالحًا');

        return;
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);

      _openNotificationTarget(data);
    } catch (e) {
      print('خطأ في قراءة بيانات الإشعار المحلي: $e');
    }
  }

  // ============================================================
  // تحديد الشاشة المستهدفة
  // ============================================================

  void _openNotificationTarget(Map<String, dynamic> data) {
    final String? type = data['type']?.toString();

    final int? referenceId = _parseReferenceId(data);

    print('Notification type: $type');

    print('Reference ID: $referenceId');

    // ----------------------------------------------------------
    // طلب شراء
    // ----------------------------------------------------------

    if (type == 'customer_request' && referenceId != null) {
      navigatorKey.currentState?.pushNamed(
        '/customer_request_details',
        arguments: referenceId,
      );

      return;
    }

    // ----------------------------------------------------------
    // أي إشعار آخر
    // ----------------------------------------------------------

    navigatorKey.currentState?.pushNamed('/notification_screen');
  }

  // ============================================================
  // استخراج ID الطلب
  // ============================================================

  int? _parseReferenceId(Map<String, dynamic> data) {
    final dynamic referenceId = data['reference_id'];

    if (referenceId != null) {
      return int.tryParse(referenceId.toString());
    }

    final dynamic customerRequestId = data['customer_request_id'];

    if (customerRequestId != null) {
      return int.tryParse(customerRequestId.toString());
    }

    return null;
  }
}
