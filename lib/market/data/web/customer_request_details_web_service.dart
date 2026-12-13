import 'dart:convert';

import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;

class CustomerRequestDetailsWebService {
  final String _ip = ipClass().ip;

  Future<Map<String, dynamic>> getRequestDetails(
    int requestId,
    String token,
  ) async {
    final url = Uri.parse('$_ip/api/customer-requests/$requestId');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final dynamic decoded = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(decoded);
    }

    if (decoded is Map && decoded['message'] != null) {
      throw Exception(decoded['message'].toString());
    }

    throw Exception(
      'فشل جلب تفاصيل الطلب. '
      'رمز الاستجابة: ${response.statusCode}',
    );
  }

  // ==============================
  // تحديث حالة طلب الشراء
  // ==============================

  Future<Map<String, dynamic>> updateRequestStatus(
    int requestId,
    String status,
    String token,
  ) async {
    final url = Uri.parse('$_ip/api/customer-requests/$requestId/status');

    final response = await http.put(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );

    final dynamic decoded = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    }

    if (decoded is Map && decoded['message'] != null) {
      throw Exception(decoded['message'].toString());
    }

    throw Exception(
      'فشل تحديث حالة الطلب. '
      'رمز الاستجابة: ${response.statusCode}',
    );
  }
}
