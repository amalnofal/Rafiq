import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';

/// Name with gender icon, role, vet specialization and join date.
class ProfileUserInfo extends StatelessWidget {
  const ProfileUserInfo({super.key, required this.user});

  final UserModel user;

  String _roleTitle(BuildContext context) => switch (user.role) {
    UserType.admin => context.l10n.adminTitle,
    UserType.vet => context.l10n.vetTitle,
    _ => context.l10n.petOwnerTitle,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge!.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            SizedBox(width: 2.w),
            if (user.gender != null && user.role != UserType.admin)
              Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: Icon(
                  user.gender == 1 ? Icons.male : Icons.female,
                  size: 20.sp,
                  color: user.gender == 1
                      ? AppColors.kGenderMale
                      : AppColors.kGenderFemale,
                ),
              ),
          ],
        ),
        SizedBox(height: 2.h),

        Text(
          _roleTitle(context),
          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),

        if (user.role == UserType.vet) ...[
          const SizedBox(height: 4),
          Text(
            "${user.specialization}"
            "${user.subSpecialization != null ? ' | ${user.subSpecialization}' : ''}",
            style: textTheme.labelMedium,
          ),
        ],
        SizedBox(height: 4.h),

        Text(
          "${context.l10n.joined} "
          "${DateHelper.formatYearMonth(user.joinedAt ?? DateTime.now(), context)}",
          style: textTheme.labelSmall,
        ),
      ],
    );
  }
}
