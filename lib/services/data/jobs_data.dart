import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job_category.dart';
import '../widgets/ipFun.dart';

final ipClass ip = ipClass();
Future<List<JobCategory>> getJobCategories() async {
  final url = Uri.parse('${ip.ip}/api/getJobCategories');
  final response = await http.get(url);
  if (response.statusCode != 200) {
    throw Exception('فشل جلب المهن: ${response.statusCode}');
  }
  final List data = jsonDecode(response.body);
  return data
      .map((item) => JobCategory.fromJson(item as Map<String, dynamic>))
      .toList();
}

Future<JobCategory> createJobCategory({
  required String name,
  required String query,
  required String role,
  required String imagePath,
}) async {
  final url = Uri.parse('${ip.ip}/api/job-categories');
  final request = http.MultipartRequest('POST', url);
  // البيانات
  request.fields['name'] = name;
  request.fields['query'] = query;
  request.fields['role'] = role;
  // الصورة
  if (imagePath.isNotEmpty) {
    request.files.add(await http.MultipartFile.fromPath('image', imagePath));
  }

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  if (response.statusCode != 201) {
    throw Exception('فشل إنشاء المهنة: ${response.body}');
  }
  final data = jsonDecode(response.body);
  return JobCategory.fromJson(data['data']);
}

