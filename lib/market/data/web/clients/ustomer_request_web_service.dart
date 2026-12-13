import 'dart:convert';

import 'package:chatApp/market/data/models/customersRequests/customer_request_model.dart';
import 'package:http/http.dart' as http;

class CustomerRequestWebService {
  final String baseUrl;
  final String token;

  CustomerRequestWebService({required this.baseUrl, required this.token});

  // ============================================================
  // إنشاء طلب شراء
  // ============================================================

  Future<CustomerRequestModel> createCustomerRequest({
    required int listingId,
    required int quantity,
    String? city,
    String? district,
    String? address,
    double? lat,
    double? lng,
    String? notes,
  }) async {
    final uri = Uri.parse('$baseUrl/customer-requests');

    final response = await http.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'listing_id': listingId,
        'quantity': quantity,
        'city': city,
        'district': district,
        'address': address,
        'lat': lat,
        'lng': lng,
        'notes': notes,
      }),
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 201 && responseData['success'] == true) {
      return CustomerRequestModel.fromJson(responseData['data']);
    }

    throw Exception(
      responseData['message'] ?? 'حدث خطأ أثناء إرسال طلب الشراء.',
    );
  }

  // ============================================================
  // جلب طلبات الزبون
  // ============================================================

  Future<List<CustomerRequestModel>> getCustomerRequests({
    String? status,
  }) async {
    final queryParameters = <String, String>{};

    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse(
      '$baseUrl/customer-requests/customer',
    ).replace(queryParameters: queryParameters);

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      final data = responseData['data'];

      final List<dynamic> items;

      if (data is Map<String, dynamic>) {
        items = data['data'] ?? [];
      } else {
        items = data ?? [];
      }

      return items.map((item) => CustomerRequestModel.fromJson(item)).toList();
    }

    throw Exception(responseData['message'] ?? 'حدث خطأ أثناء جلب الطلبات.');
  }

  // ============================================================
  // جلب طلب واحد
  // ============================================================

  Future<CustomerRequestModel> getCustomerRequest(int id) async {
    final uri = Uri.parse('$baseUrl/customer-requests/$id');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      return CustomerRequestModel.fromJson(responseData['data']);
    }

    throw Exception(responseData['message'] ?? 'حدث خطأ أثناء جلب الطلب.');
  }

  // ============================================================
  // إلغاء طلب
  // ============================================================

  Future<CustomerRequestModel> cancelCustomerRequest(int id) async {
    final uri = Uri.parse('$baseUrl/customer-requests/$id/cancel');

    final response = await http.put(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      return CustomerRequestModel.fromJson(responseData['data']);
    }

    throw Exception(responseData['message'] ?? 'حدث خطأ أثناء إلغاء الطلب.');
  }
}
