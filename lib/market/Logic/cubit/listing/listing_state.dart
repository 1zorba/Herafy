 
 
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';

abstract class ListingState {
  const ListingState();
}

// ============================================================
// INITIAL
// ============================================================

class ListingInitial extends ListingState {
  const ListingInitial();
}

// ============================================================
// GET LISTINGS
// ============================================================

class ListingsLoading extends ListingState {
  const ListingsLoading();
}

class ListingsLoaded extends ListingState {
  final List<MarketListing> listings;

  const ListingsLoaded(
    this.listings,
  );
}

class ListingsEmpty extends ListingState {
  const ListingsEmpty();
}

class ListingsError extends ListingState {
  final String message;

  const ListingsError(
    this.message,
  );
}

// ============================================================
// CREATE LISTING
// ============================================================

class ListingCreating extends ListingState {
  final double progress;

  const ListingCreating({
    this.progress = 0,
  });
}

class ListingCreated extends ListingState {
  final MarketListing listing;

  const ListingCreated(
    this.listing,
  );
}

class ListingCreateError extends ListingState {
  final String message;

  const ListingCreateError(
    this.message,
  );
}

// ============================================================
// GET SINGLE LISTING
// ============================================================

class ListingDetailsLoading extends ListingState {
  const ListingDetailsLoading();
}

class ListingDetailsLoaded extends ListingState {
  final MarketListing listing;

  const ListingDetailsLoaded(
    this.listing,
  );
}

class ListingDetailsError extends ListingState {
  final String message;

  const ListingDetailsError(
    this.message,
  );
}
 
