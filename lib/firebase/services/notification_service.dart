// في ملف lib/services/notification_service.dart

import 'dart:convert';
 

import 'package:http/http.dart' as http;

import '../../widgets/ipFun.dart';

class NotificationService {
  final String _ip = ipClass( ).ip;

  // دالة واحدة نظيفة وواضحة
  Future<void> sendTokenToServer(String fcmToken, String userAuthToken) async {
    // المسار الصحيح الذي يتوقعه الخادم
    final url = Uri.parse('$_ip/api/fcm-token');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $userAuthToken',
        },
        // استخدم اسم المفتاح الصحيح الذي يتوقعه الخادم
        body: json.encode({'fcm_token': fcmToken} ),
      );

      if (response.statusCode == 200) {
        print("✅ FCM token sent to server successfully.");
      } else {
        print("❌ Failed to send FCM token. Status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      print("❌ Error sending FCM token: $e");
    }
  }
}
