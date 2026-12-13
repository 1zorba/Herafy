import 'dart:io';

import 'package:chatApp/market/Logic/cubit/listing/listing_state.dart';
import 'package:chatApp/market/data/repositories/listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ListingCubit extends Cubit<ListingState> {
  final ListingRepository repository;

  ListingCubit({required this.repository}) : super(const ListingInitial());

  // ==========================================================
  // GET LISTINGS
  // ==========================================================

  Future<void> loadListings({
    int? categoryId,
    int? typeId,
    int page = 1,
  }) async {
    emit(const ListingsLoading());

    try {
      final listings = await repository.getListings(
        categoryId: categoryId,
        typeId: typeId,
        page: page,
      );

      if (listings.isEmpty) {
        emit(const ListingsEmpty());
        return;
      }

      emit(ListingsLoaded(listings));
    } catch (e) {
      emit(ListingsError(_cleanError(e)));
    }
  }

  // ==========================================================
  // GET SINGLE LISTING
  // ==========================================================

  Future<void> loadListingDetails(int listingId) async {
    emit(const ListingDetailsLoading());

    try {
      final listing = await repository.getListing(listingId);

      emit(ListingDetailsLoaded(listing));
    } catch (e) {
      emit(ListingDetailsError(_cleanError(e)));
    }
  }

  // ==========================================================
  // REFRESH
  // ==========================================================

  Future<void> refreshListings({int? categoryId, int? typeId}) async {
    await loadListings(categoryId: categoryId, typeId: typeId, page: 1);
  }

  // ==========================================================
  // CREATE LISTING
  // ==========================================================

  Future<void> createListing({
    required int categoryId,
    required int typeId,
    required String title,
    String? description,
    double? price,
    String? priceType,
    String? condition,
    String? city,
    String? district,
    String? address,
    double? lat,
    double? lng,
    List<File> images = const [],
  }) async {
    emit(const ListingCreating(progress: 0.10));

    try {
      // ------------------------------------------------------
      // إنشاء الإعلان
      // ------------------------------------------------------

      final listing = await repository.createListing(
        categoryId: categoryId,
        typeId: typeId,
        title: title,
        description: description,
        price: price,
        priceType: priceType,
        condition: condition,
        city: city,
        district: district,
        address: address,
        lat: lat,
        lng: lng,
      );

      emit(const ListingCreating(progress: 0.60));

      // ------------------------------------------------------
      // رفع الصور
      // ------------------------------------------------------

      if (images.isNotEmpty) {
        await repository.uploadImages(listingId: listing.id, images: images);
      }

      emit(const ListingCreating(progress: 0.95));

      // ------------------------------------------------------
      // نجاح
      // ------------------------------------------------------

      emit(ListingCreated(listing));
    } catch (e) {
      emit(ListingCreateError(_cleanError(e)));
    }
  }

  // ==========================================================
  // ERROR CLEAN
  // ==========================================================

  String _cleanError(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception:')) {
      return message.substring('Exception:'.length).trim();
    }

    return message;
  }
}
