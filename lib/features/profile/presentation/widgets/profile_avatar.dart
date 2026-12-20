import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/network_avatar.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';

/// The round profile photo. For my own profile ([isMe]) a picked photo shows
/// at once and a camera button changes the photo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.photoUrl, required this.isMe});

  final String? photoUrl;
  final bool isMe;

  Future<void> _upload(BuildContext context, File file) async {
    final errorKey = await context
        .read<ProfileImagesCubit>()
        .uploadProfileImage(file);
    if (!context.mounted) return;

    if (errorKey == null) {
      showSnackBar(context, context.l10n.imageUpdated);
    } else {
      showSnackBar(context, errorMessage(context, errorKey), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        BlocBuilder<ProfileImagesCubit, ProfileImagesState>(
          builder: (context, imagesState) => Container(
            padding: EdgeInsets.all(3.r),
            width: 85.r,
            height: 85.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.1),
                width: 2.w,
              ),
            ),
            child: NetworkAvatar(
              radius: 28,
              backgroundColor: AppColors.kNeutral100,
              localFile: isMe ? imagesState.profileImage : null,
              url: photoUrl,
            ),
          ),
        ),

        if (isMe)
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: CircleIconButton(
              "assets/icons/camera.svg",
              size: 25.h,
              iconSize: 14.h,
              bgColor: colors.primary,
              color: colors.onPrimary,
              onTap: () => ImagePickerHelper.showOptionSheet(
                context,
                (file) => _upload(context, file),
              ),
            ),
          ),
      ],
    );
  }
}
