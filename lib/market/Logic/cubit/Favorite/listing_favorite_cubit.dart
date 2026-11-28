import 'package:chatApp/market/Logic/cubit/Favorite/listing_favorite_state.dart';
import 'package:chatApp/market/data/repositories/Favorite/listing_favorite_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ListingFavoriteCubit extends Cubit<ListingFavoriteState> {
  final ListingFavoriteRepository repository;

  ListingFavoriteCubit({required this.repository})
    : super(ListingFavoriteInitial());

  // ============================================================
  //                       Add favorite
  // ============================================================
  Future<void> addFavorite({required int listingId}) async {
    emit(ListingFavoriteAddLoading());

    try {
      final favorite = await repository.addFavorite(listingId: listingId);

      isFavorite = true;

      emit(ListingFavoriteAddSuccess(favorite: favorite));
    } catch (e) {
      emit(ListingFavoriteAddError(message: _cleanError(e)));
    }
  }
  // ============================================================
  // Remove
  // ============================================================

  Future<void> removeFavorite({required int listingId}) async {
    emit(ListingFavoriteRemoveLoading());

    try {
      await repository.removeFavorite(listingId: listingId);

      // تحديث الحالة المحلية بعد نجاح الحذف
      isFavorite = false;

      emit(ListingFavoriteRemoveSuccess());
    } catch (e) {
      emit(ListingFavoriteRemoveError(message: _cleanError(e)));
    }
  }
  // ============================================================
  // Get Favorites
  // ============================================================

  Future<void> getFavorites() async {
    emit(ListingFavoritesLoading());

    try {
      final favorites = await repository.getFavorites();

      emit(ListingFavoritesSuccess(favorites: favorites));
    } catch (e) {
      emit(ListingFavoritesError(message: _cleanError(e)));
    }
  }

  // ============================================================
  // Check Status
  // ============================================================
  bool isFavorite = false;
  Future<void> checkFavoriteStatus({required int listingId}) async {
    emit(ListingFavoriteStatusLoading());

    try {
      final result = await repository.isFavorite(listingId: listingId);

      isFavorite = result;

      emit(ListingFavoriteStatusSuccess(isFavorite: result));
    } catch (e) {
      emit(ListingFavoriteStatusError(message: _cleanError(e)));
    }
  }

  String _cleanError(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }
}
