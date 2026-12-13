import 'package:chatApp/market/data/models/listing/listing_image.dart';

class ListingFavoriteModel {
  final int id;
  final int userId;
  final int listingId;
  final FavoriteListingModel? listing;
  final DateTime? createdAt;

  ListingFavoriteModel({
    required this.id,
    required this.userId,
    required this.listingId,
    this.listing,
    this.createdAt,
  });

  factory ListingFavoriteModel.fromJson(Map<String, dynamic> json) {
    return ListingFavoriteModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      listingId: _toInt(json['listing_id']),
      listing: json['listing'] != null
          ? FavoriteListingModel.fromJson(
              Map<String, dynamic>.from(json['listing']),
            )
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class FavoriteListingModel {
  final int id;
  final int? userId;
  final int? categoryId;
  final int? typeId;

  final String title;
  final String? description;

  final double price;

  final String? priceType;
  final String? condition;
  final String? status;

  final String? city;
  final String? district;
  final String? address;

  final double? latitude;
  final double? longitude;

  final int favoritesCount;

  // ============================================================
  // الصور
  // ============================================================

  final List<ListingImage> images;

  FavoriteListingModel({
    required this.id,
    this.userId,
    this.categoryId,
    this.typeId,
    required this.title,
    this.description,
    required this.price,
    this.priceType,
    this.condition,
    this.status,
    this.city,
    this.district,
    this.address,
    this.latitude,
    this.longitude,
    required this.favoritesCount,
    this.images = const [],
  });

  factory FavoriteListingModel.fromJson(Map<String, dynamic> json) {
    // ============================================================
    // قراءة الصور
    // ============================================================

    final List<ListingImage> parsedImages = [];

    final rawImages = json['images'];

    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map) {
          parsedImages.add(
            ListingImage.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return FavoriteListingModel(
      id: _toInt(json['id']),

      userId: _toNullableInt(json['user_id']),

      categoryId: _toNullableInt(json['category_id']),

      typeId: _toNullableInt(json['type_id']),

      title: json['title']?.toString() ?? '',

      description: json['description']?.toString(),

      price: _toDouble(json['price']),

      priceType: json['price_type']?.toString(),

      condition: json['condition']?.toString(),

      status: json['status']?.toString(),

      city: json['city']?.toString(),

      district: json['district']?.toString(),

      address: json['address']?.toString(),

      latitude: _toNullableDouble(json['latitude']),

      longitude: _toNullableDouble(json['longitude']),

      favoritesCount: _toInt(json['favorites_count']),

      // الصور
      images: parsedImages,
    );
  }

  // ============================================================
  // Helpers
  // ============================================================

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    return int.tryParse(value.toString());
  }

  static double _toDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    return double.tryParse(value.toString());
  }
}
