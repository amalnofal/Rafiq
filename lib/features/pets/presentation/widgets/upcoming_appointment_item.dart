import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/constants/status_palette.dart';

class UpcomingAppointmentItem extends StatelessWidget {
  final String title;
  final String time;

  const UpcomingAppointmentItem({
    super.key,
    required this.title,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color subCardColor = InfoTone.cardBackground(isDarkMode);
    final displayTitle = title.isEmpty ? context.l10n.noUpcomingAppointments : title;

    return Card(
      color: subCardColor,
      elevation: 0,
      margin: EdgeInsets.only(bottom: 8.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radius),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.paddingM),
        child: Row(
          children: [
            CircleIconButton(
              "assets/icons/time.svg",
              color: InfoTone.icon(isDarkMode),
              bgColor: InfoTone.iconBackground(isDarkMode),
            ),
            SizedBox(width: AppDimensions.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(displayTitle, style: Theme.of(context).textTheme.bodyLarge),
                  if (time.isNotEmpty) ...[
                    SizedBox(height: AppDimensions.paddingXS),
                    Text(time, style: Theme.of(context).textTheme.labelMedium),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}