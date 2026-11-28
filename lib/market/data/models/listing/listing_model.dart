class ListingModel {
  final int id;
  final int userId;
  final int categoryId;
  final int typeId;

  final String title;
  final String description;

  final double price;
  final String priceType;
  final String condition;
  final String status;

  final String? city;
  final String? district;
  final String? address;

  final double? latitude;
  final double? longitude;

  final int viewsCount;
  final int favoritesCount;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  ListingModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.typeId,
    required this.title,
    required this.description,
    required this.price,
    required this.priceType,
    required this.condition,
    required this.status,
    this.city,
    this.district,
    this.address,
    this.latitude,
    this.longitude,
    required this.viewsCount,
    required this.favoritesCount,
    this.createdAt,
    this.updatedAt,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    return ListingModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      categoryId: int.tryParse(json['category_id'].toString()) ?? 0,
      typeId: int.tryParse(json['type_id'].toString()) ?? 0,

      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',

      price: double.tryParse(json['price'].toString()) ?? 0.0,

      priceType: json['price_type']?.toString() ?? '',
      condition: json['condition']?.toString() ?? '',
      status: json['status']?.toString() ?? '',

      city: json['city']?.toString(),
      district: json['district']?.toString(),
      address: json['address']?.toString(),

      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,

      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,

      viewsCount: int.tryParse(json['views_count'].toString()) ?? 0,

      favoritesCount: int.tryParse(json['favorites_count'].toString()) ?? 0,

      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,

      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}
