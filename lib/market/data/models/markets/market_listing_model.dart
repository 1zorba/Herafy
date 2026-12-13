import '../listing/listing_image.dart';

class MarketListing {
  final int id;
  final int userId;
  final int categoryId;
  final int typeId;

  final String title;
  final String? description;

  final double? price;
  final String? priceType;
  final String? condition;

  final String? city;
  final String? district;
  final String? address;

  final double? lat;
  final double? lng;

  final String? status;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final Map<String, dynamic>? category;
  final Map<String, dynamic>? type;
  final Map<String, dynamic>? user;

  final List<ListingImage> images;

  const MarketListing({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.typeId,
    required this.title,
    this.description,
    this.price,
    this.priceType,
    this.condition,
    this.city,
    this.district,
    this.address,
    this.lat,
    this.lng,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.type,
    this.user,
    this.images = const [],
  });

  factory MarketListing.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];

    final parsedImages = <ListingImage>[];

    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map) {
          parsedImages.add(
            ListingImage.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return MarketListing(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      categoryId: _parseInt(json['category_id']),
      typeId: _parseInt(json['type_id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      price: _parseDouble(json['price']),
      priceType: json['price_type']?.toString(),
      condition: json['condition']?.toString(),
      city: json['city']?.toString(),
      district: json['district']?.toString(),
      address: json['address']?.toString(),
      lat: _parseDouble(json['lat']),
      lng: _parseDouble(json['lng']),
      status: json['status']?.toString(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      category: _parseMap(json['category']),
      type: _parseMap(json['type']),
      user: _parseMap(json['user']),
      images: parsedImages,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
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
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'category': category,
      'type': type,
      'user': user,
      'images': images.map((image) => image.toJson()).toList(),
    };
  }

  String? get categoryName {
    return category?['name']?.toString();
  }

  String? get typeName {
    return type?['name']?.toString();
  }

  String get locationText {
    final parts = <String>[];

    if (city != null && city!.trim().isNotEmpty) {
      parts.add(city!.trim());
    }

    if (district != null && district!.trim().isNotEmpty) {
      parts.add(district!.trim());
    }

    return parts.isEmpty ? 'الموقع غير محدد' : parts.join(' - ');
  }

  String get priceText {
    if (price == null) {
      return 'السعر عند التواصل';
    }

    final value = price! % 1 == 0
        ? price!.toInt().toString()
        : price!.toStringAsFixed(2);

    if (priceType == 'negotiable') {
      return '$value ريال قابل للتفاوض';
    }

    return '$value ريال';
  }

  String get conditionText {
    switch (condition) {
      case 'new':
        return 'جديد';

      case 'used':
        return 'مستعمل';

      default:
        return condition ?? 'غير محدد';
    }
  }

  ListingImage? get mainImage {
    if (images.isEmpty) {
      return null;
    }

    return images.first;
  }

  static int _parseInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }

  static Map<String, dynamic>? _parseMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }
}
