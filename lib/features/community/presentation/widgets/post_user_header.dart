import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/widgets/network_avatar.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';
import 'package:rafiq/features/profile/presentation/pages/profile_screen.dart';

class PostUserHeader extends StatelessWidget {
  final UserEntity user;
  final String? subtitle;
  final Function(Offset)? onMoreTap;

  const PostUserHeader({
    super.key,
    required this.user,
    this.subtitle,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMe =
        user.id.isNotEmpty && user.id == context.read<ProfileCubit>().user?.id;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(user: UserModel.fromEntity(user), isMe: isMe),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Row(
              children: [
                // Avatar
                _buildAvatar(context, isMe),

                SizedBox(width: 12.w),

                // Name and subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle ??
                            (user.role == UserType.vet
                                ? AppLocalizations.of(context)!.vetTitle
                                : AppLocalizations.of(context)!.petOwnerTitle),
                        style: Theme.of(context).textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        if (onMoreTap != null)
          GestureDetector(
            onTapDown: (details) {
              onMoreTap!(details.globalPosition);
            },
            child: Container(
              color: Colors.transparent,
              padding: EdgeInsets.only(right: 8.w, left: 8.w, bottom: 8.w),
              child: Icon(Icons.more_vert, size: 20.sp),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatar(BuildContext context, bool isMe) {
    return NetworkAvatar(
      radius: 20,
      localFile: isMe ? context.watch<ProfileImagesCubit>().state.profileImage : null,
      url: user.photoUrl,
    );
  }
}
