import 'package:rafiq/core/helper/error_message.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/core/helper/arabic_numbers_formatter.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/menu_utils.dart';
import 'package:rafiq/core/widgets/expandable_text.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/pages/create_post_screen.dart';
import 'package:rafiq/features/community/presentation/widgets/post_interaction_bar.dart';
import 'package:rafiq/features/community/presentation/widgets/post_media_carousel.dart';
import 'package:rafiq/features/community/presentation/widgets/post_upload_banner.dart';
import 'package:rafiq/features/community/presentation/widgets/post_user_header.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PostItem extends StatelessWidget {
  final UserEntity author;
  final PostEntity post;
  final String timeAgo;
  final String postText;

  final List<PostMedia> postMedia;

  final List<PostCategory> categories;
  final int likesCount;
  final int commentsCount;

  final Function(PostEntity)? onEdit;
  final VoidCallback? onDelete;

  const PostItem({
    super.key,
    required this.post,
    required this.author,
    required this.timeAgo,
    required this.postText,
    required this.postMedia,
    required this.categories,
    required this.likesCount,
    required this.commentsCount,
    this.onEdit,
    this.onDelete,
  });

  void _showPostOptions(BuildContext context, Offset globalPosition) {
    final cubit = context.read<CommunityCubit>();
    final latestPost = cubit.findPost(post.id) ?? post;

    MenuUtils.showContextMenu(
      context,
      globalPosition,
      onEdit: () async {
        final edited = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => CreatePostScreen(postToEdit: latestPost),
          ),
        );

        if (edited == true && onEdit != null) {
          final updated = cubit.findPost(post.id);
          if (updated != null) onEdit!(updated);
        }
      },
      onDelete: () {
        showDialog(
          context: context,
          builder: (dialogContext) {
            return CustomInfoDialog(
              title: context.l10n.deletePostTitle,
              description: context.l10n.deleteDialogMessage,
              confirmBtnText: context.l10n.deleteAction,
              mainColor: AppColors.kStatusError,
              onConfirm: () async {
                final successMsg = context.l10n.postDeletedSuccessfully;

                Navigator.pop(dialogContext);

                final errorKey = await cubit.deletePost(post);
                if (!context.mounted) return;

                if (errorKey == null) {
                  showSnackBar(context, successMsg, isError: false);
                  onDelete?.call();
                } else {
                  showSnackBar(
                    context,
                    errorMessage(context, errorKey),
                    isError: true,
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<ProfileCubit>().user;
    final isMyPost =
        currentUser != null && post.userId == currentUser.id;
    String finalSubtitle = timeAgo;

    return Container(
      padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w, bottom: 8.h),
      decoration: BoxDecoration(color: Theme.of(context).cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostUploadBanner(post: post),

          PostUserHeader(
            user: post.user,
            subtitle: finalSubtitle,
            onMoreTap: (isMyPost && !post.isUploading)
                ? (offset) => _showPostOptions(context, offset)
                : null,
          ),

          SizedBox(height: 16.h),

          // Post text
          if (postText.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: ExpandableText(
                postText,
                style: Theme.of(context).textTheme.bodyLarge,
                isArabic:
                    ArabicToEnglishNumbersFormatter.getTextDirection(
                      postText,
                    ) ==
                    TextDirection.rtl,
              ),
            ),
            SizedBox(height: 12.h),
          ],

          if (postMedia.isNotEmpty) ...[
            PostMediaCarousel(
              postId: post.id,
              media: postMedia,
            ),
            SizedBox(height: 12.h),
          ],

          PostInteractionBar(
            postId: post.id,
            likesCount: post.likesCount,
            commentsCount: post.commentsCount,
            isLiked: post.isLiked,
          ),
        ],
      ),
    );
  }
}
