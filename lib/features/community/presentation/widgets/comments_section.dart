import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/widgets/comment_item.dart';

/// The comments of a post inside a page: count, loading, empty text, the list
/// and the load-more spinner. Long press on a comment is allowed for the
/// user's own comments only.
class CommentsSection extends StatelessWidget {
  const CommentsSection({
    super.key,
    required this.state,
    required this.onCommentLongPress,
  });

  final CommentsState state;
  final void Function(CommentEntity comment) onCommentLongPress;

  @override
  Widget build(BuildContext context) {
    final comments = state.comments;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppDimensions.padding),
            child: Text(
              context.l10n.commentsWithCount(comments.length),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          SizedBox(height: 8.h),

          if (state.isLoading)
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
            ...comments.map(
              (comment) => CommentItem(
                comment: comment,
                onLongPress: comment.isMine
                    ? () => onCommentLongPress(comment)
                    : null,
              ),
            ),

          if (state.isFetchingMore)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
