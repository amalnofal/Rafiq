import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/loading_overlay.dart';
import 'package:rafiq/core/widgets/main_header.dart';
import 'package:rafiq/core/widgets/error_state_view.dart';
import 'package:rafiq/core/widgets/rafiq_scaffold.dart';
import 'package:rafiq/features/community/presentation/pages/community_search_screen.dart';
import 'package:rafiq/features/community/presentation/pages/create_post_screen.dart';
import 'package:rafiq/features/community/presentation/widgets/create_post_trigger.dart';
import 'package:rafiq/features/community/presentation/widgets/post_item.dart';
import 'package:rafiq/features/community/presentation/widgets/post_shimmer_item.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  /// The tab's primary controller (given by `MainLayout`, so a tap on the
  /// active tab can scroll it to the top).
  ScrollController? _scrollController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityCubit>().load();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = PrimaryScrollController.of(context);
    if (controller == _scrollController) return;
    _scrollController?.removeListener(_onScroll);
    _scrollController = controller..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController!.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<CommunityCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows the status bar height so the header content never overflows.
    final double headerHeight = MediaQuery.of(context).padding.top + 90.h;
    final double overlap = 15.h;

    final state = context.watch<CommunityCubit>().state;

    return RafiqScaffold(
      padding: EdgeInsets.zero,
      hasMainBottomNav: true,
      body: Stack(
        children: [
          RefreshIndicator(
            color: Theme.of(context).colorScheme.primary,
            edgeOffset: headerHeight,
            onRefresh: () async {
              await context.read<CommunityCubit>().load();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                top: headerHeight - overlap,
                bottom: 100.h,
              ),
              children: [
                CreatePostTrigger(
                  onTap: () async {
                    final created = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreatePostScreen(),
                      ),
                    );

                    if (created == true && context.mounted) {
                      showSnackBar(context, context.l10n.postCreatedSuccess);
                    }
                  },
                ),

                SizedBox(height: 4.h),

                if (state.isLoading && state.posts.isEmpty)
                  ...List.generate(3, (index) => const PostShimmerItem())
                else if (state.errorKey != null && state.posts.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 80.h),
                    child: ErrorStateView(
                      errorKey: state.errorKey,
                      onRetry: () => context.read<CommunityCubit>().load(),
                    ),
                  )
                else if (state.posts.isEmpty)
                  Column(
                    children: [
                      SizedBox(height: 50.h),
                      Center(
                        child: Text(
                          "${context.l10n.noPostsYet} 🐾",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  )
                else
                  ...state.posts.map((post) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 3.h),
                      child: PostItem(
                        key: ValueKey(post.id),
                        post: post,
                        author: post.user,
                        timeAgo: DateHelper.timeAgoShort(
                          post.createdAt,
                          context,
                        ),
                        postText: post.text,
                        categories: post.categories,
                        likesCount: post.likesCount,
                        commentsCount: post.commentsCount,
                        postMedia: post.media,
                      ),
                    );
                  }),
                if (state.isFetchingMore)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: headerHeight,
              child: MainHeader(
                title: context.l10n.community,
                icon: "assets/icons/search.svg",
                onIconTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CommunitySearchScreen(),
                    ),
                  );
                },
              ),
            ),
          ),

          if (state.isBusy)
            const Positioned.fill(child: LoadingOverlay()),
        ],
      ),
    );
  }
}
