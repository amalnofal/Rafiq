import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/arabic_numbers_formatter.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/animated_input_area.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_item.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_shimmer_item.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_state_banner.dart';
import 'package:rafiq/features/community/presentation/widgets/empty_comments_view.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class CommentsBottomSheet extends StatefulWidget {
  const CommentsBottomSheet({super.key});

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  ScrollController? _scrollController;

  bool _isEditing = false;
  CommentEntity? _commentToEdit;

  bool _isClosing = false;

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _showError(String errorKey) {
    showSnackBar(
      context,
      errorMessage(context, errorKey),
      isError: true,
    );
  }

  Future<void> _handleSend() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final cubit = context.read<CommentsCubit>();
    final user = context.read<ProfileCubit>().user;
    if (user == null) return;

    FocusScope.of(context).unfocus();

    if (_isEditing && _commentToEdit != null) {
      final errorKey = await cubit.edit(_commentToEdit!, text);
      if (!mounted) return;
      if (errorKey == null) {
        _resetState();
      } else {
        _showError(errorKey);
      }
    } else {
      _commentController.clear();

      if (_scrollController != null && _scrollController!.hasClients) {
        _scrollController!.jumpTo(0);
      }

      final errorKey = await cubit.add(text, user);
      if (errorKey != null && mounted) _showError(errorKey);
    }
  }

  Future<void> _deleteComment(CommentEntity comment) async {
    final errorKey = await context.read<CommentsCubit>().delete(comment);
    if (!mounted) return;

    if (errorKey == null) {
      showSnackBar(context, context.l10n.commentDeletedSuccessfully);
    } else {
      _showError(errorKey);
    }
  }

  void _resetState() {
    setState(() {
      _commentController.clear();
      _isEditing = false;
      _commentToEdit = null;
    });
  }

  void _showOptions(CommentEntity comment) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: SvgPicture.asset("assets/icons/edit.svg", width: 20.w),
                title: Text(context.l10n.editAction),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() {
                    _isEditing = true;
                    _commentToEdit = comment;
                    _commentController.text = comment.content;
                  });
                  _focusNode.requestFocus();
                },
              ),
              ListTile(
                leading: SvgPicture.asset(
                  "assets/icons/trash.svg",
                  width: 20.w,
                ),
                title: Text(
                  context.l10n.deleteAction,
                  style: const TextStyle(color: AppColors.kStatusError),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showDialog(
                    context: context,
                    builder: (dialogContext) => CustomInfoDialog(
                      title: context.l10n.deleteCommentTitle,
                      description: context.l10n.deleteCommentMessage,
                      confirmBtnText: context.l10n.deleteAction,
                      mainColor: AppColors.kStatusError,
                      onConfirm: () {
                        Navigator.pop(dialogContext);
                        _deleteComment(comment);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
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
                                ? () => _showOptions(comment)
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
                  if (_isEditing)
                    CommentStatusBanner(
                      text: context.l10n.editingCommentHint,
                      onCancel: _resetState,
                    ),
                  AnimatedInputArea(
                    controller: _commentController,
                    focusNode: _focusNode,
                    maxLines: 3,
                    hintText: context.l10n.writeCommentHint,
                    textDirection:
                        ArabicToEnglishNumbersFormatter.getTextDirection(
                          _commentController.text,
                        ),
                    onChanged: (text) => setState(() {}),
                    onSend: _handleSend,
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
