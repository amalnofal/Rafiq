import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/core/widgets/stat_card.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class TemperatureDetailedCard extends StatelessWidget {
  /// Null while the collar has sent no temperature.
  final double? temperature;
  const TemperatureDetailedCard({super.key, required this.temperature});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final value = temperature;
    final String statusText = value == null
        ? context.l10n.noDataLabel
        : (value > 39.0
              ? context.l10n.high
              : (value < 37.5 ? context.l10n.low : context.l10n.normal));

    return CustomContainer(
      margin: EdgeInsets.all(AppDimensions.paddingS),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Value and icon
              Row(
                children: [
                  CircleIconButton(
                    "assets/icons/temp.svg",
                    color: AppColors.kTemperature,
                    size: 40.h,
                    iconSize: 20.h,
                    bgColor: isDarkMode
                        ? AppColors.kTemperature.withValues(alpha: 0.1)
                        : AppColors.kTemperatureTint,
                  ),
                  SizedBox(width: 8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.temperatureDegree,
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Text(
                            value == null
                                ? "--"
                                : "${value.toStringAsFixed(1)}°",
                            style: Theme.of(
                              context,
                            ).textTheme.bodyLarge!.copyWith(fontSize: 20.sp),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "C",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // Status
              StatCard(title: statusText),
            ],
          ),

          SizedBox(height: 12.h),

          // 2. Temperature bar
          _buildTemperatureBar(context),
        ],
      ),
    );
  }

  // Builds the color bar
  Widget _buildTemperatureBar(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textDirection = Directionality.of(context);

    const double minTemp = 36.0;
    const double maxTemp = 41.0;

    final value = temperature;
    final bool hasReading = value != null;
    double percent = 0.0;

    if (value != null) {
      percent = ((value - minTemp) / (maxTemp - minTemp)).clamp(0.0, 1.0);
    }

    return Column(
      children: [
        SizedBox(
          height: 20.h,
          child: LayoutBuilder(
            builder: (context, constraints) {
              double maxWidth = constraints.maxWidth;
              // Needle position (minus its width so it stays inside)
              double indicatorPosition = percent * (maxWidth - 4.w);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Color bar
                  Container(
                    height: 8.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      color: hasReading ? null : AppColors.kNeutral300,
                      gradient: hasReading
                          ? const LinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: [
                                AppColors.kInfoLight, // blue
                                AppColors.kContentGreenDark, // green
                                AppColors.kGaugeHot, // red
                              ],
                            )
                          : null,
                    ),
                  ),

                  // 2. Needle (only with a reading)
                  if (hasReading)
                    Positioned.directional(
                      textDirection: textDirection,
                      start: indicatorPosition,
                      child: Container(
                        width: 4.w,
                        height: 18.h,
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.white : Colors.black87,
                          borderRadius: BorderRadius.circular(2.r),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 6.h),

        // 3. Scale (ticks)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          // 6 numbers (36 to 41) with equal gaps
          children: List.generate(6, (index) {
            int val = 36 + index;
            return Column(
              children: [
                // Tick mark
                Container(
                  width: 1.5.w,
                  height: 4.h,
                  color: Theme.of(context).colorScheme.onTertiary,
                ),
                SizedBox(height: 2.h),
                // Number
                Text("$val°", style: Theme.of(context).textTheme.labelSmall),
              ],
            );
          }),
        ),
      ],
    );
  }
}
