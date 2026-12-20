import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/error_message.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/back_button.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/smart_image_display.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_header_card.dart';

/// The top of a profile: cover photo, back button, the header card on top of
/// the cover, and (for my own profile) the button that changes the cover.
class ProfileCoverHeader extends StatelessWidget {
  const ProfileCoverHeader({
    super.key,
    required this.user,
    required this.isMe,
    this.onToggleFollow,
  });

  final UserModel user;
  final bool isMe;
  final VoidCallback? onToggleFollow;

  /// A picked cover (not uploaded yet) wins over the one on the server.
  String? _coverPath(BuildContext context) {
    final localCover = isMe
        ? context.watch<ProfileImagesCubit>().state.coverImage
        : null;
    return localCover?.path ?? user.coverUrl;
  }

  Future<void> _uploadCover(BuildContext context, File file) async {
    final errorKey = await context.read<ProfileImagesCubit>().uploadCoverImage(
      file,
    );
    if (!context.mounted) return;

    if (errorKey == null) {
      showSnackBar(context, context.l10n.imageUpdated);
    } else {
      showSnackBar(context, errorMessage(context, errorKey), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final coverPath = _coverPath(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 150.h,
          width: double.infinity,
          color: AppColors.kNeutral200,
          child: (coverPath != null && coverPath.isNotEmpty)
              ? SmartImageDisplay(
                  path: coverPath,
                  height: 135.h,
                  radius: 0,
                  fit: BoxFit.cover,
                  showLoader: false,
                  showErrorIcon: false,
                )
              : null,
        ),

        if (isMe)
          PositionedDirectional(
            top: 16.h,
            end: 16.w,
            child: CircleIconButton(
              bgColor: Theme.of(context).cardColor,
              "assets/icons/camera.svg",
              size: 35.h,
              onTap: () => ImagePickerHelper.showOptionSheet(
                context,
                (file) => _uploadCover(context, file),
              ),
            ),
          ),

        PositionedDirectional(
          top: 16.h,
          start: 16.w,
          child: const BackButtonWidget(),
        ),

        Padding(
          padding: EdgeInsets.only(top: 90.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppDimensions.padding),
            child: ProfileHeaderCard(
              user: user,
              isMe: isMe,
              onToggleFollow: onToggleFollow,
            ),
          ),
        ),
      ],
    );
  }
}
