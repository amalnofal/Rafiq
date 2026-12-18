import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rafiq/core/constants/app_dimensions.dart';
import 'package:rafiq/core/helper/date_helper.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/custom_button.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/clinics/presentation/widgets/appointments/available_slots_dialog.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:table_calendar/table_calendar.dart' show isSameDay;

/// The title of the selected day, and (for doctors) the available-slots button.
class AppointmentsDayHeader extends StatelessWidget {
  const AppointmentsDayHeader({
    super.key,
    required this.selectedDay,
    required this.dayAppointments,
  });

  final DateTime selectedDay;
  final List<AppointmentEntity> dayAppointments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDoctor = context.read<ProfileCubit>().user?.role == UserType.vet;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.padding),
      child: Row(
        children: [
          SvgPicture.asset(
            "assets/icons/calendar.svg",
            height: 20.h,
            colorFilter: ColorFilter.mode(
              theme.colorScheme.primary,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: 8.w),
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              isSameDay(selectedDay, DateTime.now())
                  ? context.l10n.todayAppointments
                  : context.l10n.appointmentsOnDate(
                      DateHelper.formatDayMonth(selectedDay, context),
                    ),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          if (isDoctor)
            CustomButton(
              width: 80.w,
              height: 40.h,
              title: context.l10n.available,
              onPressed: () {
                final clinics = context.read<MyClinicsCubit>().state.clinics;
                showDialog(
                  context: context,
                  builder: (_) => AvailableSlotsDialog(
                    selectedDate: selectedDay,
                    dayAppointments: dayAppointments,
                    clinic: clinics.isNotEmpty ? clinics.first : null,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
