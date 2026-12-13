import 'package:chatApp/market/data/models/listing_favorite_model.dart';
import 'package:chatApp/market/data/web/clients/Favorite/listing_favorite_web_service.dart';

class ListingFavoriteRepository {
  final ListingFavoriteWebService webService;

  ListingFavoriteRepository({required this.webService});

  Future<ListingFavoriteModel> addFavorite({required int listingId}) {
    return webService.addFavorite(listingId: listingId);
  }

  Future<void> removeFavorite({required int listingId}) {
    return webService.removeFavorite(listingId: listingId);
  }

  Future<List<ListingFavoriteModel>> getFavorites() {
    return webService.getFavorites();
  }

  Future<bool> isFavorite({required int listingId}) {
    return webService.isFavorite(listingId: listingId);
  }
}
