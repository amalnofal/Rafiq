import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/dialog_header.dart';
import 'package:rafiq/core/constants/app_colors.dart';

class AvailableSlotsDialog extends StatelessWidget {
  final DateTime selectedDate;
  final List<AppointmentEntity> dayAppointments;
  final ClinicEntity? clinic;

  const AvailableSlotsDialog({
    super.key,
    required this.selectedDate,
    required this.dayAppointments,
    this.clinic,
  });

  List<DateTime> _generateAllSlots() {
    String openTime = clinic?.openingTime ?? "08:00";
    String closeTime = clinic?.closingTime ?? "22:00";

    int openHour = int.tryParse(openTime.split(':')[0]) ?? 8;
    int openMin = int.tryParse(openTime.split(':')[1]) ?? 0;
    int closeHour = int.tryParse(closeTime.split(':')[0]) ?? 22;
    int closeMin = int.tryParse(closeTime.split(':')[1]) ?? 0;

    DateTime start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      openHour,
      openMin,
    );
    DateTime end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      closeHour,
      closeMin,
    );

    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      end = end.add(const Duration(days: 1));
    }

    List<DateTime> slots = [];
    DateTime current = start;
    while (current.isBefore(end)) {
      slots.add(current);
      current = current.add(const Duration(minutes: 30));
    }
    return slots;
  }

  @override
  Widget build(BuildContext context) {
    final slots = _generateAllSlots();
    final dateFormatted = DateHelper.formatDayMonth(selectedDate, context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              title: "${context.l10n.availableSlots} - $dateFormatted",
            ),
            Flexible(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: slots.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio:
                        2.0,
                  ),
                  itemBuilder: (context, index) {
                    final slotTime = slots[index];
                    String slotTimeStr =
                        "${slotTime.hour.toString().padLeft(2, '0')}:${slotTime.minute.toString().padLeft(2, '0')}";

                    bool isBooked = dayAppointments.any((app) {
                      if (app.time.isEmpty) return false;
                      String appPrefix = app.time.length >= 5
                          ? app.time.substring(0, 5)
                          : app.time;
                      return appPrefix == slotTimeStr &&
                          app.status != AppointmentStatus.cancelled;
                    });

                    String displayTime = DateHelper.formatTime(
                      slotTimeStr,
                      context,
                    );

                    return Card(
                      elevation: 0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            displayTime,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: isBooked
                                      ? AppColors.kStatusError
                                      : null,
                                ),
                          ),
                          if (isBooked) ...[
                            SizedBox(height: 2.h),
                            Text(
                              context.l10n.booked,
                              style: TextStyle(
                                color: AppColors.kStatusError,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
