import 'dart:convert';

import 'package:chatApp/market/constance/Api.dart';
import 'package:http/http.dart' as http;

class MarketCategoriesWebService {
  Future<dynamic> getCategoriesWithTypes() async {
    final response = await http
        .get(
          Uri.parse('${MarketApi.baseUrl}/market/typesAndCategories'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  String _extractError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {
      // الاستجابة ليست JSON صالحًا
    }

    return 'حدث خطأ أثناء جلب الفئات والأنواع. '
        'رمز الخطأ: ${response.statusCode}';
  }
}
