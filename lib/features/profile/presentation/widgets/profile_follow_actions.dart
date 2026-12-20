import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/features/chat/presentation/screens/chat_details_screen.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';

/// Follow / unfollow and, when the user allows chat, a button to message them.
/// A null [onToggleFollow] disables the follow button (not loaded, or busy).
class ProfileFollowActions extends StatelessWidget {
  const ProfileFollowActions({
    super.key,
    required this.user,
    this.onToggleFollow,
  });

  final UserModel user;
  final VoidCallback? onToggleFollow;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isFollowing = user.isFollowing;

    return Row(
      children: [
        Expanded(
          child: CustomButton(
            height: AppDimensions.buttonHeightS,
            elevation: isFollowing ? 0 : 2,
            icon: isFollowing
                ? "assets/icons/public_profile.svg"
                : "assets/icons/follow.svg",
            iconSize: 18.h,
            iconColor: colors.onPrimary,
            txtColor: colors.onPrimary,
            fontWeight: FontWeight.w500,
            color: isFollowing ? colors.primary.withValues(alpha: 0.8) : null,
            title: isFollowing
                ? context.l10n.unfollowBtn
                : context.l10n.followBtn,
            onPressed: onToggleFollow,
          ),
        ),

        if (user.receiveChatFromOtherUsers)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: CircleIconButton(
              "assets/icons/chat.svg",
              bgColor: colors.primary,
              color: colors.onPrimary,
              size: 45.h,
              iconSize: 19.h,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatDetailsScreen(
                    otherUserId: user.id.toString(),
                    otherUserName: user.fullName,
                    otherUserPhotoUrl: user.photoUrl,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
