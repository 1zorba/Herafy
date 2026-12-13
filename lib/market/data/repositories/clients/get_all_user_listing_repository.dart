 
import 'package:chatApp/market/data/models/listing/user_listing_model.dart';
import 'package:chatApp/market/data/web/listings/get_all_user_listing_web_service.dart';

class UserListingRepository {
  final UserListingWebService webService;

  UserListingRepository({required this.webService});

  // ============================================================
  // GET
  // ============================================================

  Future<List<UserListingModel>> getAllUserListings() async {
    final response = await webService.getAllUserListings();

    return response
        .map(
          (item) => UserListingModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  // ============================================================
  // UPDATE
  // ============================================================

  Future<void> updateListing({
    required int listingId,
    required Map<String, dynamic> data,
  }) async {
    await webService.updateListing(listingId: listingId, data: data);
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> deleteListing({required int listingId}) async {
    await webService.deleteListing(listingId: listingId);
  }
}
