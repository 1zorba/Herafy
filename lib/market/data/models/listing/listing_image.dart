class ListingImage {
  final int id;
  final int listingId;
  final String? image;
  final String? imageUrl;
  final int sortOrder;

  const ListingImage({
    required this.id,
    required this.listingId,
    this.image,
    this.imageUrl,
    required this.sortOrder,
  });

  factory ListingImage.fromJson(Map<String, dynamic> json) {
    return ListingImage(
      id: _parseInt(json['id']),
      listingId: _parseInt(json['listing_id']),
      image: json['image']?.toString(),
      imageUrl: json['image_url']?.toString(),
      sortOrder: _parseInt(json['sort_order']),
    );
  }

  /// المسار الفعلي للصورة.
  ///
  /// يدعم:
  /// image
  /// image_url
  String? get path {
    final first = image;

    if (first != null && first.trim().isNotEmpty) {
      return first;
    }

    final second = imageUrl;

    if (second != null && second.trim().isNotEmpty) {
      return second;
    }

    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'listing_id': listingId,
      'image': image,
      'image_url': imageUrl,
      'sort_order': sortOrder,
    };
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
}
