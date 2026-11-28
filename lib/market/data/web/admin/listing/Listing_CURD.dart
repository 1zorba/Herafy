import 'dart:convert';

import 'package:chatApp/market/constance/Api.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ListingTypeWebService {
  /// جلب التوكين
  /// ============================================================\\

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.trim().isEmpty) {
      throw Exception('رمز تسجيل الدخول غير موجود. سجّل الدخول مجددًا.');
    }

    final normalizedToken = token.trim().replaceFirst(
      RegExp(r'^Bearer\s+', caseSensitive: false),
      '',
    );

    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $normalizedToken',
    };
  }

  /// جلب جميع الأنواع
  /// ============================================================
  Future<dynamic> getTypes() async {
    final response = await http.get(
      Uri.parse(MarketApi.types),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  /// ============================================================
  /// جلب نوع واحد
  /// ============================================================
  Future<dynamic> getType(int id) async {
    final response = await http.get(
      Uri.parse(MarketApi.type(id)),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  /// ============================================================
  /// إضافة نوع جديد
  ///
  /// imagePath:
  /// مسار الصورة الموجودة على جهاز المستخدم.
  /// ============================================================
  Future<dynamic> addType({
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? imagePath,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(MarketApi.types));

    // ------------------------------------------------------------
    // Headers
    // ------------------------------------------------------------
    request.headers.addAll(
      await _authHeaders(),
    ); // ------------------------------------------------------------
    // البيانات النصية
    // ------------------------------------------------------------
    request.fields['category_id'] = categoryId.toString();
    request.fields['name'] = name;

    if (slug != null && slug.trim().isNotEmpty) {
      request.fields['slug'] = slug.trim();
    }

    if (description != null && description.trim().isNotEmpty) {
      request.fields['description'] = description.trim();
    }

    if (icon != null && icon.trim().isNotEmpty) {
      request.fields['icon'] = icon.trim();
    }

    request.fields['sort_order'] = (sortOrder ?? 0).toString();
    request.fields['is_active'] = (isActive ?? true) ? '1' : '0';

    // ------------------------------------------------------------
    // الصورة
    // ------------------------------------------------------------
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    }

    // ------------------------------------------------------------
    // إرسال الطلب
    // ------------------------------------------------------------
    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  /// ============================================================
  /// تعديل نوع
  ///
  /// نستخدم POST + _method=PUT
  /// لأن رفع الملفات مع PUT مباشرة قد يسبب مشاكل
  /// في PHP/Laravel.
  /// ============================================================
  Future<dynamic> updateType({
    required int id,
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? imagePath,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(MarketApi.type(id)),
    );

    // ------------------------------------------------------------
    // Headers
    // ------------------------------------------------------------
    request.headers.addAll(await _authHeaders());
    // ------------------------------------------------------------
    // Laravel Method Spoofing
    // ------------------------------------------------------------
    request.fields['_method'] = 'PUT';

    // ------------------------------------------------------------
    // البيانات النصية
    // ------------------------------------------------------------
    request.fields['category_id'] = categoryId.toString();
    request.fields['name'] = name;

    if (slug != null && slug.trim().isNotEmpty) {
      request.fields['slug'] = slug.trim();
    }

    if (description != null && description.trim().isNotEmpty) {
      request.fields['description'] = description.trim();
    }

    if (icon != null && icon.trim().isNotEmpty) {
      request.fields['icon'] = icon.trim();
    }

    request.fields['sort_order'] = (sortOrder ?? 0).toString();
    request.fields['is_active'] = (isActive ?? true) ? '1' : '0';

    // ------------------------------------------------------------
    // الصورة الجديدة
    //
    // إذا لم يختَر المستخدم صورة جديدة:
    // لا نرسل image وبالتالي Laravel يحافظ على الصورة القديمة.
    // ------------------------------------------------------------
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    }

    // ------------------------------------------------------------
    // إرسال الطلب
    // ------------------------------------------------------------
    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  /// ============================================================
  /// حذف نوع
  /// ============================================================
  Future<dynamic> deleteType(int id) async {
    final response = await http.delete(
      Uri.parse(MarketApi.type(id)),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  /// ============================================================
  /// استخراج رسالة الخطأ من Laravel
  /// ============================================================
  String _extractError(http.Response response) {
    try {
      final body = jsonDecode(response.body);

      if (body is Map<String, dynamic>) {
        // --------------------------------------------------------
        // message
        // --------------------------------------------------------
        if (body['message'] != null) {
          final message = body['message'].toString();

          if (message.trim().isNotEmpty) {
            return message;
          }
        }

        // --------------------------------------------------------
        // validation errors
        // --------------------------------------------------------
        if (body['errors'] != null) {
          final errors = body['errors'];

          if (errors is Map) {
            final messages = <String>[];

            errors.forEach((key, value) {
              if (value is List) {
                messages.addAll(value.map((e) => e.toString()));
              } else {
                messages.add(value.toString());
              }
            });

            if (messages.isNotEmpty) {
              return messages.join('\n');
            }
          }
        }
      }
    } catch (_) {
      // تجاهل خطأ تحليل JSON
    }

    // ------------------------------------------------------------
    // الخطأ الافتراضي
    // ------------------------------------------------------------
    return 'حدث خطأ في الاتصال بالخادم (${response.statusCode})';
  }
}
