import 'dart:convert';
import 'dart:io';

import 'package:chatApp/market/constance/Api.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ListingWebService {
  // ==========================================================
  // TOKEN
  // ==========================================================

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('token');
  }

  // ==========================================================
  // HEADERS
  // ==========================================================

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await _getToken();

    final headers = <String, String>{'Accept': 'application/json'};

    if (json) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ==========================================================
  // CREATE LISTING
  // ==========================================================

  Future<dynamic> createListing({required Map<String, dynamic> data}) async {
    final response = await http
        .post(
          Uri.parse('${MarketApi.baseUrl}/market/listings'),
          headers: await _headers(json: true),
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  // ==========================================================
  // UPLOAD LISTING IMAGES
  // ==========================================================

  Future<dynamic> uploadListingImages({
    required int listingId,
    required List<File> images,
  }) async {
    if (images.isEmpty) {
      return null;
    }

    final token = await _getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${MarketApi.baseUrl}/market/listings/$listingId/images'),
    );

    request.headers['Accept'] = 'application/json';

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    for (final image in images) {
      request.files.add(
        await http.MultipartFile.fromPath('images[]', image.path),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  // ==========================================================
  // GET LISTINGS
  // ==========================================================

  Future<dynamic> getListings({
    int? categoryId,
    int? typeId,
    int page = 1,
  }) async {
    final queryParameters = <String, String>{'page': page.toString()};

    if (categoryId != null) {
      queryParameters['category_id'] = categoryId.toString();
    }

    if (typeId != null) {
      queryParameters['type_id'] = typeId.toString();
    }

    final uri = Uri.parse(
      '${MarketApi.baseUrl}/market/listings',
    ).replace(queryParameters: queryParameters);

    final response = await http
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  // ==========================================================
  // GET SINGLE LISTING
  // ==========================================================

  Future<dynamic> getListing(int listingId) async {
    final response = await http
        .get(
          Uri.parse('${MarketApi.baseUrl}/market/listings/$listingId'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(_extractError(response));
  }

  // ==========================================================
  // ERROR
  // ==========================================================

  String _extractError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        if (decoded['message'] != null) {
          return decoded['message'].toString();
        }

        if (decoded['errors'] != null) {
          final errors = decoded['errors'];

          if (errors is Map) {
            final messages = <String>[];

            errors.forEach((key, value) {
              if (value is List) {
                messages.addAll(value.map((item) => item.toString()));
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
      // الاستجابة ليست JSON صالحًا
    }

    return 'حدث خطأ في الخادم. '
        'رمز الخطأ: ${response.statusCode}';
  }
}
