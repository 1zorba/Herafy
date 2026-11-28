import 'dart:convert';

import 'package:chatApp/market/data/models/listing_favorite_model.dart';
import 'package:http/http.dart' as http;

class ListingFavoriteWebService {
  final String baseUrl;
  final String token;

  ListingFavoriteWebService({required this.baseUrl, required this.token});

  Map<String, String> get _headers {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// إضافة إعلان إلى المفضلة
  Future<ListingFavoriteModel> addFavorite({required int listingId}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/listing-favorites'),
      headers: _headers,
      body: jsonEncode({'listing_id': listingId}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return ListingFavoriteModel.fromJson(
        Map<String, dynamic>.from(body['data']),
      );
    }

    throw Exception(
      body['message']?.toString() ?? 'حدث خطأ أثناء إضافة الإعلان إلى المفضلة.',
    );
  }

  /// إزالة إعلان من المفضلة
  Future<void> removeFavorite({required int listingId}) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/listing-favorites/$listingId'),
      headers: _headers,
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return;
    }

    throw Exception(
      body['message']?.toString() ?? 'حدث خطأ أثناء إزالة الإعلان من المفضلة.',
    );
  }

  /// جلب جميع المفضلة
  Future<List<ListingFavoriteModel>> getFavorites() async {
    final response = await http.get(
      Uri.parse('$baseUrl/listing-favorites'),
      headers: _headers,
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final pagination = body['data'];

      final List<dynamic> data = pagination['data'] as List<dynamic>;

      return data
          .map(
            (item) =>
                ListingFavoriteModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    throw Exception(
      body['message']?.toString() ?? 'حدث خطأ أثناء جلب المفضلة.',
    );
  }

  /// فحص حالة الإعلان
  Future<bool> isFavorite({required int listingId}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/listing-favorites/$listingId/status'),
      headers: _headers,
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return body['is_favorite'] == true;
    }

    throw Exception(
      body['message']?.toString() ?? 'حدث خطأ أثناء فحص المفضلة.',
    );
  }
}
