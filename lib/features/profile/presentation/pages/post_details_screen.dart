import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/arabic_numbers_formatter.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/animated_input_area.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/post_item.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_item.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_state_banner.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PostDetailsScreen extends StatefulWidget {
  final PostEntity post;

  const PostDetailsScreen({super.key, required this.post});

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late PostEntity _currentPost;
  late final CommentsCubit _commentsCubit;
  bool _isLoadingDetails = false;

  bool _isEditing = false;
  CommentEntity? _commentToEdit;

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
    _commentsCubit = getIt<CommentsCubit>(param1: widget.post.id);

    WidgetsBinding.instance.addPostFrameCallback((_) => _initPageData());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50) {
        _commentsCubit.loadMore();
      }
    });
  }

  Future<void> _initPageData() async {
    await _fetchFullPostData();
    if (mounted) await _commentsCubit.load();
  }

  @override
  void dispose() {
    _commentsCubit.close();
    _commentController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchFullPostData() async {
    if (!mounted) return;
    setState(() => _isLoadingDetails = true);

    final fullPost = await context.read<CommunityCubit>().loadPostDetails(
      _currentPost.id,
    );

    if (mounted) {
      setState(() {
        if (fullPost != null) _currentPost = fullPost;
        _isLoadingDetails = false;
      });
    }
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

    final user = context.read<ProfileCubit>().user;
    if (user == null) return;

    FocusScope.of(context).unfocus();

    if (_isEditing && _commentToEdit != null) {
      final errorKey = await _commentsCubit.edit(_commentToEdit!, text);
      if (!mounted) return;
      if (errorKey == null) {
        _resetCommentInputState();
      } else {
        _showError(errorKey);
      }
    } else {
      _commentController.clear();
      final errorKey = await _commentsCubit.add(text, user);
      if (errorKey != null && mounted) _showError(errorKey);
    }
  }

  Future<void> _deleteComment(CommentEntity comment) async {
    final errorKey = await _commentsCubit.delete(comment);
    if (errorKey != null && mounted) _showError(errorKey);
  }

  void _resetCommentInputState() {
    setState(() {
      _commentController.clear();
      _isEditing = false;
      _commentToEdit = null;
    });
  }

  void _showCommentOptions(CommentEntity comment) {
    showModalBottomSheet(
      context: context,
      builder: (bottomSheetContext) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: SvgPicture.asset("assets/icons/edit.svg", width: 20.w),
                title: Text(
                  AppLocalizations.of(bottomSheetContext)!.editAction,
                ),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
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
                  AppLocalizations.of(bottomSheetContext)!.deleteAction,
                  style: const TextStyle(color: AppColors.kStatusError),
                ),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  showDialog(
                    context: context,
                    builder: (dialogContext) => CustomInfoDialog(
                      title: AppLocalizations.of(
                        dialogContext,
                      )!.deleteCommentTitle,
                      description: AppLocalizations.of(
                        dialogContext,
                      )!.deleteCommentMessage,
                      confirmBtnText: AppLocalizations.of(
                        dialogContext,
                      )!.deleteAction,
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

  Future<void> _onRefresh() async {
    final community = context.read<CommunityCubit>();
    await _fetchFullPostData();
    await _commentsCubit.load();
    await community.load();
  }

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<CommunityCubit>().state.posts;
    final displayPost = posts.firstWhere(
      (p) => p.id == _currentPost.id,
      orElse: () => _currentPost,
    );

    return BlocProvider.value(
      value: _commentsCubit,
      child: BlocBuilder<CommentsCubit, CommentsState>(
        builder: (context, commentsState) =>
            _buildPage(context, displayPost, commentsState),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context,
    PostEntity displayPost,
    CommentsState commentsState,
  ) {
    final comments = commentsState.comments;

    return RafiqScaffold(
      padding: const EdgeInsets.all(0),
      backgroundColor: Theme.of(context).cardColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(size: 24.sp),
        toolbarHeight: 50.h,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoadingDetails)
              LinearProgressIndicator(
                minHeight: 2.h,
                color: Theme.of(context).colorScheme.primary,
              ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: Theme.of(context).colorScheme.primary,
                child: ListView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 20.h),
                  children: [
                    // Post
                    PostItem(
                      post: displayPost,
                      author: displayPost.user,
                      timeAgo: DateHelper.timeAgoShort(
                        displayPost.createdAt,
                        context,
                      ),
                      postText: displayPost.text,
                      categories: displayPost.categories,
                      likesCount: displayPost.likesCount,
                      commentsCount: displayPost.commentsCount,
                      postMedia: displayPost.media,
                      onDelete: () => Navigator.pop(context),
                      onEdit: (updatedPost) {
                        setState(() {
                          _currentPost = updatedPost;
                        });
                      },
                    ),
                    Divider(thickness: 2.h),
                    SizedBox(height: 16.h),

                    // Comments
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingXS,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimensions.padding,
                            ),
                            child: Text(
                              context.l10n.commentsWithCount(comments.length),
                              style: Theme.of(context).textTheme.bodyLarge!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                          SizedBox(height: 8.h),

                          if (commentsState.isLoading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (comments.isEmpty)
                            Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.h),
                                child: Text(
                                  context.l10n.firstCommentPlaceholder,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                            )
                          else
                            ...comments.map((comment) {
                              final isMyComment = comment.isMine;

                              return CommentItem(
                                comment: comment,
                                onLongPress: isMyComment
                                    ? () => _showCommentOptions(comment)
                                    : null,
                              );
                            }),

                          if (commentsState.isFetchingMore)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(thickness: 2.h),

            if (_isEditing)
              CommentStatusBanner(
                text: AppLocalizations.of(context)!.editingCommentHint,
                onCancel: _resetCommentInputState,
              ),

            // Comment input
            AnimatedInputArea(
              controller: _commentController,
              focusNode: _focusNode,
              maxLines: 3,
              hintText: context.l10n.writeCommentHint,
              textDirection: ArabicToEnglishNumbersFormatter.getTextDirection(
                _commentController.text,
              ),
              onChanged: (text) => setState(() {}),
              onSend: _handleSend,
            ),
          ],
        ),
      ),
    );
  }
}
