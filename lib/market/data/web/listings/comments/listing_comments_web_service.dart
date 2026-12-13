
import 'dart:convert';

import 'package:chatApp/market/data/models/listing/comments/listing_comments_mode.dart';
import 'package:http/http.dart' as http;

class ListingCommentsWebService {
  final String baseUrl;
  final String token;

  ListingCommentsWebService({
    required this.baseUrl,
    required this.token,
  });

  Map<String, String> get _headers {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ============================================================
  // إضافة تعليق
  // ============================================================

  Future<ListingCommentModel> addComment({
    required int listingId,
    required String comments,
  }) async {
    final url =
        '$baseUrl/api/comments/listings/$listingId/comments';

 
    final response = await http.post(
      Uri.parse(url),
      headers: _headers,
      body: jsonEncode({
        'comments': comments,
      }),
    );

 
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'الخادم أرسل استجابة غير JSON:\n${response.body}',
      );
    }

    if (response.statusCode == 201) {
      if (data is Map && data['data'] != null) {
        return ListingCommentModel.fromJson(
          Map<String, dynamic>.from(data['data']),
        );
      }

      throw Exception(
        'تمت إضافة التعليق ولكن صيغة الاستجابة غير صحيحة.',
      );
    }

    if (data is Map<String, dynamic>) {
      throw Exception(
        data['message'] ??
            'فشل في إضافة التعليق. HTTP ${response.statusCode}',
      );
    }

    throw Exception(
      'فشل في إضافة التعليق. HTTP ${response.statusCode}',
    );
  }

  // ============================================================
  // جلب تعليقات الإعلان
  // ============================================================

  Future<List<ListingCommentModel>> getListingComments(
    int listingId,
  ) async {
    final url =
        '$baseUrl/api/comments/listings/$listingId/comments';

 
    final response = await http.get(
      Uri.parse(url),
      headers: _headers,
    );

 
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'استجابة الخادم ليست JSON.\n'
        'Status: ${response.statusCode}\n'
        'Response: ${response.body}',
      );
    }

    // ----------------------------------------------------------
    // نجاح
    // ----------------------------------------------------------

    if (response.statusCode == 200) {
      if (data is! List) {
        throw Exception(
          'الخادم أعاد بيانات ليست List.\n'
          'Data: $data',
        );
      }

      try {
        return data
            .map(
              (json) => ListingCommentModel.fromJson(
                Map<String, dynamic>.from(json),
              ),
            )
            .toList();
      } catch (e) {
        throw Exception(
          'حدث خطأ أثناء تحويل بيانات التعليقات إلى Model.\n'
          'Error: $e\n'
          'Data: $data',
        );
      }
    }

    // ----------------------------------------------------------
    // خطأ من Laravel
    // ----------------------------------------------------------

    if (data is Map<String, dynamic>) {
      throw Exception(
        'HTTP ${response.statusCode}\n'
        '${data['message'] ?? data}',
      );
    }

    throw Exception(
      'HTTP ${response.statusCode}\n'
      '$data',
    );
  }

  // ============================================================
  // جلب تعليقات المستخدم الحالي
  // ============================================================

  Future<List<ListingCommentModel>> getMyComments() async {
    final url = '$baseUrl/api/comments/comments';
 
    final response = await http.get(
      Uri.parse(url),
      headers: _headers,
    );
 
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'الخادم أرسل استجابة غير JSON:\n${response.body}',
      );
    }

    if (response.statusCode == 200) {
      if (data is! List) {
        throw Exception(
          'صيغة تعليقات المستخدم غير صحيحة.',
        );
      }

      return data
          .map(
            (json) => ListingCommentModel.fromJson(
              Map<String, dynamic>.from(json),
            ),
          )
          .toList();
    }

    if (data is Map<String, dynamic>) {
      throw Exception(
        data['message'] ??
            'فشل في جلب تعليقات المستخدم.',
      );
    }

    throw Exception(
      'HTTP ${response.statusCode}',
    );
  }

  // ============================================================
  // تعديل تعليق
  // ============================================================

  Future<ListingCommentModel> updateComment({
    required int commentId,
    required String comments,
  }) async {
    final url =
        '$baseUrl/api/comments/comments/$commentId';
 
    final response = await http.put(
      Uri.parse(url),
      headers: _headers,
      body: jsonEncode({
        'comments': comments,
      }),
    );
 
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'الخادم أرسل استجابة غير JSON.',
      );
    }

    if (response.statusCode == 200) {
      return ListingCommentModel.fromJson(
        Map<String, dynamic>.from(data['data']),
      );
    }

    throw Exception(
      data['message'] ??
          'فشل في تعديل التعليق.',
    );
  }

  // ============================================================
  // حذف تعليق
  // ============================================================

  Future<void> deleteComment(int commentId) async {
    final url =
        '$baseUrl/api/comments/comments/$commentId';
 
    final response = await http.delete(
      Uri.parse(url),
      headers: _headers,
    );

 
    if (response.statusCode == 200) {
      return;
    }

    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'فشل في حذف التعليق. HTTP ${response.statusCode}',
      );
    }

    throw Exception(
      data['message'] ??
          'فشل في حذف التعليق.',
    );
  }
}
 
