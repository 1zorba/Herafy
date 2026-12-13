import 'dart:convert';
import 'dart:io';

import 'package:chatApp/market/constance/Api.dart';
import 'package:http/http.dart' as http;

class AddCategoryWebService {
  // ============================================================
  // إضافة فئة
  // ============================================================
  Future<Map<String, dynamic>> addCategory({
    required String name,
    String? slug,
    String? description,
    String? icon,
    required bool isActive,
    File? image,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(MarketApi.categories),
    );

    request.headers.addAll({
      'Accept': 'application/json',
    });

    // البيانات
    request.fields['name'] = name;
    request.fields['slug'] = slug ?? '';
    request.fields['description'] = description ?? '';
    request.fields['icon'] = icon ?? '';
    request.fields['is_active'] = isActive ? '1' : '0';

    // الصورة
    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
        ),
      );
    }

    // إرسال الطلب
    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    // نجاح
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    // فشل
    throw Exception(
      'فشل إضافة الفئة: ${response.body}',
    );
  }

  // ============================================================
  // تعديل فئة
  // ============================================================
  Future<Map<String, dynamic>> updateCategory({
    required int id,
    required String name,
    String? slug,
    String? description,
    String? icon,
    required bool isActive,
    File? image,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(MarketApi.category(id)),
    );

    request.headers.addAll({
      'Accept': 'application/json',
    });

    // Laravel Method Spoofing
    request.fields['_method'] = 'PUT';

    // البيانات
    request.fields['name'] = name;
    request.fields['slug'] = slug ?? '';
    request.fields['description'] = description ?? '';
    request.fields['icon'] = icon ?? '';
    request.fields['is_active'] = isActive ? '1' : '0';

    // الصورة الجديدة إذا تم اختيارها
    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
        ),
      );
    }

    // إرسال الطلب
    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    // نجاح
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    // فشل
    throw Exception(
      'فشل تعديل الفئة: ${response.body}',
    );
  }

  // ============================================================
  // حذف فئة
  // ============================================================
  Future<void> deleteCategory(int id) async {
    final response = await http.delete(
      Uri.parse(MarketApi.category(id)),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'فشل حذف الفئة: ${response.body}',
      );
    }
  }
}