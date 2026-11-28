import 'package:chatApp/market/Logic/cubit/clients/get_all_user_listing_state.dart';
import 'package:chatApp/market/data/repositories/clients/get_all_user_listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserListingCubit extends Cubit<UserListingState> {
  final UserListingRepository repository;

  UserListingCubit({required this.repository}) : super(UserListingInitial());

  // ============================================================
  // GET ALL
  // ============================================================

  Future<void> getAllUserListings() async {
    emit(UserListingLoading());

    try {
      final listings = await repository.getAllUserListings();

      emit(UserListingSuccess(listings: listings));
    } catch (e) {
      emit(
        UserListingError(message: e.toString().replaceFirst('Exception: ', '')),
      );
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> refreshListings() async {
    await getAllUserListings();
  }

  // ============================================================
  // UPDATE
  // ============================================================

  Future<bool> updateListing({
    required int listingId,
    required Map<String, dynamic> data,
  }) async {
    emit(UserListingActionLoading(listingId: listingId));

    try {
      await repository.updateListing(listingId: listingId, data: data);

      emit(UserListingActionSuccess(message: 'تم تعديل الإعلان بنجاح.'));

      await getAllUserListings();

      return true;
    } catch (e) {
      emit(
        UserListingError(message: e.toString().replaceFirst('Exception: ', '')),
      );

      return false;
    }
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<bool> deleteListing({required int listingId}) async {
    emit(UserListingActionLoading(listingId: listingId));

    try {
      await repository.deleteListing(listingId: listingId);

      emit(UserListingActionSuccess(message: 'تم حذف الإعلان بنجاح.'));

      await getAllUserListings();

      return true;
    } catch (e) {
      emit(
        UserListingError(message: e.toString().replaceFirst('Exception: ', '')),
      );

      return false;
    }
  }
}
