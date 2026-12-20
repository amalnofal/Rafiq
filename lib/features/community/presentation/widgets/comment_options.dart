import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/dialog_helper.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';

/// Shows Edit / Delete for the user's own [comment]. Delete asks to confirm,
/// then deletes through the [CommentsCubit] above [context]. [onEdit] runs when
/// the user picks Edit.
void showCommentOptions(
  BuildContext context,
  CommentEntity comment, {
  required VoidCallback onEdit,
}) {
  final cubit = context.read<CommentsCubit>();

  showModalBottomSheet(
    context: context,
    builder: (sheetContext) => Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: SvgPicture.asset("assets/icons/edit.svg", width: 20.w),
            title: Text(context.l10n.editAction),
            onTap: () {
              Navigator.pop(sheetContext);
              onEdit();
            },
          ),
          ListTile(
            leading: SvgPicture.asset("assets/icons/trash.svg", width: 20.w),
            title: Text(
              context.l10n.deleteAction,
              style: const TextStyle(color: AppColors.kStatusError),
            ),
            onTap: () {
              Navigator.pop(sheetContext);
              _confirmDelete(context, cubit, comment);
            },
          ),
        ],
      ),
    ),
  );
}

void _confirmDelete(
  BuildContext context,
  CommentsCubit cubit,
  CommentEntity comment,
) {
  showDialog(
    context: context,
    builder: (dialogContext) => CustomInfoDialog(
      title: context.l10n.deleteCommentTitle,
      description: context.l10n.deleteCommentMessage,
      confirmBtnText: context.l10n.deleteAction,
      mainColor: AppColors.kStatusError,
      onConfirm: () {
        Navigator.pop(dialogContext);
        _delete(context, cubit, comment);
      },
    ),
  );
}

Future<void> _delete(
  BuildContext context,
  CommentsCubit cubit,
  CommentEntity comment,
) async {
  final errorKey = await cubit.delete(comment);
  if (!context.mounted) return;

  if (errorKey == null) {
    showSnackBar(context, context.l10n.commentDeletedSuccessfully);
  } else {
    showSnackBar(context, errorMessage(context, errorKey), isError: true);
  }
}
