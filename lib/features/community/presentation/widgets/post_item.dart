import 'dart:io';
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
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/pages/create_post_screen.dart';
import 'package:rafiq/features/community/presentation/widgets/full_screen_image_viewer.dart';
import 'package:rafiq/features/community/presentation/widgets/post_interaction_bar.dart';
import 'package:rafiq/features/community/presentation/widgets/post_user_header.dart';
import 'package:rafiq/features/community/presentation/widgets/post_video_player.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PostItem extends StatefulWidget {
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

  @override
  State<PostItem> createState() => _PostItemState();
}

class _PostItemState extends State<PostItem> {
  int _currentMediaIndex = 0;

  void _showPostOptions(BuildContext context, Offset globalPosition) {
    final cubit = context.read<CommunityCubit>();
    final latestPost = cubit.findPost(widget.post.id) ?? widget.post;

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

        if (edited == true && widget.onEdit != null) {
          final updated = cubit.findPost(widget.post.id);
          if (updated != null) widget.onEdit!(updated);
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

                final errorKey = await cubit.deletePost(widget.post);
                if (!context.mounted) return;

                if (errorKey == null) {
                  showSnackBar(context, successMsg, isError: false);
                  widget.onDelete?.call();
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
        currentUser != null && widget.post.userId == currentUser.id;
    String finalSubtitle = widget.timeAgo;

    return Container(
      padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w, bottom: 8.h),
      decoration: BoxDecoration(color: Theme.of(context).cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.post.isUploading)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.l10n.uploadingPost,
                        style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 12.w,
                        height: 12.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  LinearProgressIndicator(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ],
              ),
            ),

          if (widget.post.isUploadFailed)
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.kStatusError.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.kStatusError.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: AppColors.kStatusError, size: 20.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      context.l10n.uploadPostFailed,
                      style: TextStyle(
                        color: AppColors.kStatusError,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh, color: AppColors.kStatusError, size: 24.sp),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: context.l10n.retryBtn,
                    onPressed: () {
                      context.read<CommunityCubit>().retryUpload(widget.post);
                    },
                  ),
                  SizedBox(width: 16.w),
                  IconButton(
                    icon: Icon(Icons.close, size: 20.sp),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: context.l10n.cancelUploadBtn,
                    onPressed: () {
                      context.read<CommunityCubit>().cancelUpload(
                        widget.post.id,
                      );
                    },
                  ),
                ],
              ),
            ),

          PostUserHeader(
            user: widget.post.user,
            subtitle: finalSubtitle,
            onMoreTap: (isMyPost && !widget.post.isUploading)
                ? (offset) => _showPostOptions(context, offset)
                : null,
          ),

          SizedBox(height: 16.h),

          // Post text
          if (widget.postText.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: ExpandableText(
                widget.postText,
                style: Theme.of(context).textTheme.bodyLarge,
                isArabic:
                    ArabicToEnglishNumbersFormatter.getTextDirection(
                      widget.postText,
                    ) ==
                    TextDirection.rtl,
              ),
            ),
            SizedBox(height: 12.h),
          ],

          // Media carousel
          if (widget.postMedia.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 280.h),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Swipe between media
                    PageView.builder(
                      itemCount: widget.postMedia.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentMediaIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final media = widget.postMedia[index];
                        final isLocal = !media.url.startsWith('http');

                        // Videos use the video player
                        if (media.isVideo) {
                          return PostVideoPlayer(
                            videoUrl: media.url,
                            isLocal: isLocal,
                          );
                        }

                        // Tap an image to open it full screen
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FullScreenImageViewer(
                                  imageUrl: media.url,
                                  heroTag: 'image_${widget.post.id}_$index',
                                ),
                              ),
                            );
                          },
                          child: Hero(
                            tag: 'image_${widget.post.id}_$index',
                            child: isLocal
                                ? Image.file(File(media.url), fit: BoxFit.cover)
                                : SmartImageDisplay(
                                    path: media.url,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        );
                      },
                    ),

                    // Dots show only when there is more than one item
                    if (widget.postMedia.length > 1)
                      Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            widget.postMedia.length,
                            (index) => Container(
                              margin: EdgeInsets.symmetric(horizontal: 3.w),
                              width: _currentMediaIndex == index ? 8.r : 6.r,
                              height: _currentMediaIndex == index ? 8.r : 6.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentMediaIndex == index
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
          ],

          PostInteractionBar(
            postId: widget.post.id,
            likesCount: widget.post.likesCount,
            commentsCount: widget.post.commentsCount,
            isLiked: widget.post.isLiked,
          ),
        ],
      ),
    );
  }
}
