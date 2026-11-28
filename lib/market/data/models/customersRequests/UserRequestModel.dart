
// ============================================================
// User
// ============================================================

class UserRequestModel {
  final int id;
  final String? name;
  final String? email;
  final dynamic phone;
  final String? image;
  final String? imageUrl;
  final String? role;
  final int? jobId;
  final String? profession;

  final double? latitude;
  final double? longitude;
  final String? address;

  final String? fcmToken;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserRequestModel({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.image,
    this.imageUrl,
    this.role,
    this.jobId,
    this.profession,
    this.latitude,
    this.longitude,
    this.address,
    this.fcmToken,
    this.createdAt,
    this.updatedAt,
  });

  factory UserRequestModel.fromJson(Map<String, dynamic> json) {
    return UserRequestModel(
      id: _toInt(json['id']),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone'],
      image: json['image']?.toString(),
      imageUrl: json['image_url']?.toString(),
      role: json['role']?.toString(),
      jobId: json['job_id'] == null ? null : _toInt(json['job_id']),
      profession: json['profession']?.toString(),

      latitude: json['latitude'] == null ? null : _toDouble(json['latitude']),

      longitude: json['longitude'] == null
          ? null
          : _toDouble(json['longitude']),

      address: json['address']?.toString(),

      fcmToken: json['fcm_token']?.toString(),

      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'image': image,
      'image_url': imageUrl,
      'role': role,
      'job_id': jobId,
      'profession': profession,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'fcm_token': fcmToken,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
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

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
