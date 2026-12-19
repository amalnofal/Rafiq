import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/circle_icon_button.dart';
import 'package:rafiq/core/widgets/custom_container.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_monitor_cubit.dart';
import 'package:rafiq/features/collar/presentation/widgets/segmented_circular_indicator.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class HeartRateDetailedCard extends StatelessWidget {
  /// Null while there is no heart-rate signal yet.
  final int? heartRate;

  /// The last heart rates, oldest first (0 = no signal). The bars draw them.
  final List<double> history;

  const HeartRateDetailedCard({
    super.key,
    required this.heartRate,
    this.history = const [],
  });

  // The bars use a fixed scale (0 to this value), so a bar is as tall as the
  // real heart rate and small changes stay small.
  static const double _barScaleMax = 200;
  static const double _barMaxHeight = 44;
  static const double _barMinHeight = 3;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final rate = heartRate;
    final double progress = rate == null ? 0.0 : (rate / 140).clamp(0.0, 1.0);

    return CustomContainer(
      margin: EdgeInsets.all(AppDimensions.paddingS),
      child: Column(
        children: [
          // 1. Circle and numbers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleIconButton(
                    "assets/icons/heart.svg",
                    color: AppColors.kStatusError,
                    size: 40.h,
                    iconSize: 20.h,
                    bgColor: isDarkMode
                        ? AppColors.kStatusError.withValues(alpha: 0.1)
                        : AppColors.kDangerTint,
                  ),
                  SizedBox(width: 8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.heartRate,
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 4.h),
                      if (rate == null)
                        Text(
                          context.l10n.noDataLabel,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onTertiary,
                              ),
                        )
                      else
                        Row(
                          children: [
                            Text(
                              "$rate",
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge!.copyWith(fontSize: 20.sp),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              "bpm",
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),

              Stack(
                alignment: Alignment.center,
                children: [
                  SegmentedCircularIndicator(progress: progress),
                  Text(
                    rate == null ? "--" : "${(progress * 100).toInt()}%",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // 2. Bars: one per recent reading, the newest one on the end.
          SizedBox(height: 48.h, child: _buildBars(isDarkMode)),
        ],
      ),
    );
  }

  Widget _buildBars(bool isDarkMode) {
    const slots = CollarMonitorCubit.historySize;
    final missing = slots - history.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(slots, (index) {
        // Slots before the first reading stay empty (null).
        final dataIndex = index - missing;
        final double? value = dataIndex < 0 ? null : history[dataIndex];
        final bool isNewest = index == slots - 1;

        final double height = (value == null || value <= 0)
            ? _barMinHeight
            : (value / _barScaleMax * _barMaxHeight).clamp(
                _barMinHeight,
                _barMaxHeight,
              );

        final Color color = isNewest && value != null && value > 0
            ? AppColors.kStatusError
            : (isDarkMode
                  ? AppColors.kStatusError.withValues(alpha: 0.2)
                  : AppColors.kStatusErrorBackground);

        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            height: height.h,
            margin: EdgeInsetsDirectional.only(end: index == slots - 1 ? 0 : 4.w),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.vertical(top: Radius.circular(4.r)),
            ),
          ),
        );
      }),
    );
  }
}
