import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';

/// Shows the background upload of a local [post]: a progress bar while it
/// uploads, a Retry / Cancel row when it failed. Nothing for a normal post.
class PostUploadBanner extends StatelessWidget {
  const PostUploadBanner({super.key, required this.post});

  final PostEntity post;

  @override
  Widget build(BuildContext context) {
    if (post.isUploading) return _uploading(context);
    if (post.isUploadFailed) return _failed(context);
    return const SizedBox.shrink();
  }

  Widget _uploading(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                context.l10n.uploadingPost,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall!.copyWith(color: primary),
              ),
              const Spacer(),
              SizedBox(
                width: 12.w,
                height: 12.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          LinearProgressIndicator(
            backgroundColor: primary.withValues(alpha: 0.2),
          ),
        ],
      ),
    );
  }

  Widget _failed(BuildContext context) {
    final cubit = context.read<CommunityCubit>();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.kStatusError.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.kStatusError.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.kStatusError,
            size: 20.sp,
          ),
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
            icon: Icon(
              Icons.refresh,
              color: AppColors.kStatusError,
              size: 24.sp,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: context.l10n.retryBtn,
            onPressed: () => cubit.retryUpload(post),
          ),
          SizedBox(width: 16.w),
          IconButton(
            icon: Icon(Icons.close, size: 20.sp),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: context.l10n.cancelUploadBtn,
            onPressed: () => cubit.cancelUpload(post.id),
          ),
        ],
      ),
    );
  }
}
