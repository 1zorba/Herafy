import 'package:chatApp/market/data/models/listing_favorite_model.dart';

abstract class ListingFavoriteState {}

class ListingFavoriteInitial extends ListingFavoriteState {}

// ============================================================
// Add
// ============================================================

class ListingFavoriteAddLoading extends ListingFavoriteState {}

class ListingFavoriteAddSuccess extends ListingFavoriteState {
  final ListingFavoriteModel favorite;

  ListingFavoriteAddSuccess({required this.favorite});
}

class ListingFavoriteAddError extends ListingFavoriteState {
  final String message;

  ListingFavoriteAddError({required this.message});
}

// ============================================================
// Remove
// ============================================================

class ListingFavoriteRemoveLoading extends ListingFavoriteState {}

class ListingFavoriteRemoveSuccess extends ListingFavoriteState {}

class ListingFavoriteRemoveError extends ListingFavoriteState {
  final String message;

  ListingFavoriteRemoveError({required this.message});
}

// ============================================================
// Get Favorites
// ============================================================

class ListingFavoritesLoading extends ListingFavoriteState {}

class ListingFavoritesSuccess extends ListingFavoriteState {
  final List<ListingFavoriteModel> favorites;

  ListingFavoritesSuccess({required this.favorites});
}

class ListingFavoritesError extends ListingFavoriteState {
  final String message;

  ListingFavoritesError({required this.message});
}

// ============================================================
// Favorite Status
// ============================================================

class ListingFavoriteStatusLoading extends ListingFavoriteState {}

class ListingFavoriteStatusSuccess extends ListingFavoriteState {
  final bool isFavorite;

  ListingFavoriteStatusSuccess({required this.isFavorite});
}

class ListingFavoriteStatusError extends ListingFavoriteState {
  final String message;

  ListingFavoriteStatusError({required this.message});
}
