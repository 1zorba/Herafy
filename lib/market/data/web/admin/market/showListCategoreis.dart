import 'dart:convert';

import 'package:chatApp/market/constance/Api.dart';
import 'package:http/http.dart' as http;

 
class ShowListCategoriesWebService {
  Future<dynamic> getCategories() async {
    final response = await http.get(
      Uri.parse(MarketApi.categories),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'فشل جلب الفئات: ${response.body}',
    );
  }
}