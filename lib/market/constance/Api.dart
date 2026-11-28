class MarketApi {
  // عنوان السيرفر الأساسي
  // static const String serverUrl = 'http://192.168.125.72:8000';
  static const String serverUrl = 'http://192.168.19.72:8000';

  // عنوان API
  static const String baseUrl = '$serverUrl/api';

  // Categories
  static const String categories = '$baseUrl/market/categories';

  static String category(int id) {
    return '$categories/$id';
  }

  static const String categoriesImages = '$serverUrl/storage/market/categories';

  // Types
  static const String types = '$baseUrl/market/types';

  static String type(int id) {
    return '$types/$id';
  }
}
