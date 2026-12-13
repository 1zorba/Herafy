import 'package:chatApp/market/data/models/listing/comments/listing_comments_mode.dart';
import 'package:chatApp/market/data/repositories/listings/comments/listing_comments_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'listing_comments_state.dart';

class ListingCommentsCubit extends Cubit<ListingCommentsState> {
  final ListingCommentsRepository repository;

  ListingCommentsCubit({required this.repository})
    : super(ListingCommentsInitial());

  // ============================================================
  // جلب تعليقات الإعلان
  // ============================================================

  Future<void> getListingComments(int listingId) async {
    emit(ListingCommentsLoading());

    try {
      final comments = await repository.getListingComments(listingId);

      emit(ListingCommentsSuccess(comments));
    } catch (e) {
      emit(ListingCommentsError(_errorMessage(e)));
    }
  }

  // ============================================================
  // إضافة تعليق
  // ============================================================

  Future<void> addComment({
    required int listingId,
    required String comments,
  }) async {
    final currentComments = _currentComments;

    emit(ListingCommentsActionLoading(currentComments));

    try {
      await repository.addComment(listingId: listingId, comments: comments);

      final updatedComments = await repository.getListingComments(listingId);

      emit(ListingCommentsSuccess(updatedComments));
    } catch (e) {
      emit(ListingCommentsError(_errorMessage(e)));

      emit(ListingCommentsSuccess(currentComments));
    }
  }

  // ============================================================
  // تعديل تعليق
  // ============================================================

  Future<void> updateComment({
    required int listingId,
    required int commentId,
    required String comments,
  }) async {
    final currentComments = _currentComments;

    emit(ListingCommentsActionLoading(currentComments));

    try {
      final updatedComment = await repository.updateComment(
        commentId: commentId,
        comments: comments,
      );

      final updatedList = currentComments.map((comment) {
        if (comment.id == commentId) {
          return updatedComment;
        }

        return comment;
      }).toList();

      emit(ListingCommentsSuccess(updatedList));
    } catch (e) {
      emit(ListingCommentsError(_errorMessage(e)));

      emit(ListingCommentsSuccess(currentComments));
    }
  }

  // ============================================================
  // حذف تعليق
  // ============================================================

  Future<void> deleteComment({required int commentId}) async {
    final currentComments = _currentComments;

    emit(ListingCommentsActionLoading(currentComments));

    try {
      await repository.deleteComment(commentId);

      final updatedList = currentComments
          .where((comment) => comment.id != commentId)
          .toList();

      emit(ListingCommentsSuccess(updatedList));
    } catch (e) {
      emit(ListingCommentsError(_errorMessage(e)));

      emit(ListingCommentsSuccess(currentComments));
    }
  }

  // ============================================================
  // الحصول على القائمة الحالية
  // ============================================================

  List<ListingCommentModel> get _currentComments {
    final state = this.state;

    if (state is ListingCommentsSuccess) {
      return List<ListingCommentModel>.from(state.comments);
    }

    if (state is ListingCommentsActionLoading) {
      return List<ListingCommentModel>.from(state.comments);
    }

    return [];
  }

  // ============================================================
  // معالجة الأخطاء
  // ============================================================

  String _errorMessage(Object error) {
    return error.toString();
  }
}
