// lib/services/chat_service.dart
import 'dart:convert';

 import 'package:chatApp/services/models/chat_message.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// مسؤول عن الاتصال بواجهات API الخاصة بالمحادثة فقط.
/// لا يحتوي هذا الملف على أي كود خاص بواجهة Flutter.
class ChatService {
  final String baseUrl;
  final http.Client _client;

  ChatService({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>?> _headers({bool jsonContent = false}) async {
    final token = await _getToken();
    if (token == null || token.isEmpty) return null;

    return {
      'Accept': 'application/json',
      if (jsonContent) 'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// جلب معرف المستخدم الحالي.
  Future<int?> getCurrentUserId() async {
    final headers = await _headers();
    if (headers == null) return null;

    final response = await _client.get(
      Uri.parse('$baseUrl/api/user'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('فشل جلب بيانات المستخدم: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    if (data is! Map<String, dynamic> || data['id'] == null) return null;
    return data['id'] is int ? data['id'] : int.parse(data['id'].toString());
  }

  /// جلب بيانات المستلم.
  Future<Map<String, dynamic>?> getReceiverDetails(int receiverId) async {
    final headers = await _headers();
    if (headers == null) return null;

    final response = await _client.get(
      Uri.parse('$baseUrl/api/users/$receiverId'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('فشل جلب بيانات المستلم: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    final userData = data is Map<String, dynamic>
        ? (data['data'] ?? data['user'] ?? data)
        : data;

    return userData is Map<String, dynamic> ? userData : null;
  }

  /// جلب رسائل المحادثة.
  Future<List<ChatMessage>> getMessages(int receiverId) async {
    final headers = await _headers();
    if (headers == null) throw Exception('رمز تسجيل الدخول غير متوفر');

    final response = await _client.get(
      Uri.parse('$baseUrl/api/chat/$receiverId'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('فشل جلب الرسائل: ${response.statusCode}');
    }

    final decoded = json.decode(response.body);
    if (decoded is! List) {
      throw const FormatException('صيغة استجابة الرسائل غير صحيحة');
    }

    return decoded
        .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// إرسال رسالة جديدة.
  Future<bool> sendMessage({
    required int receiverId,
    required String content,
  }) async {
    final headers = await _headers(jsonContent: true);
    if (headers == null) throw Exception('رمز تسجيل الدخول غير متوفر');

    final response = await _client.post(
      Uri.parse('$baseUrl/api/chat/send'),
      headers: headers,
      body: json.encode({
        'receiver_id': receiverId,
        'content': content,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  void dispose() {
    _client.close();
  }
}
