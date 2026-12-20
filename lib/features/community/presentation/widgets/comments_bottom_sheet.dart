import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_composer.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_item.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_options.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_shimmer_item.dart';
import 'package:rafiq/features/community/presentation/widgets/empty_comments_view.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class CommentsBottomSheet extends StatefulWidget {
  const CommentsBottomSheet({super.key});

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  ScrollController? _scrollController;

  final GlobalKey<CommentComposerState> _composerKey = GlobalKey();
  bool _isClosing = false;

  void _scrollToTop() {
    final controller = _scrollController;
    if (controller != null && controller.hasClients) controller.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CommentsCubit>().state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
            },
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),

          // Comments list (draggable)
          NotificationListener<DraggableScrollableNotification>(
            onNotification: (notification) {
              // Close safely when the sheet is dragged down to the minimum
              if (notification.extent <= notification.minExtent + 0.02 &&
                  !_isClosing) {
                _isClosing = true;
                Future.microtask(() {
                  if (context.mounted && Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                });
              }
              return false;
            },
            child: DraggableScrollableSheet(
              initialChildSize: 0.95,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              snap: true,
              builder: (context, scrollController) {
                _scrollController = scrollController;
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20.r),
                    ),
                  ),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification scrollInfo) {
                      // Pagination
                      if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 50) {
                        context.read<CommentsCubit>().loadMore();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      controller: scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(bottom: 120.h),
                      itemCount:
                          1 +
                          state.comments.length +
                          (state.isFetchingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        // A. Drag handle and loading state
                        if (index == 0) {
                          return Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: Container(
                                  width: 40.w,
                                  height: 4.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.kNeutral300,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                ),
                              ),
                              if (state.isLoading)
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: 6,
                                  itemBuilder: (context, _) =>
                                      const CommentShimmerItem(),
                                ),
                              if (!state.isLoading &&
                                  state.comments.isEmpty &&
                                  state.errorKey != null)
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.4,
                                  child: ErrorStateView(
                                    errorKey: state.errorKey,
                                    onRetry: () =>
                                        context.read<CommentsCubit>().load(),
                                  ),
                                )
                              else if (!state.isLoading &&
                                  state.comments.isEmpty)
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.4,
                                  child: const EmptyCommentsView(),
                                ),
                            ],
                          );
                        }

                        // B. Comments
                        final commentIndex = index - 1;
                        if (commentIndex < state.comments.length) {
                          final comment = state.comments[commentIndex];
                          return CommentItem(
                            comment: comment,
                            onLongPress: comment.isMine
                                ? () => showCommentOptions(
                                    context,
                                    comment,
                                    onEdit: () => _composerKey.currentState
                                        ?.startEdit(comment),
                                  )
                                : null,
                          );
                        }

                        // C. Load-more indicator
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          // Input field fixed at the bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Theme.of(context).cardColor,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Divider(height: 1),
                  CommentComposer(
                    key: _composerKey,
                    onNewComment: _scrollToTop,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
