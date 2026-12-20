import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_composer.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_options.dart';
import 'package:rafiq/features/community/presentation/widgets/comments_section.dart';
import 'package:rafiq/features/community/presentation/widgets/post_item.dart';

class PostDetailsScreen extends StatefulWidget {
  final PostEntity post;

  const PostDetailsScreen({super.key, required this.post});

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final GlobalKey<CommentComposerState> _composerKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  late PostEntity _currentPost;
  late final CommentsCubit _commentsCubit;
  bool _isLoadingDetails = false;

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
                    CommentsSection(
                      state: commentsState,
                      onCommentLongPress: (comment) => showCommentOptions(
                        context,
                        comment,
                        onEdit: () =>
                            _composerKey.currentState?.startEdit(comment),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(thickness: 2.h),
            CommentComposer(key: _composerKey),
          ],
        ),
      ),
    );
  }
}
