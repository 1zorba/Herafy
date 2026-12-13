import 'package:chatApp/market/data/models/listing/user_listing_model.dart';
 
abstract class UserListingState {}

class UserListingInitial extends UserListingState {}

// ============================================================
// Loading
// ============================================================

class UserListingLoading extends UserListingState {}

// ============================================================
// Loading Action
// ============================================================

class UserListingActionLoading extends UserListingState {
  final int listingId;

  UserListingActionLoading({required this.listingId});
}

// ============================================================
// Get Success
// ============================================================

class UserListingSuccess extends UserListingState {
  final List<UserListingModel> listings;

  UserListingSuccess({required this.listings});
}

// ============================================================
// Action Success
// ============================================================

class UserListingActionSuccess extends UserListingState {
  final String message;

  UserListingActionSuccess({required this.message});
}

// ============================================================
// Error
// ============================================================

class UserListingError extends UserListingState {
  final String message;

  UserListingError({required this.message});
}
