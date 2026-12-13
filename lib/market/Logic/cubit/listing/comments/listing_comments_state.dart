import 'package:chatApp/market/data/models/listing/comments/listing_comments_mode.dart';

 
abstract class ListingCommentsState {}

class ListingCommentsInitial
    extends ListingCommentsState {}

class ListingCommentsLoading
    extends ListingCommentsState {}

class ListingCommentsSuccess
    extends ListingCommentsState {
  final List<ListingCommentModel> comments;

  ListingCommentsSuccess(this.comments);
}

class ListingCommentsActionLoading
    extends ListingCommentsState {
  final List<ListingCommentModel> comments;

  ListingCommentsActionLoading(
    this.comments,
  );
}

class ListingCommentsError
    extends ListingCommentsState {
  final String message;

  ListingCommentsError(this.message);
}