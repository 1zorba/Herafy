import 'dart:ui';

import 'package:chatApp/market/presentation/home/widget/listings/comments/listing_comment_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:chatApp/market/Logic/cubit/listing/comments/listing_comments_cubit.dart';
import 'package:chatApp/market/Logic/cubit/listing/comments/listing_comments_state.dart';
import 'package:chatApp/market/data/repositories/listings/comments/listing_comments_repository.dart';
import 'package:chatApp/market/data/web/listings/comments/listing_comments_web_service.dart';

class ListingCommentsBottomSheet extends StatefulWidget {
  final int listingId;
  final String listingTitle;
  final String baseUrl;
  final String token;

  const ListingCommentsBottomSheet({
    super.key,
    required this.listingId,
    required this.listingTitle,
    required this.baseUrl,
    required this.token,
  });

  @override
  State<ListingCommentsBottomSheet> createState() =>
      _ListingCommentsBottomSheetState();
}

class _ListingCommentsBottomSheetState
    extends State<ListingCommentsBottomSheet> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendComment(BuildContext context) {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      _focusNode.requestFocus();
      return;
    }

    context.read<ListingCommentsCubit>().addComment(
      listingId: widget.listingId,
      comments: text,
    );

    _controller.clear();
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ListingCommentsCubit(
        repository: ListingCommentsRepository(
          webService: ListingCommentsWebService(
            baseUrl: widget.baseUrl,
            token: widget.token,
          ),
        ),
      )..getListingComments(widget.listingId),
      child: _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          height: MediaQuery.of(context).size.height * .78,
          decoration: const BoxDecoration(
            color: Color(0xFF080C14),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Stack(
            children: [
              _background(),

              Column(
                children: [
                  _header(context),

                  Expanded(
                    child:
                        BlocConsumer<
                          ListingCommentsCubit,
                          ListingCommentsState
                        >(
                          listener: (context, state) {
                            if (state is ListingCommentsError) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(state.message),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: const Color(0xFF1E293B),
                                ),
                              );
                            }
                          },
                          builder: (context, state) {
                            if (state is ListingCommentsLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF38BDF8),
                                ),
                              );
                            }

                            if (state is ListingCommentsError) {
                              return _errorView(context);
                            }

                            final comments = _getComments(state);

                            if (comments.isEmpty) {
                              return _emptyView();
                            }

                            return RefreshIndicator(
                              color: const Color(0xFF38BDF8),
                              backgroundColor: const Color(0xFF111827),
                              onRefresh: () async {
                                await context
                                    .read<ListingCommentsCubit>()
                                    .getListingComments(widget.listingId);
                              },
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  18,
                                ),
                                itemCount: comments.length,
                                itemBuilder: (context, index) {
                                  return ListingCommentTile(
                                    comment: comments[index],
                                  );
                                },
                              ),
                            );
                          },
                        ),
                  ),

                  _inputArea(context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List _getComments(ListingCommentsState state) {
    if (state is ListingCommentsSuccess) {
      return state.comments;
    }

    if (state is ListingCommentsActionLoading) {
      return state.comments;
    }

    return [];
  }

  Widget _background() {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF38BDF8).withOpacity(.055),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6366F1).withOpacity(.045),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.18),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withOpacity(.15),
                  ),
                ),
                child: const Icon(
                  Iconsax.message,
                  color: Color(0xFF38BDF8),
                  size: 21,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'التعليقات',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      widget.listingTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(.05),
                ),
                icon: const Icon(
                  Iconsax.close_circle,
                  color: Color(0xFF94A3B8),
                  size: 21,
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Divider(height: 1, color: Colors.white.withOpacity(.06)),
        ],
      ),
    );
  }

  Widget _inputArea(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0B111C).withOpacity(.96),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(.06))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: 48,
                  maxHeight: 120,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.055),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(.07)),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: const InputDecoration(
                    hintText: 'اكتب تعليقك...',
                    hintStyle: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 9),

            BlocBuilder<ListingCommentsCubit, ListingCommentsState>(
              builder: (context, state) {
                final loading = state is ListingCommentsActionLoading;

                return GestureDetector(
                  onTap: loading ? null : () => _sendComment(context),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: loading
                          ? const Color(0xFF38BDF8).withOpacity(.25)
                          : const Color(0xFF38BDF8),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: loading
                          ? null
                          : [
                              BoxShadow(
                                color: const Color(0xFF38BDF8).withOpacity(.18),
                                blurRadius: 15,
                                spreadRadius: 1,
                              ),
                            ],
                    ),
                    child: loading
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Iconsax.send_2,
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF38BDF8).withOpacity(.07),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withOpacity(.12),
                ),
              ),
              child: const Icon(
                Iconsax.message_remove,
                color: Color(0xFF38BDF8),
                size: 31,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'لا توجد تعليقات بعد',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'كن أول شخص يشارك رأيه في هذا الإعلان',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.warning_2, color: Color(0xFFF43F5E), size: 42),

            const SizedBox(height: 14),

            const Text(
              'حدث خطأ أثناء جلب التعليقات',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () {
                context.read<ListingCommentsCubit>().getListingComments(
                  widget.listingId,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF38BDF8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Iconsax.refresh, size: 18),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
