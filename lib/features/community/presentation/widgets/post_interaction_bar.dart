import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comments_bottom_sheet.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PostInteractionBar extends StatelessWidget {
  final String postId;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  const PostInteractionBar({
    super.key,
    required this.postId,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        SizedBox(height: 8.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _buildInteractionButton(
              context,
              count: likesCount,
              iconWidget: SvgPicture.asset(
                isLiked ? "assets/icons/like.svg" : "assets/icons/unlike.svg",
                height: 20.h,
                colorFilter: ColorFilter.mode(
                  isLiked
                      ? AppColors.kStatusError
                      : Theme.of(context).colorScheme.onTertiary,
                  BlendMode.srcIn,
                ),
              ),
              onTap: () {
                context.read<CommunityCubit>().toggleLike(postId);
              },
            ),
            SizedBox(width: 16.w),
            _buildInteractionButton(
              context,
              count: commentsCount,
              iconWidget: SvgPicture.asset(
                "assets/icons/comment.svg",
                height: 19.h,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onTertiary,
                  BlendMode.srcIn,
                ),
              ),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  enableDrag: false,
                  builder: (_) => BlocProvider(
                    create: (_) =>
                        getIt<CommentsCubit>(param1: postId)..load(),
                    child: const CommentsBottomSheet(),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInteractionButton(
    BuildContext context, {
    required int count,
    required Widget iconWidget,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        constraints: BoxConstraints(minWidth: 50.w, minHeight: 32.h),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              SizedBox(width: 6.w),
              if (count > 0) ...[
                Padding(
                  padding: EdgeInsets.only(top: 3.h),
                  child: Text(
                    '$count',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
