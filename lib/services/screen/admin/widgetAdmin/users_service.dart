import 'dart:async';
import 'dart:convert';

 
import 'package:chatApp/services/models/admin/PaginatedUsers.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;
 
class UsersService {
  final ipClass _ip = ipClass();

  Future<PaginatedUsers> getEmployers({
    int page = 1,
    int limit = 10,
  }) {
    return _getUsers(
      endpoint: 'getAllEmployers',
      page: page,
      limit: limit,
    );
  }

  Future<PaginatedUsers> getTeachers({
    int page = 1,
    int limit = 10,
  }) {
    return _getUsers(
      endpoint: 'getAllTeachers',
      page: page,
      limit: limit,
    );
  }

  Future<PaginatedUsers> getWorkers({
    int page = 1,
    int limit = 10,
  }) {
    return _getUsers(
      endpoint: 'getAllWorkers',
      page: page,
      limit: limit,
    );
  }

  Future<PaginatedUsers> getUsers({
    int page = 1,
    int limit = 10,
  }) {
    return _getUsers(
      endpoint: 'getAllUsers',
      page: page,
      limit: limit,
    );
  }

  Future<PaginatedUsers> _getUsers({
    required String endpoint,
    required int page,
    required int limit,
  }) async {
    try {
      final uri = Uri.parse('${_ip.ip}/api/$endpoint').replace(
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'حدث خطأ في الخادم: ${response.statusCode}',
        );
      }

      final decodedData = jsonDecode(response.body);

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('صيغة البيانات المستلمة غير صحيحة');
      }

      return PaginatedUsers.fromJson(decodedData);
    } on TimeoutException {
      throw Exception('انتهت مهلة الاتصال بالخادم');
    } on FormatException {
      throw Exception('تعذر قراءة البيانات المستلمة من الخادم');
    } on http.ClientException {
      throw Exception('تعذر الاتصال بالخادم، تحقق من اتصال الإنترنت');
    }
  }
}