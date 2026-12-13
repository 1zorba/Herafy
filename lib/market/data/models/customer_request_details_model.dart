class CustomerRequestDetailsModel {
  final int id;

  final int customerId;
  final int sellerId;
  final int listingId;

  final int quantity;
  final double unitPrice;
  final double totalPrice;

  final String status;

  final String? city;
  final String? district;
  final String? address;

  final double? lat;
  final double? lng;

  final String? notes;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final CustomerInfo? customer;
  final SellerInfo? seller;
  final ListingInfo? listing;

  CustomerRequestDetailsModel({
    required this.id,
    required this.customerId,
    required this.sellerId,
    required this.listingId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
    this.city,
    this.district,
    this.address,
    this.lat,
    this.lng,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.customer,
    this.seller,
    this.listing,
  });

  factory CustomerRequestDetailsModel.fromJson(Map<String, dynamic> json) {
    return CustomerRequestDetailsModel(
      id: _toInt(json['id']),

      customerId: _toInt(json['customer_id']),
      sellerId: _toInt(json['seller_id']),
      listingId: _toInt(json['listing_id']),

      quantity: _toInt(json['quantity']),

      unitPrice: _toDouble(json['unit_price']),

      totalPrice: _toDouble(json['total_price']),

      status: json['status']?.toString() ?? 'pending',

      city: json['city']?.toString(),
      district: json['district']?.toString(),
      address: json['address']?.toString(),

      lat: json['lat'] == null ? null : _toDouble(json['lat']),

      lng: json['lng'] == null ? null : _toDouble(json['lng']),

      notes: json['notes']?.toString(),

      createdAt: _parseDate(json['created_at']),

      updatedAt: _parseDate(json['updated_at']),

      customer: json['customer'] is Map
          ? CustomerInfo.fromJson(Map<String, dynamic>.from(json['customer']))
          : null,

      seller: json['seller'] is Map
          ? SellerInfo.fromJson(Map<String, dynamic>.from(json['seller']))
          : null,

      listing: json['listing'] is Map
          ? ListingInfo.fromJson(Map<String, dynamic>.from(json['listing']))
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}

// ======================================================
// Customer
// ======================================================

class CustomerInfo {
  final int? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? image;

  CustomerInfo({this.id, this.name, this.phone, this.email, this.image});

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    return CustomerInfo(
      id: _toIntNullable(json['id']),

      name: json['name']?.toString(),

      phone: json['phone']?.toString(),

      email: json['email']?.toString(),

      image: _image(json),
    );
  }
}

// ======================================================
// Seller
// ======================================================

class SellerInfo {
  final int? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? image;

  SellerInfo({this.id, this.name, this.phone, this.email, this.image});

  factory SellerInfo.fromJson(Map<String, dynamic> json) {
    return SellerInfo(
      id: _toIntNullable(json['id']),

      name: json['name']?.toString(),

      phone: json['phone']?.toString(),

      email: json['email']?.toString(),

      image: _image(json),
    );
  }
}

// ======================================================
// Listing
// ======================================================

class ListingInfo {
  final int? id;

  final String? title;
  final String? name;
  final String? description;

  final double? price;

  final String? image;
  final String? imageUrl;

  ListingInfo({
    this.id,
    this.title,
    this.name,
    this.description,
    this.price,
    this.image,
    this.imageUrl,
  });

  factory ListingInfo.fromJson(Map<String, dynamic> json) {
    return ListingInfo(
      id: _toIntNullable(json['id']),

      title: json['title']?.toString(),

      name: json['name']?.toString(),

      description: json['description']?.toString(),

      price: _toDoubleNullable(json['price']),

      image: json['image']?.toString(),

      imageUrl: json['image_url']?.toString(),
    );
  }

  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) {
      return title!;
    }

    if (name != null && name!.trim().isNotEmpty) {
      return name!;
    }

    return 'إعلان بدون عنوان';
  }

  String? get displayImage {
    if (image != null && image!.trim().isNotEmpty) {
      return image;
    }

    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      return imageUrl;
    }

    return null;
  }
}

// ======================================================
// Helpers
// ======================================================

int? _toIntNullable(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  return int.tryParse(value.toString());
}

double? _toDoubleNullable(dynamic value) {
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

String? _image(Map<String, dynamic> json) {
  return json['image']?.toString() ??
      json['image_url']?.toString() ??
      json['profile_image']?.toString() ??
      json['avatar']?.toString();
}
