class ListingImageModel {
  final int id;
  final int listingId;
  final String imageUrl;
  final int sortOrder;
  final String? createdAt;
  final String? updatedAt;

  ListingImageModel({
    required this.id,
    required this.listingId,
    required this.imageUrl,
    required this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  factory ListingImageModel.fromJson(Map<String, dynamic> json) {
    return ListingImageModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      listingId: int.tryParse(json['listing_id']?.toString() ?? '') ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      sortOrder: int.tryParse(json['sort_order']?.toString() ?? '') ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class UserListingModel {
  final int id;
  final int userId;
  final int categoryId;
  final int typeId;

  final String title;
  final String? description;

  final double? price;
  final String? priceType;
  final String? condition;
  final String? status;

  final String? city;
  final String? district;
  final String? address;

  final double? latitude;
  final double? longitude;

  final int viewsCount;
  final int favoritesCount;

  final String? createdAt;
  final String? updatedAt;

  final List<ListingImageModel> images;

  UserListingModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.typeId,
    required this.title,
    this.description,
    this.price,
    this.priceType,
    this.condition,
    this.status,
    this.city,
    this.district,
    this.address,
    this.latitude,
    this.longitude,
    required this.viewsCount,
    required this.favoritesCount,
    this.createdAt,
    this.updatedAt,
    this.images = const [],
  });

  factory UserListingModel.fromJson(Map<String, dynamic> json) {
    final imagesData = json['images'];

    return UserListingModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,

      userId: int.tryParse(json['user_id']?.toString() ?? '') ?? 0,

      categoryId: int.tryParse(json['category_id']?.toString() ?? '') ?? 0,

      typeId: int.tryParse(json['type_id']?.toString() ?? '') ?? 0,

      title: json['title']?.toString() ?? '',

      description: json['description']?.toString(),

      price: _parseDouble(json['price']),

      priceType: json['price_type']?.toString(),

      condition: json['condition']?.toString(),

      status: json['status']?.toString(),

      city: json['city']?.toString(),

      district: json['district']?.toString(),

      address: json['address']?.toString(),

      latitude: _parseDouble(json['latitude']),

      longitude: _parseDouble(json['longitude']),

      viewsCount: int.tryParse(json['views_count']?.toString() ?? '') ?? 0,

      favoritesCount:
          int.tryParse(json['favorites_count']?.toString() ?? '') ?? 0,

      createdAt: json['created_at']?.toString(),

      updatedAt: json['updated_at']?.toString(),

      images: imagesData is List
          ? imagesData
                .whereType<Map>()
                .map(
                  (image) => ListingImageModel.fromJson(
                    Map<String, dynamic>.from(image),
                  ),
                )
                .toList()
          : [],
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }
}
