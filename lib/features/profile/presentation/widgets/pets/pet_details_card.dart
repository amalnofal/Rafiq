import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/image_picker_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_image.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_info_card.dart';

/// The top card of the pet profile: photo, basic info, birth date, weight and
/// color. With [canChangePhoto] a camera button lets the user pick a new photo
/// ([onPhotoPicked]). [photoPath] shows a picked photo before it is uploaded.
class PetDetailsCard extends StatelessWidget {
  const PetDetailsCard({
    super.key,
    required this.pet,
    required this.canChangePhoto,
    required this.onPhotoPicked,
    this.photoPath,
  });

  final PetEntity pet;
  final String? photoPath;
  final bool canChangePhoto;
  final ValueChanged<File> onPhotoPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return CustomContainer(
      margin: EdgeInsets.symmetric(horizontal: AppDimensions.paddingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildPhoto(context),
              SizedBox(width: 16.w),
              Expanded(child: PetInfoCard(pet: pet)),
            ],
          ),
          SizedBox(height: 24.h),

          _InfoRow(
            icon: "assets/icons/calendar.svg",
            label: l10n.dateOfBirthLabel,
            value: DateHelper.formatFullDate(pet.dob, context),
          ),
          SizedBox(height: 12.h),
          _InfoRow(
            icon: "assets/icons/weight.svg",
            label: l10n.weightLabel,
            value: "${pet.weight} ${l10n.kgLabel}",
          ),
          SizedBox(height: 12.h),
          _InfoRow(
            icon: "assets/icons/color.svg",
            label: l10n.colorLabel,
            value: pet.color,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.bottomEnd,
      children: [
        PetImage(imageUrl: photoPath ?? pet.imageUrl, size: 90.r),
        if (canChangePhoto)
          PositionedDirectional(
            bottom: 0.h,
            end: 0.w,
            child: CircleIconButton(
              "assets/icons/camera.svg",
              size: 30.h,
              iconSize: 16.h,
              bgColor: colors.primary,
              color: colors.onPrimary,
              onTap: () =>
                  ImagePickerHelper.showOptionSheet(context, onPhotoPicked),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 4.h),
          child: SvgPicture.asset(
            icon,
            colorFilter: ColorFilter.mode(
              theme.colorScheme.primary,
              BlendMode.srcIn,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text("$label:", style: theme.textTheme.labelMedium),
        SizedBox(width: 8.w),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}
