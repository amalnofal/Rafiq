import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_follow_actions.dart';
import 'package:rafiq/features/profile/presentation/widgets/profile_user_info.dart';

/// The card on top of the cover: photo, user info, counters and, for another
/// user's profile, the follow and chat buttons.
class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  final bool isMe;

  /// Follows or unfollows. Null disables the button (not loaded, or busy).
  final VoidCallback? onToggleFollow;

  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.isMe,
    this.onToggleFollow,
  });

  @override
  Widget build(BuildContext context) {
    final myUser = context.watch<ProfileCubit>().user;
    final currentUser = isMe && myUser != null ? myUser : user;

    return CustomContainer(
      padding: EdgeInsets.symmetric(
        vertical: AppDimensions.paddingXL,
        horizontal: AppDimensions.paddingL,
      ),
      child: Column(
        children: [
          Row(
            children: [
              ProfileAvatar(photoUrl: currentUser.photoUrl, isMe: isMe),
              SizedBox(width: AppDimensions.padding),
              Expanded(child: ProfileUserInfo(user: currentUser)),
            ],
          ),
          SizedBox(height: 24.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(context.l10n.postsCountLabel, currentUser.postsCount),
              _StatItem(context.l10n.followersLabel, currentUser.followersCount),
              _StatItem(context.l10n.followingLabel, currentUser.followingCount),
            ],
          ),
          SizedBox(height: 8.h),

          if (!isMe) ...[
            SizedBox(height: 16.h),
            ProfileFollowActions(user: user, onToggleFollow: onToggleFollow),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem(this.label, this.count);

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          count.toString(),
          style: textTheme.bodyMedium!.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 4.h),
        Text(label, style: textTheme.labelMedium),
      ],
    );
  }
}
