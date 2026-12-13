class MarketType {
  final int id;
  final int categoryId;
  final String name;
  final String? slug;
  final String? description;
  final String? image;
  final String? icon;
  final int sortOrder;
  final bool isActive;
  final String? categoryName;

  const MarketType({
    required this.id,
    required this.categoryId,
    required this.name,
    this.slug,
    this.description,
    this.image,
    this.icon,
    required this.sortOrder,
    required this.isActive,
    this.categoryName,
  });

  factory MarketType.fromJson(Map<String, dynamic> json) {
    final category = json['category'];

    return MarketType(
      id: _parseInt(json['id']),
      categoryId: _parseInt(json['category_id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      icon: json['icon']?.toString(),
      sortOrder: _parseInt(json['sort_order']),
      isActive: _parseBool(json['is_active']),
      categoryName: category is Map<String, dynamic>
          ? category['name']?.toString()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'slug': slug,
      'description': description,
      'image': image,
      'icon': icon,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }

  // ============================================================
  // تحويل أي قيمة إلى int
  // ============================================================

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

    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }

  // ============================================================
  // تحويل أي قيمة إلى bool
  // ============================================================

  static bool _parseBool(dynamic value) {
    if (value == true) {
      return true;
    }

    if (value == false) {
      return false;
    }

    if (value == 1) {
      return true;
    }

    if (value == 0) {
      return false;
    }

    if (value is String) {
      final normalized = value.toLowerCase().trim();

      return normalized == '1' || normalized == 'true' || normalized == 'yes';
    }

    return false;
  }
}
