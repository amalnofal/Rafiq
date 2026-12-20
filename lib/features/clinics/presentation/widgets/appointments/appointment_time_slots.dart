import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/constants/app_colors.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/selection_chip.dart';
import 'package:rafiq/features/clinics/presentation/cubit/available_slots_cubit.dart';

/// The free times of a clinic for the chosen day (from [AvailableSlotsCubit]).
/// Shows the first [_visibleCount] and a "show more" button. Give it a new key
/// when the day changes so it collapses again.
class AppointmentTimeSlots extends StatefulWidget {
  const AppointmentTimeSlots({
    super.key,
    required this.selectedTime,
    required this.onSelected,
  });

  /// The picked time ("HH:mm", seconds are ignored), empty when none.
  final String selectedTime;
  final ValueChanged<String> onSelected;

  @override
  State<AppointmentTimeSlots> createState() => _AppointmentTimeSlotsState();
}

class _AppointmentTimeSlotsState extends State<AppointmentTimeSlots> {
  static const int _visibleCount = 9;

  bool _showAll = false;

  String _hourMinute(String time) =>
      time.length >= 5 ? time.substring(0, 5) : time;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AvailableSlotsCubit, AvailableSlotsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final allSlots = state.slots;
        if (allSlots.isEmpty) {
          return Text(
            context.l10n.noAvailableSlots,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.kStatusError),
          );
        }

        final hasMore = allSlots.length > _visibleCount;
        final shown = (_showAll || !hasMore)
            ? allSlots
            : allSlots.take(_visibleCount).toList();
        final selected = _hourMinute(widget.selectedTime);

        return Wrap(
          spacing: 8.w,
          runSpacing: 12.h,
          children: [
            ...shown.map(
              (slot) => SelectionChip(
                label: DateHelper.formatTime(slot, context),
                isSelected: _hourMinute(slot) == selected,
                onTap: () => widget.onSelected(slot),
              ),
            ),
            if (hasMore && !_showAll)
              GestureDetector(
                onTap: () => setState(() => _showAll = true),
                child: Container(
                  margin: EdgeInsets.only(top: 8.h),
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      "${context.l10n.showMoreBtn} (+${allSlots.length - _visibleCount})",
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
