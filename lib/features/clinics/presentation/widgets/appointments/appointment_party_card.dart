import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/profile/presentation/widgets/icon_text_row.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_image.dart';
import 'package:rafiq/features/profile/presentation/widgets/pets/pet_info_card.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// Who the appointment is about: the clinic of a doctor's own block, or the
/// pet (and, for the doctor, its owner).
class AppointmentPartyCard extends StatelessWidget {
  const AppointmentPartyCard({
    super.key,
    required this.appointment,
    required this.isClinicBlock,
    required this.showOwner,
  });

  final AppointmentEntity appointment;

  /// A doctor's own clinic block: shows the clinic instead of a pet.
  final bool isClinicBlock;

  /// Shows the owner name and phone (a doctor looking at a client's pet).
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    return isClinicBlock ? _clinic(context) : _pet(context);
  }

  Widget _clinic(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appointment.clinicName ?? context.l10n.clinicNameFallback,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            IconTextRow(
              iconPath: "assets/icons/location.svg",
              text: appointment.clinicAddress ?? context.l10n.addressNotAvailable,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pet(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dobText = appointment.dateOfBirth;
    final dob = dobText != null && dobText.isNotEmpty
        ? DateTime.tryParse(dobText)
        : null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(
          color: isDarkMode ? AppColors.kNeutral800 : AppColors.kNeutral200,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                PetImage(imageUrl: appointment.petImage ?? '', size: 48.r),
                SizedBox(width: 12.w),
                Expanded(
                  child: PetInfoCard(
                    customName: appointment.petName,
                    customGender: appointment.gender,
                    customTypeName: appointment.petType,
                    customBreed: appointment.breed,
                    customDob: dob,
                  ),
                ),
              ],
            ),
            if (showOwner) ...[SizedBox(height: 12.h), _owner(context)],
          ],
        ),
      ),
    );
  }

  Widget _owner(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              child: SvgPicture.asset(
                "assets/icons/user_icon.svg",
                colorFilter: ColorFilter.mode(
                  theme.colorScheme.onSecondary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.ownerName ?? context.l10n.ownerNameNotAvailable,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    appointment.phoneNumber ??
                        context.l10n.phoneNumberNotAvailable,
                    style: theme.textTheme.labelMedium,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
