class AnalyticsModel {
  final AnalyticsOverview overview;
  final List<AnalyticsItem> usersDistribution;
  final List<AnalyticsItem> listingsDistribution;
  final List<AnalyticsItem> requestsDistribution;
  final List<AnalyticsCategory> topCategories;
  final List<AnalyticsGrowth> usersGrowth;
  final List<AnalyticsGrowth> listingsGrowth;

  AnalyticsModel({
    required this.overview,
    required this.usersDistribution,
    required this.listingsDistribution,
    required this.requestsDistribution,
    required this.topCategories,
    required this.usersGrowth,
    required this.listingsGrowth,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsModel(
      overview: AnalyticsOverview.fromJson(json['overview'] ?? {}),
      usersDistribution: _parseItems(json['users_distribution']),
      listingsDistribution: _parseItems(json['listings_distribution']),
      requestsDistribution: _parseItems(json['requests_distribution']),
      topCategories: (json['top_categories'] as List? ?? [])
          .map((e) => AnalyticsCategory.fromJson(e))
          .toList(),
      usersGrowth: _parseGrowth(json['users_growth']),
      listingsGrowth: _parseGrowth(json['listings_growth']),
    );
  }

  static List<AnalyticsItem> _parseItems(dynamic data) {
    return (data as List? ?? []).map((e) => AnalyticsItem.fromJson(e)).toList();
  }

  static List<AnalyticsGrowth> _parseGrowth(dynamic data) {
    return (data as List? ?? [])
        .map((e) => AnalyticsGrowth.fromJson(e))
        .toList();
  }
}

class AnalyticsOverview {
  final int totalUsers;
  final int newUsers;
  final int totalListings;
  final int activeListings;
  final int totalViews;
  final int totalFavorites;
  final int totalComments;
  final int totalRequests;
  final int newRequests;

  AnalyticsOverview({
    required this.totalUsers,
    required this.newUsers,
    required this.totalListings,
    required this.activeListings,
    required this.totalViews,
    required this.totalFavorites,
    required this.totalComments,
    required this.totalRequests,
    required this.newRequests,
  });

  factory AnalyticsOverview.fromJson(Map<String, dynamic> json) {
    int read(String key) => int.tryParse('${json[key] ?? 0}') ?? 0;

    return AnalyticsOverview(
      totalUsers: read('total_users'),
      newUsers: read('new_users'),
      totalListings: read('total_listings'),
      activeListings: read('active_listings'),
      totalViews: read('total_views'),
      totalFavorites: read('total_favorites'),
      totalComments: read('total_comments'),
      totalRequests: read('total_requests'),
      newRequests: read('new_requests'),
    );
  }
}

class AnalyticsItem {
  final String name;
  final int count;

  AnalyticsItem({required this.name, required this.count});

  factory AnalyticsItem.fromJson(Map<String, dynamic> json) {
    return AnalyticsItem(
      name: '${json['role'] ?? json['status'] ?? json['name'] ?? 'غير محدد'}',
      count: int.tryParse('${json['total'] ?? json['count'] ?? 0}') ?? 0,
    );
  }
}

class AnalyticsCategory {
  final int id;
  final String name;
  final int listingsCount;

  AnalyticsCategory({
    required this.id,
    required this.name,
    required this.listingsCount,
  });

  factory AnalyticsCategory.fromJson(Map<String, dynamic> json) {
    return AnalyticsCategory(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      name: '${json['name'] ?? 'غير معروف'}',
      listingsCount: int.tryParse('${json['listings_count'] ?? 0}') ?? 0,
    );
  }
}

class AnalyticsGrowth {
  final String label;
  final int total;

  AnalyticsGrowth({required this.label, required this.total});

  factory AnalyticsGrowth.fromJson(Map<String, dynamic> json) {
    return AnalyticsGrowth(
      label: '${json['label'] ?? ''}',
      total: int.tryParse('${json['total'] ?? 0}') ?? 0,
    );
  }
}
