class ListingCommentUser {
  final int id;
  final String name;
  final String? image;

  ListingCommentUser({required this.id, required this.name, this.image});

  factory ListingCommentUser.fromJson(Map<String, dynamic> json) {
    return ListingCommentUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'مستخدم',
      image: json['image_url']?.toString(),
    );
  }
}

class ListingCommentModel {
  final int id;
  final int userId;
  final int listingId;
  final String comments;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ListingCommentUser? user;

  ListingCommentModel({
    required this.id,
    required this.userId,
    required this.listingId,
    required this.comments,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory ListingCommentModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return ListingCommentModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      listingId: json['listing_id'] ?? 0,
      comments: json['comments'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      user: userJson is Map<String, dynamic>
          ? ListingCommentUser.fromJson(userJson)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'listing_id': listingId,
      'comments': comments,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'Users': user == null
          ? null
          : {'id': user!.id, 'name': user!.name, 'image': user!.image},
    };
  }

  ListingCommentModel copyWith({
    int? id,
    int? userId,
    int? listingId,
    String? comments,
    DateTime? createdAt,
    DateTime? updatedAt,
    ListingCommentUser? user,
  }) {
    return ListingCommentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      listingId: listingId ?? this.listingId,
      comments: comments ?? this.comments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
    );
  }
}
