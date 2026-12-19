import 'package:material_ui/material_ui.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/helper/menu_utils.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/constants/status_palette.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class PrivateAppointmentHeader extends StatelessWidget {
  final AppointmentStatus status;
  final String statusText;
  final Color statusColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PrivateAppointmentHeader({
    super.key,
    required this.status,
    required this.statusText,
    required this.statusColor,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final bool isCompleted = status == AppointmentStatus.completed;

    return Row(
      children: [
        CircleIconButton(
          "assets/icons/calendar.svg",
          color: InfoTone.icon(isDarkMode),
          bgColor: InfoTone.iconBackground(isDarkMode),
        ),
        SizedBox(width: 12.w),
        Text(
          context.l10n.privateAppointment,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),

        if (isCompleted)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: StatusPalette.completed.lightBackground,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              statusText,
              style: theme.textTheme.labelSmall?.copyWith(
                color: StatusPalette.completed.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        else
          GestureDetector(
            onTapDown: (details) {
              MenuUtils.showContextMenu(
                context,
                details.globalPosition,
                onEdit: onEdit,
                onDelete: onDelete,
              );
            },
            child: Icon(Icons.more_vert, color: AppColors.kNeutral600),
          ),
      ],
    );
  }
}
