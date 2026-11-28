import 'dart:io';

import 'package:chatApp/market/data/models/markets/market_listing_model.dart';
import 'package:chatApp/market/data/web/listings/listing_web_service.dart';

class ListingRepository {
  final ListingWebService webService;

  ListingRepository({required this.webService});

  // ==========================================================
  // CREATE LISTING
  // ==========================================================

  Future<MarketListing> createListing({
    required int categoryId,
    required int typeId,
    required String title,
    String? description,
    double? price,
    String? priceType,
    String? condition,
    String? city,
    String? district,
    String? address,
    double? lat,
    double? lng,
  }) async {
    final data = <String, dynamic>{
      'category_id': categoryId,
      'type_id': typeId,
      'title': title,
      'description': description,
      'price': price,
      'price_type': priceType,
      'condition': condition,
      'city': city,
      'district': district,
      'address': address,
      'lat': lat,
      'lng': lng,
    };

    data.removeWhere((key, value) => value == null);

    final response = await webService.createListing(data: data);

    final json = _extractSingleListing(response);

    return MarketListing.fromJson(json);
  }

  // ==========================================================
  // UPLOAD IMAGES
  // ==========================================================

  Future<void> uploadImages({
    required int listingId,
    required List<File> images,
  }) async {
    if (images.isEmpty) {
      return;
    }

    await webService.uploadListingImages(listingId: listingId, images: images);
  }

  // ==========================================================
  // GET LISTINGS
  // ==========================================================

  Future<List<MarketListing>> getListings({
    int? categoryId,
    int? typeId,
    int page = 1,
  }) async {
    final response = await webService.getListings(
      categoryId: categoryId,
      typeId: typeId,
      page: page,
    );

    final items = _extractListings(response);

    return items.map((item) => MarketListing.fromJson(item)).toList();
  }

  // ==========================================================
  // GET SINGLE LISTING
  // ==========================================================

  Future<MarketListing> getListing(int listingId) async {
    final response = await webService.getListing(listingId);

    final json = _extractSingleListing(response);

    return MarketListing.fromJson(json);
  }

  // ==========================================================
  // EXTRACT PAGINATED LIST
  // ==========================================================

  List<Map<String, dynamic>> _extractListings(dynamic response) {
    if (response is! Map) {
      throw Exception('استجابة الإعلانات غير صحيحة.');
    }

    final root = Map<String, dynamic>.from(response);

    final data = root['data'];

    /*
      Laravel paginate() يرجع:

      {
        "success": true,
        "message": "...",
        "data": {
          "current_page": 1,
          "data": [
            {...},
            {...}
          ],
          "first_page_url": "...",
          "last_page": 1,
          "per_page": 20,
          "total": 2
        }
      }
    */

    if (data is Map) {
      final paginatedData = data['data'];

      if (paginatedData is List) {
        return paginatedData
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    // احتياطًا إذا كان API يعيد List مباشرة
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return [];
  }

  // ==========================================================
  // EXTRACT SINGLE LISTING
  // ==========================================================

  Map<String, dynamic> _extractSingleListing(dynamic response) {
    if (response is! Map) {
      throw Exception('استجابة الإعلان غير صحيحة.');
    }

    final root = Map<String, dynamic>.from(response);

    final data = root['data'];

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    if (root['listing'] is Map) {
      return Map<String, dynamic>.from(root['listing']);
    }

    return root;
  }
}
