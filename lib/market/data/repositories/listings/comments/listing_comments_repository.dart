import 'package:chatApp/market/data/models/listing/comments/listing_comments_mode.dart';
import 'package:chatApp/market/data/web/listings/comments/listing_comments_web_service.dart';

 
class ListingCommentsRepository {
  final ListingCommentsWebService webService;

  ListingCommentsRepository({
    required this.webService,
  });

  // ============================================================
  // إضافة
  // ============================================================

  Future<ListingCommentModel> addComment({
    required int listingId,
    required String comments,
  }) {
    return webService.addComment(
      listingId: listingId,
      comments: comments,
    );
  }

  // ============================================================
  // جلب تعليقات الإعلان
  // ============================================================

  Future<List<ListingCommentModel>> getListingComments(
    int listingId,
  ) {
    return webService.getListingComments(
      listingId,
    );
  }

  // ============================================================
  // جلب تعليقاتي
  // ============================================================

  Future<List<ListingCommentModel>> getMyComments() {
    return webService.getMyComments();
  }

  // ============================================================
  // تعديل
  // ============================================================

  Future<ListingCommentModel> updateComment({
    required int commentId,
    required String comments,
  }) {
    return webService.updateComment(
      commentId: commentId,
      comments: comments,
    );
  }

  // ============================================================
  // حذف
  // ============================================================

  Future<void> deleteComment(
    int commentId,
  ) {
    return webService.deleteComment(
      commentId,
    );
  }
}