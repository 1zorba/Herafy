import 'dart:convert';

import 'package:chatApp/services/models/job_category.dart';
import 'package:chatApp/services/models/profession.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;

class Baseurl {
  final String _baseUrl = ipClass().ip;
  // ============================================================
  // تحويل رابط الصورة إلى رابط كامل
  // ============================================================

  String _getImageUrl(dynamic imageUrl) {
    if (imageUrl == null) {
      return '';
    }

    String value = imageUrl.toString().trim();

    if (value.isEmpty) {
      return '';
    }

    // إذا كان الرابط أصلاً كاملاً
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    // إزالة / من البداية
    value = value.replaceFirst(RegExp(r'^/+'), '');

    // إذا كان Laravel يرجع storage/...
    if (value.startsWith('storage/')) {
      return '$_baseUrl/$value';
    }

    // إذا كان يرجع job_categories/...
    return '$_baseUrl/storage/$value';
  }

  // ============================================================
  // جلب فئات العامل
  // ============================================================

  Future<List<JobCategory>> getWorkerJobCategories() async {
    final url = Uri.parse('$_baseUrl/api/getAllJobCategoriesWorker');

    print('================================');
    print('GET WORKER CATEGORIES');
    print('URL: $url');
    print('================================');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل في جلب فئات العامل: '
        '${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('استجابة API للفئات ليست List');
    }

    return decoded.map<JobCategory>((json) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(json);

      data['image_url'] = _getImageUrl(data['image_url']);

      return JobCategory.fromJson(data);
    }).toList();
  }

  // ============================================================
  // جلب فئات المعلم
  // ============================================================

  Future<List<JobCategory>> getTeacherJobCategories() async {
    final url = Uri.parse('$_baseUrl/api/getAllJobCategoriesTeacher');

    print('================================');
    print('GET TEACHER CATEGORIES');
    print('URL: $url');
    print('================================');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل في جلب فئات المعلم: '
        '${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('استجابة API للفئات ليست List');
    }

    return decoded.map<JobCategory>((json) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(json);

      data['image_url'] = _getImageUrl(data['image_url']);

      return JobCategory.fromJson(data);
    }).toList();
  }

  // ============================================================
  // جلب الوظائف حسب معرف الفئة
  // ============================================================

  Future<List<Profession>> getJobsByCategory(int categoryId) async {
    final url = Uri.parse('$_baseUrl/api/getJobsByCategory/$categoryId');

    print('================================');
    print('GET JOBS BY CATEGORY');
    print('CATEGORY ID: $categoryId');
    print('URL: $url');
    print('================================');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل تحميل الوظائف. '
        'Status: ${response.statusCode}\n'
        'Response: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('استجابة الوظائف ليست List');
    }

    return decoded.map<Profession>((json) {
      return Profession.fromJson(Map<String, dynamic>.from(json));
    }).toList();
  }

  // ============================================================
  // إنشاء وظيفة جديدة
  // ============================================================

  Future<bool> createJob({
    required String name,
    required String query,
    required int jobCategoryId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/jobs'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'query': query,
          'job_category_id': jobCategoryId,
        }),
      );

      print('CREATE JOB STATUS: ${response.statusCode}');
      print('CREATE JOB BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }

      return false;
    } catch (e) {
      print('CREATE JOB ERROR: $e');
      return false;
    }
  }

  // ============================================================
  // جلب جميع الوظائف
  // ============================================================

  Future<List<Profession>> getAllJobs() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/jobs'),
        headers: {'Accept': 'application/json'},
      );

      print('ALL JOBS STATUS: ${response.statusCode}');
      print('ALL JOBS BODY: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        return data
            .map((json) => Profession.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw Exception('فشل تحميل الوظائف: ${response.statusCode}');
    } catch (e) {
      print('GET ALL JOBS ERROR: $e');
      rethrow;
    }
  }
}
